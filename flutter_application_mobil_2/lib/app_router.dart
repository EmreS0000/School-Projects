import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';
import 'add_place_screen.dart';
import 'map_screen.dart';
import 'place_detail_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'place.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;
    final isLoggingIn = state.uri.toString() == '/login' || state.uri.toString() == '/register';
    
    if (user == null && !isLoggingIn) {
      return '/login';
    }
    if (user != null && isLoggingIn) {
      return '/';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'add-place',
          builder: (context, state) => const AddPlaceScreen(),
        ),
        GoRoute(
          path: 'map',
          builder: (context, state) => const MapScreen(),
        ),
        GoRoute(
          path: 'detail',
          builder: (context, state) => PlaceDetailScreen(place: state.extra as Place),
        ),
      ],
    ),
  ],
);