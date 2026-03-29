// lib/core/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/repositories/auth_repository.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/auth/register_page.dart';
import '../../presentation/pages/home/home_timeline_page.dart';
import '../../presentation/pages/day/day_detail_page.dart';
import '../../presentation/pages/note/create_note_page.dart';
import '../../presentation/pages/photo/photo_capture_page.dart';
import '../../presentation/pages/map/day_map_page.dart';
import '../../presentation/pages/search/search_page.dart';
import '../../presentation/pages/settings/settings_page.dart';

// Rutes
abstract class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
  static const String dayDetail = '/day/:dayKey';
  static const String createNote = '/note/create';
  static const String editNote = '/note/edit/:entryId';
  static const String photo = '/photo';
  static const String dayMap = '/map/:dayKey';
  static const String search = '/search';
  static const String settings = '/settings';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.home,
    redirect: (context, state) {
      final isLoggedIn = authState.value != null;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      if (!isLoggedIn && !isAuthRoute) return AppRoutes.login;
      if (isLoggedIn && isAuthRoute) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomeTimelinePage(),
      ),
      GoRoute(
        path: AppRoutes.dayDetail,
        name: 'dayDetail',
        builder: (context, state) {
          final dayKey = state.pathParameters['dayKey']!;
          return DayDetailPage(dayKey: dayKey);
        },
      ),
      GoRoute(
        path: AppRoutes.createNote,
        name: 'createNote',
        builder: (context, state) {
          final dayKey = state.uri.queryParameters['dayKey'];
          return CreateNotePage(dayKey: dayKey);
        },
      ),
      GoRoute(
        path: AppRoutes.editNote,
        name: 'editNote',
        builder: (context, state) {
          final entryId = state.pathParameters['entryId']!;
          return CreateNotePage(entryId: entryId);
        },
      ),
      GoRoute(
        path: AppRoutes.photo,
        name: 'photo',
        builder: (context, state) {
          final dayKey = state.uri.queryParameters['dayKey'];
          return PhotoCapturePage(dayKey: dayKey);
        },
      ),
      GoRoute(
        path: AppRoutes.dayMap,
        name: 'dayMap',
        builder: (context, state) {
          final dayKey = state.pathParameters['dayKey']!;
          return DayMapPage(dayKey: dayKey);
        },
      ),
      GoRoute(
        path: AppRoutes.search,
        name: 'search',
        builder: (context, state) => const SearchPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Pàgina no trobada: ${state.error}'),
      ),
    ),
  );
});
