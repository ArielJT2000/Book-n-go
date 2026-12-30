import 'package:go_router/go_router.dart';
import 'package:book_n_go/core/router/page_transitions.dart';
import 'package:book_n_go/features/agency/presentation/screens/agency_screen.dart';
import 'package:book_n_go/features/auth/presentation/screens/login_screen.dart';
import 'package:book_n_go/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:book_n_go/features/auth/presentation/screens/splash_screen.dart';
import 'package:book_n_go/features/catalog/presentation/screens/category_packages_screen.dart';
import 'package:book_n_go/features/catalog/presentation/screens/package_detail_screen.dart';
import 'package:book_n_go/features/documents/presentation/screens/documents_screen.dart';
import 'package:book_n_go/features/documents/presentation/screens/pdf_viewer_screen.dart';
import 'package:book_n_go/features/documents/presentation/screens/vouchers_screen.dart';
import 'package:book_n_go/features/flights/presentation/screens/flight_detail_screen.dart';
import 'package:book_n_go/features/home/presentation/screens/home_screen.dart';
import 'package:book_n_go/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:book_n_go/features/profile/presentation/screens/profile_screen.dart';
import 'package:book_n_go/features/profile/presentation/screens/trip_collage_screen.dart';
import 'package:book_n_go/features/trips/presentation/screens/my_trips_screen.dart';
import 'package:book_n_go/features/trips/presentation/screens/trip_detail_screen.dart';
import 'package:book_n_go/shared/data/mock/mock_trips.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const signUp = '/sign-up';
  static const home = '/home';
  static const myTrips = '/trips';
  static const tripDetail = '/trips/:tripId';
  static const categoryPackages = '/catalog/:category';
  static const featuredPackages = '/featured';
  static const packageDetail = '/packages/:packageId';
  static const flightDetail = '/flights/:flightId';
  static const documents = '/documents/:tripId';
  static const pdfViewer = '/documents/:tripId/pdf/:docId';
  static const vouchers = '/vouchers';
  static const agency = '/agency';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const tripPhotos = '/trip-photos';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      pageBuilder: (context, state) => fadeUpPage(state, const SplashScreen()),
    ),
    GoRoute(
      path: AppRoutes.login,
      pageBuilder: (context, state) => fadeUpPage(state, const LoginScreen()),
    ),
    GoRoute(
      path: AppRoutes.signUp,
      pageBuilder: (context, state) => fadeUpPage(state, const SignUpScreen()),
    ),
    GoRoute(
      path: AppRoutes.home,
      pageBuilder: (context, state) => fadeUpPage(state, const HomeScreen()),
    ),
    GoRoute(
      path: AppRoutes.myTrips,
      pageBuilder: (context, state) => fadeUpPage(state, const MyTripsScreen()),
    ),
    GoRoute(
      path: '/trips/:tripId',
      pageBuilder: (context, state) {
        final tripId = state.pathParameters['tripId']!;
        return fadeUpPage(state, TripDetailScreen(tripId: tripId));
      },
    ),
    GoRoute(
      path: AppRoutes.featuredPackages,
      pageBuilder: (context, state) =>
          fadeUpPage(state, const CategoryPackagesScreen()),
    ),
    GoRoute(
      path: '/packages/:packageId',
      pageBuilder: (context, state) {
        final packageId = state.pathParameters['packageId']!;
        final package = MockData.packageById(packageId);
        if (package == null) {
          return fadeUpPage(state, const CategoryPackagesScreen());
        }
        return fadeUpPage(state, PackageDetailScreen(package: package));
      },
    ),
    GoRoute(
      path: AppRoutes.vouchers,
      pageBuilder: (context, state) => fadeUpPage(state, const VouchersScreen()),
    ),
    GoRoute(
      path: AppRoutes.agency,
      pageBuilder: (context, state) => fadeUpPage(state, const AgencyScreen()),
    ),
    GoRoute(
      path: '/catalog/:category',
      pageBuilder: (context, state) {
        final category = state.pathParameters['category']!;
        return fadeUpPage(
          state,
          CategoryPackagesScreen(category: category),
        );
      },
    ),
    GoRoute(
      path: '/trips/:tripId/flights/:eventId',
      pageBuilder: (context, state) {
        return fadeUpPage(
          state,
          FlightDetailScreen(
            tripId: state.pathParameters['tripId']!,
            eventId: state.pathParameters['eventId']!,
          ),
        );
      },
    ),
    GoRoute(
      path: '/flights/:flightId',
      pageBuilder: (context, state) {
        return fadeUpPage(
          state,
          const MissingFlightScreen(),
        );
      },
    ),
    GoRoute(
      path: '/documents/:tripId',
      pageBuilder: (context, state) {
        final tripId = state.pathParameters['tripId']!;
        return fadeUpPage(state, DocumentsScreen(tripId: tripId));
      },
      routes: [
        GoRoute(
          path: 'pdf/:docId',
          pageBuilder: (context, state) {
            final docId = state.pathParameters['docId']!;
            final document = MockData.documents.firstWhere(
              (d) => d.id == docId,
            );
            return fadeUpPage(state, PdfViewerScreen(document: document));
          },
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.notifications,
      pageBuilder: (context, state) =>
          fadeUpPage(state, const NotificationsScreen()),
    ),
    GoRoute(
      path: AppRoutes.profile,
      pageBuilder: (context, state) => fadeUpPage(state, const ProfileScreen()),
    ),
    GoRoute(
      path: AppRoutes.tripPhotos,
      pageBuilder: (context, state) =>
          fadeUpPage(state, const TripCollageScreen()),
    ),
  ],
);
