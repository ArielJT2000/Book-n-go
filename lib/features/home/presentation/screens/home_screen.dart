import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:book_n_go/core/constants/app_strings.dart';
import 'package:book_n_go/core/router/app_router.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/features/home/presentation/widgets/category_chip.dart';
import 'package:book_n_go/features/notifications/presentation/widgets/flight_alert_banner.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';
import 'package:book_n_go/shared/models/trip.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedCategory = 0;
  int _navIndex = 0;

  static const _categoryIcons = [
    Icons.pets_rounded,
    Icons.music_note_rounded,
    Icons.beach_access_rounded,
    Icons.terrain_rounded,
    Icons.museum_rounded,
  ];

  static const _categoryColors = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.primaryDark,
    Color(0xFF6B3DFF),
    Color(0xFF9B5CFF),
  ];

  @override
  Widget build(BuildContext context) {
    final upcomingTrip = MockData.trips
        .where((t) => t.status == TripStatus.upcoming)
        .firstOrNull;
    final unreadAlerts =
        MockData.notifications.where((n) => !n.isRead).length;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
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
            if (MockData.notifications.any((n) => !n.isRead))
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
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  AppStrings.categories,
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
                  itemCount: MockData.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    return CategoryChip(
                      label: MockData.categories[index],
                      icon: _categoryIcons[index],
                      color: _categoryColors[index],
                      isSelected: _selectedCategory == index,
                      onTap: () {
                        setState(() => _selectedCategory = index);
                        context.push(
                          '/catalog/${MockData.categories[index]}',
                        );
                      },
                    );
                  },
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
                itemCount: MockData.packages.take(4).length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final pkg = MockData.packages[index];
                  return _FeaturedPackageTile(
                    title: pkg.title,
                    destination: pkg.destination,
                    price: pkg.price,
                    imageUrl: pkg.imageUrl,
                    onTap: () => context.push('/catalog/${pkg.category}'),
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (index) {
          setState(() => _navIndex = index);
          switch (index) {
            case 0:
              break;
            case 1:
              context.go(AppRoutes.myTrips);
            case 2:
              if (upcomingTrip != null) {
                context.push('/documents/${upcomingTrip.id}');
              }
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.luggage_outlined),
            selectedIcon: Icon(Icons.luggage),
            label: 'Viajes',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Docs',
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
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.7),
              ],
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
    required this.title,
    required this.destination,
    required this.price,
    required this.imageUrl,
    required this.onTap,
  });

  final String title;
  final String destination;
  final double price;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Image.network(
              imageUrl,
              width: 100,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 100,
                height: 80,
                color: AppColors.surfaceVariant,
                child: const Icon(Icons.image_outlined),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.titleMedium),
                    Text(destination, style: AppTextStyles.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      '${AppStrings.from} ${AppStrings.currencySymbol}${price.toStringAsFixed(0)}',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right, color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}
