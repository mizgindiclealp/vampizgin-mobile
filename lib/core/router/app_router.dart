import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../screens/dev/dev_screen_index.dart';
import '../../screens/placeholder_screen.dart';
import '../../screens/shell/main_shell.dart';
import 'app_routes.dart';

/// Alt navigasyonlu kabuğun (ShellRoute) içindeki sekmeler.
const shellRoutes = {
  AppRoute.home,
  AppRoute.cards,
  AppRoute.leaderboard,
  AppRoute.profile,
};

/// Uygulama yönlendiricisi – docs/05-ui-ux-guidelines.md §3–4
///
/// TODO(prompts/04-auth.md): redirect ile oturum ve yetki guard'ları eklenecek.
/// TODO: Ekranlar yazıldıkça PlaceholderScreen'ler gerçek ekranlarla değiştirilecek.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoute.home.path,
    debugLogDiagnostics: false,
    routes: [
      // DİKKAT: Sıra önemli. Sabit yollar (/room/create, /profile/edit)
      // parametreli yollardan (/room/:roomId, /profile/:uid) ÖNCE gelmeli.
      for (final r in [
        AppRoute.splash,
        AppRoute.login,
        AppRoute.register,
        AppRoute.forgotPassword,
        AppRoute.roomCreate,
        AppRoute.roomJoin,
        AppRoute.lobby,
        AppRoute.roleReveal,
        AppRoute.narrator,
        AppRoute.gameResult,
        AppRoute.rewards,
        AppRoute.game,
        AppRoute.cardDetail,
        AppRoute.profileEdit,
        AppRoute.history,
        AppRoute.historyDetail,
        AppRoute.friends,
        AppRoute.notifications,
        AppRoute.settings,
        AppRoute.rules,
        AppRoute.admin,
        AppRoute.adminUsers,
        AppRoute.adminCards,
        AppRoute.adminCardEdit,
        AppRoute.adminGameRoles,
        AppRoute.adminReports,
      ])
        _placeholderRoute(r),

      GoRoute(
        path: AppRoute.devScreens.path,
        name: AppRoute.devScreens.name,
        builder: (context, state) => const DevScreenIndex(),
      ),

      // Alt navigasyon kabuğu: Ana Sayfa · Albüm · Liderlik · Profil
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [_placeholderRoute(AppRoute.home)]),
          StatefulShellBranch(routes: [_placeholderRoute(AppRoute.cards)]),
          StatefulShellBranch(routes: [_placeholderRoute(AppRoute.leaderboard)]),
          StatefulShellBranch(
            initialLocation: AppRoute.profile.demo, // /profile/me
            routes: [_placeholderRoute(AppRoute.profile)],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => PlaceholderScreen.notFound(state.uri.toString()),
  );
});

GoRoute _placeholderRoute(AppRoute r) => GoRoute(
      path: r.path,
      name: r.name,
      builder: (context, state) => PlaceholderScreen(
        route: r,
        params: {...state.pathParameters, ...state.uri.queryParameters},
        showBack: !shellRoutes.contains(r),
      ),
    );
