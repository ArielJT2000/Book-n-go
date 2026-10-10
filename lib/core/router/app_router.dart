import 'package:go_router/go_router.dart';
import 'package:book_n_go/features/auth/presentation/screens/login_screen.dart';
import 'package:book_n_go/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:book_n_go/features/auth/presentation/screens/splash_screen.dart';
import 'package:book_n_go/features/catalog/presentation/screens/category_packages_screen.dart';
import 'package:book_n_go/features/documents/presentation/screens/documents_screen.dart';
import 'package:book_n_go/features/documents/presentation/screens/pdf_viewer_screen.dart';
import 'package:book_n_go/features/flights/presentation/screens/flight_detail_screen.dart';
import 'package:book_n_go/features/home/presentation/screens/home_screen.dart';
import 'package:book_n_go/features/notifications/presentation/screens/notifications_screen.dart';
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
  static const flightDetail = '/flights/:flightId';
  static const documents = '/documents/:tripId';
  static const pdfViewer = '/documents/:tripId/pdf/:docId';
  static const notifications = '/notifications';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.signUp,
      builder: (context, state) => const SignUpScreen(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.myTrips,
      builder: (context, state) => const MyTripsScreen(),
    ),
    GoRoute(
      path: '/trips/:tripId',
      builder: (context, state) {
        final tripId = state.pathParameters['tripId']!;
        return TripDetailScreen(tripId: tripId);
      },
    ),
    GoRoute(
      path: AppRoutes.featuredPackages,
      builder: (context, state) => const CategoryPackagesScreen(),
    ),
    GoRoute(
      path: '/catalog/:category',
      builder: (context, state) {
        final category = state.pathParameters['category']!;
        return CategoryPackagesScreen(category: category);
      },
    ),
    GoRoute(
      path: '/flights/:flightId',
      builder: (context, state) {
        final flightId = state.pathParameters['flightId']!;
        return FlightDetailScreen(flightId: flightId);
      },
    ),
    GoRoute(
      path: '/documents/:tripId',
      builder: (context, state) {
        final tripId = state.pathParameters['tripId']!;
        return DocumentsScreen(tripId: tripId);
      },
      routes: [
        GoRoute(
          path: 'pdf/:docId',
          builder: (context, state) {
            final docId = state.pathParameters['docId']!;
            final document = MockData.documents.firstWhere(
              (d) => d.id == docId,
            );
            return PdfViewerScreen(document: document);
          },
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.notifications,
      builder: (context, state) => const NotificationsScreen(),
    ),
  ],
);
