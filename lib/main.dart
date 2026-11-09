import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tefl/core/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/core.dart';
import 'features/articles/articles.dart';
import 'features/auth/auth.dart';
import 'features/compare/compare.dart';
import 'features/directory/directory.dart';
import 'features/favorites/favorites.dart';
import 'features/feed/home.dart';
import 'features/onboarding/add_child.dart';
import 'features/products/products.dart';
import 'features/profile/profile.dart';
import 'shared/shared.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppCache.init();
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseAnonKey,
    authOptions: FlutterAuthClientOptions(localStorage: SecureSessionStorage()),
  );
  runApp(const ProviderScope(child: TeflApp()));
}

class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh() {
    _sub = db.auth.onAuthStateChange.listen((_) => notifyListeners());
  }
  late final StreamSubscription<AuthState> _sub;
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh();
  ref.onDispose(refresh.dispose);
  final guest = ValueNotifier<bool>(false);
  ref.listen(guestProvider, (_, next) => guest.value = next);
  const publicPaths = {'/welcome', '/sign-in', '/sign-up', '/verify-email'};

  return GoRouter(
    initialLocation: '/',
    refreshListenable: Listenable.merge([refresh, guest]),
    redirect: (_, state) {
      final signedIn = db.auth.currentSession != null;
      final isPublic = publicPaths.contains(state.matchedLocation);
      if (!signedIn && !guest.value && !isPublic) return '/welcome';
      if (signedIn && isPublic) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/sign-in', builder: (_, __) => const SignInScreen()),
      GoRoute(path: '/sign-up', builder: (_, __) => const SignUpScreen()),
      GoRoute(path: '/verify-email', builder: (_, s) => VerifyEmailScreen(email: s.extra as String)),
      GoRoute(path: '/add-child', builder: (_, s) => AddChildScreen(existing: s.extra as Child?)),
      GoRoute(path: '/articles', builder: (_, __) => const ArticlesScreen()),
      GoRoute(path: '/article/:id', builder: (_, s) => ArticleScreen(id: s.pathParameters['id']!)),
      GoRoute(path: '/provider/:id', builder: (_, s) => ProviderScreen(id: s.pathParameters['id']!)),
      GoRoute(path: '/product/:id', builder: (_, s) => ProductScreen(id: s.pathParameters['id']!)),
      GoRoute(path: '/compare', builder: (_, s) => CompareScreen(ids: s.extra as List<String>)),
      GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, _, shell) => Scaffold(
          body: shell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
            destinations: [
              NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: context.l.tabHome),
              NavigationDestination(icon: const Icon(Icons.local_hospital_outlined), selectedIcon: const Icon(Icons.local_hospital), label: context.l.tabDirectory),
              NavigationDestination(icon: const Icon(Icons.shopping_bag_outlined), selectedIcon: const Icon(Icons.shopping_bag), label: context.l.tabProducts),
              NavigationDestination(icon: const Icon(Icons.favorite_border), selectedIcon: const Icon(Icons.favorite), label: context.l.tabSaved),
              NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: context.l.tabProfile),
            ],
          ),
        ),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/', builder: (_, __) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/directory', builder: (_, __) => const DirectoryScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/products', builder: (_, __) => const ProductsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/saved', builder: (_, __) => const FavoritesScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen())]),
        ],
      ),
    ],
  );
});

class TeflApp extends ConsumerWidget {
  const TeflApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (c) => c.l.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
