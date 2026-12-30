import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:book_n_go/core/constants/agency_info.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/router/app_router.dart';
import 'package:book_n_go/core/session/app_session.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/core/utils/external_links.dart';
import 'package:book_n_go/features/catalog/catalog_categories.dart';
import 'package:book_n_go/features/catalog/presentation/widgets/package_photo.dart';
import 'package:book_n_go/features/home/presentation/widgets/category_chip.dart';
import 'package:book_n_go/features/home/data/proposal_store.dart';
import 'package:book_n_go/features/home/presentation/widgets/design_trip_panel.dart';
import 'package:book_n_go/features/home/presentation/widgets/web_sections.dart';
import 'package:book_n_go/features/notifications/presentation/widgets/flight_alert_banner.dart';
import 'package:book_n_go/features/trips/data/trip_store.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';
import 'package:book_n_go/shared/models/travel_package.dart';
import 'package:book_n_go/shared/models/trip.dart';
import 'package:book_n_go/shared/models/trip_event.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedCategory = 0;
  final _categoriesKey = GlobalKey();
  final _topPull = ValueNotifier<double>(0);
  bool _designOpen = false;
  StreamSubscription<List<Trip>>? _tripsSub;
  List<Trip> _trips = const [];

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (AppSession.isGuest || uid == null) return;
    _tripsSub = TripStore.watch(uid).listen((trips) {
      if (!mounted) return;
      setState(() => _trips = trips);
    });
  }

  @override
  void dispose() {
    _tripsSub?.cancel();
    _topPull.dispose();
    super.dispose();
  }

  bool _trackPull(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    final pull = notification.metrics.pixels < 0 ? -notification.metrics.pixels : 0.0;
    if ((pull - _topPull.value).abs() < 0.5) return false;
    _topPull.value = pull;
    return false;
  }

  void _scrollToCategories() {
    final target = _categoriesKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      alignment: 0.05,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = AppSession.isGuest;
    final upcomingTrip = _trips
        .where((trip) => trip.status != TripStatus.completed)
        .fold<Trip?>(null, (closest, trip) {
          if (closest == null || trip.startDate.isBefore(closest.startDate)) {
            return trip;
          }
          return closest;
        });
    final notices = MockData.visibleNotifications(isGuest: isGuest);
    final unreadAlerts = notices.where((n) => !n.isRead).length;
    final featured = MockData.packages.take(3).toList();

    return PopScope(
      canPop: !_designOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _designOpen) {
          setState(() => _designOpen = false);
        }
      },
      child: Stack(
        children: [
          _homeScaffold(isGuest, upcomingTrip, notices, unreadAlerts, featured),
          if (_designOpen)
            Positioned.fill(
              child: DesignTripPanel(
                onClose: () => setState(() => _designOpen = false),
                onSubmit: (proposal) async {
                  setState(() => _designOpen = false);
                  final saved = await ProposalStore.save(proposal);
                  if (!context.mounted) return;
                  await ExternalLinks.advisor(
                    context,
                    message: proposal.whatsAppMessage,
                  );
                  if (!saved && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Se abrió WhatsApp, pero la propuesta no se guardó. Revisa Firestore.',
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _flightSlivers() {
    final flights = <({Trip trip, TripEvent event})>[];
    for (final trip in _trips) {
      if (trip.status == TripStatus.completed) continue;
      for (final event in trip.events) {
        if (event.type == TripEventType.flight) {
          flights.add((trip: trip, event: event));
        }
      }
    }
    flights.sort((a, b) => a.event.startTime.compareTo(b.event.startTime));

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Text('Tus vuelos', style: AppTextStyles.headlineMedium),
        ),
      ),
      if (flights.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              'Cuando tu viaje incluya un vuelo, aquí verás la salida, la llegada, la terminal y la puerta.',
              style: AppTextStyles.bodySmall,
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.separated(
            itemCount: flights.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = flights[index];
              final details = item.event.details ?? const <String, String>{};
              final number = details['flightNumber'] ?? item.event.title;
              final from = details['departureAirport'] ?? '';
              final to = details['arrivalAirport'] ?? '';
              final route = from.isEmpty || to.isEmpty
                  ? item.event.subtitle
                  : '$from → $to';
              return Card(
                child: ListTile(
                  onTap: () => context.push(
                    '/trips/${item.trip.id}/flights/${item.event.id}',
                  ),
                  leading: const Icon(Icons.flight, color: AppColors.primary),
                  title: Text(number, style: AppTextStyles.titleMedium),
                  subtitle: Text(route, style: AppTextStyles.bodySmall),
                  trailing: Icon(Icons.chevron_right, color: AppColors.textHint),
                ),
              );
            },
          ),
        ),
    ];
  }

  Widget _homeScaffold(
    bool isGuest,
    Trip? upcomingTrip,
    List<FlightNotification> notices,
    int unreadAlerts,
    List<TravelPackage> featured,
  ) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NotificationListener<ScrollNotification>(
        onNotification: _trackPull,
        child: ValueListenableBuilder<double>(
          valueListenable: _topPull,
          builder: (context, pull, scroll) {
            return Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: pull,
                  child: const ColoredBox(color: dreamSkyTop),
                ),
                scroll!,
              ],
            );
          },
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
          SliverToBoxAdapter(child: DreamHero(onExplore: _scrollToCategories)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.explore,
                          style: AppTextStyles.displayMedium,
                        ),
                        Text(
                          '¿A dónde quieres ir?',
                          style: AppTextStyles.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Perfil',
                    onPressed: () => context.push(AppRoutes.profile),
                    icon: const Icon(Icons.person_outline),
                  ),
                  if (!isGuest)
                    IconButton(
                      tooltip: AppStrings.myTrips,
                      onPressed: () => context.push(AppRoutes.myTrips),
                      icon: const Icon(Icons.luggage_outlined),
                    ),
                  IconButton(
                    onPressed: () => context.push(AppRoutes.notifications),
                    icon: Badge(
                      isLabelVisible: unreadAlerts > 0,
                      label: Text('$unreadAlerts'),
                      child: const Icon(Icons.notifications_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isGuest)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Material(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Estás viendo el catálogo como invitado. El asesor da seguimiento a la compra por WhatsApp, sin registro.',
                            style: TextStyle(height: 1.35),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go(AppRoutes.login),
                          child: const Text(AppStrings.signIn),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (notices.any((n) => !n.isRead))
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: FlightAlertBanner(),
              ),
            ),
          if (upcomingTrip != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _UpcomingTripCard(trip: upcomingTrip),
              ),
            ),
          if (!isGuest) ..._flightSlivers(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: Text(
                AppStrings.categories,
                key: _categoriesKey,
                style: AppTextStyles.headlineMedium,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                itemCount: CatalogCategories.all.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final category = CatalogCategories.all[index];
                  return CategoryChip(
                    label: category.name,
                    icon: category.icon,
                    color: category.color,
                    isSelected: _selectedCategory == index,
                    onTap: () {
                      setState(() => _selectedCategory = index);
                      context.push('/catalog/${category.name}');
                    },
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: TailorMadeBanner(
                onDesign: () => setState(() => _designOpen = true),
                onWhatsApp: () => ExternalLinks.advisor(
                  context,
                  message: 'Hola, quiero diseñar mi viaje con Book N Go.',
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.featuredPackages,
                    style: AppTextStyles.headlineMedium,
                  ),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.featuredPackages),
                    child: const Text(AppStrings.seeAll),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.separated(
              itemCount: featured.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final pkg = featured[index];
                return _FeaturedPackageTile(
                  package: pkg,
                  onTap: () => context.push('/packages/${pkg.id}'),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: AgentInviteBanner(
                onApply: () => ExternalLinks.advisor(
                  context,
                  message:
                      'Hola, quiero aplicar como agente de viajes de Book N Go.',
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.support_agent_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text(AppStrings.contactAdvisor),
                  subtitle: Text(AgencyInfo.advisorWhatsAppLabel),
                  trailing: const Icon(Icons.chat_rounded),
                  onTap: () => ExternalLinks.advisor(context),
                ),
              ),
            ),
          ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          switch (index) {
            case 1:
              context.push(AppRoutes.featuredPackages);
            case 2:
              context.push(AppRoutes.vouchers);
            case 3:
              context.push(AppRoutes.agency);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Catálogo',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: 'Boucher',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Empresa',
          ),
        ],
      ),
    );
  }
}

class _UpcomingTripCard extends StatelessWidget {
  const _UpcomingTripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/trips/${trip.id}'),
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          image: DecorationImage(
            image: NetworkImage(trip.imageUrl),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Próximo viaje',
                  style: AppTextStyles.labelSmall.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                trip.title,
                style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
              ),
              Text(
                trip.destination,
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedPackageTile extends StatelessWidget {
  const _FeaturedPackageTile({
    required this.package,
    required this.onTap,
  });

  final TravelPackage package;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            PackagePhoto(
              source: package.imageUrl,
              width: 100,
              height: 80,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(package.title, style: AppTextStyles.titleMedium),
                    Text(package.destination, style: AppTextStyles.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      '${AppStrings.from} ${package.priceLabel}',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right, color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}
