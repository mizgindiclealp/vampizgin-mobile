import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_providers.dart';
import '../../screens/admin/admin_card_edit_screen.dart';
import '../../screens/admin/admin_cards_screen.dart';
import '../../screens/admin/admin_dashboard_screen.dart';
import '../../screens/admin/admin_game_roles_screen.dart';
import '../../screens/admin/admin_reports_screen.dart';
import '../../screens/admin/admin_users_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/cards/album_screen.dart';
import '../../screens/cards/card_detail_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/auth/splash_screen.dart';
import '../../screens/dev/dev_screen_index.dart';
import '../../screens/game/game_screen.dart';
import '../../screens/game/narrator_screen.dart';
import '../../screens/game/role_reveal_screen.dart';
import '../../screens/game/rules_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/placeholder_screen.dart';
import '../../screens/room/create_room_screen.dart';
import '../../screens/room/join_room_screen.dart';
import '../../screens/rewards/result_screen.dart';
import '../../screens/rewards/rewards_screen.dart';
import '../../screens/room/lobby_screen.dart';
import '../../screens/shell/main_shell.dart';
import '../../screens/social/edit_profile_screen.dart';
import '../../screens/social/friends_screen.dart';
import '../../screens/social/history_screen.dart';
import '../../screens/social/notifications_screen.dart';
import '../../screens/social/profile_screen.dart';
import '../../screens/social/settings_screen.dart';
import '../constants/strings.dart';
import '../permissions/app_permission.dart';
import '../utils/user_status.dart';
import 'app_routes.dart';

/// Alt navigasyonlu kabuğun (ShellRoute) içindeki sekmeler.
const shellRoutes = {
  AppRoute.home,
  AppRoute.cards,
  AppRoute.leaderboard,
  AppRoute.profile,
};

/// SnackBar'ları router'dan (ör. yetki reddi) gösterebilmek için.
final rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

const _authRoutes = {AppRoute.login, AppRoute.register, AppRoute.forgotPassword};

/// Rota → gereken yetkilerden EN AZ BİRİ (docs/05 §4 "Erişim", docs/modules/admin.md §2).
/// Arayüz koruması kullanıcı deneyimi içindir; asıl koruma firestore.rules'tadır.
const _routePermissions = <AppRoute, Set<AppPermission>>{
  AppRoute.roomCreate: {AppPermission.roomCreate},
  AppRoute.roomJoin: {AppPermission.roomJoin},
  AppRoute.lobby: {AppPermission.roomJoin, AppPermission.roomCreate},
  AppRoute.roleReveal: {AppPermission.roomJoin},
  AppRoute.game: {AppPermission.roomJoin},
  AppRoute.narrator: {AppPermission.roomCreate},
  AppRoute.gameResult: {AppPermission.roomJoin, AppPermission.roomCreate},
  AppRoute.rewards: {AppPermission.roomJoin},
  AppRoute.friends: {AppPermission.roomJoin},
  AppRoute.admin: {AppPermission.statsRead},
  AppRoute.adminUsers: {AppPermission.userReadAll},
  AppRoute.adminCards: {AppPermission.cardCreate, AppPermission.cardUpdate},
  AppRoute.adminCardEdit: {AppPermission.cardCreate, AppPermission.cardUpdate},
  AppRoute.adminGameRoles: {AppPermission.gameRoleManage},
  AppRoute.adminReports: {AppPermission.reportManage},
};

/// Uygulama yönlendiricisi – docs/05-ui-ux-guidelines.md §3–4, docs/06 §3
final appRouterProvider = Provider<GoRouter>((ref) {
  // Oturum, kullanıcı dokümanı veya yetkiler değişince yönlendirmeyi yeniden değerlendir.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authStateProvider, (_, _) => refresh.value++);
  ref.listen(currentUserProvider, (_, _) => refresh.value++);
  ref.listen(currentPermissionsProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoute.splash.path,
    refreshListenable: refresh,
    redirect: (context, state) => _redirect(ref, state),
    routes: [
      GoRoute(path: AppRoute.splash.path, name: AppRoute.splash.name,
          builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoute.login.path, name: AppRoute.login.name,
          builder: (_, _) => const LoginScreen()),
      GoRoute(path: AppRoute.register.path, name: AppRoute.register.name,
          builder: (_, _) => const RegisterScreen()),
      GoRoute(path: AppRoute.forgotPassword.path, name: AppRoute.forgotPassword.name,
          builder: (_, _) => const ForgotPasswordScreen()),

      // DİKKAT: Sıra önemli. Sabit yollar (/room/create, /profile/edit)
      // parametreli yollardan (/room/:roomId, /profile/:uid) ÖNCE gelmeli.
      GoRoute(path: AppRoute.roomCreate.path, name: AppRoute.roomCreate.name,
          builder: (_, _) => const CreateRoomScreen()),
      GoRoute(path: AppRoute.roomJoin.path, name: AppRoute.roomJoin.name,
          builder: (_, _) => const JoinRoomScreen()),
      GoRoute(path: AppRoute.lobby.path, name: AppRoute.lobby.name,
          builder: (_, state) => LobbyScreen(roomId: state.pathParameters['roomId']!)),
      GoRoute(path: AppRoute.roleReveal.path, name: AppRoute.roleReveal.name,
          builder: (_, state) => RoleRevealScreen(gameId: state.pathParameters['gameId']!)),
      GoRoute(path: AppRoute.narrator.path, name: AppRoute.narrator.name,
          builder: (_, state) => NarratorScreen(gameId: state.pathParameters['gameId']!)),
      GoRoute(path: AppRoute.gameResult.path, name: AppRoute.gameResult.name,
          builder: (_, state) => ResultScreen(gameId: state.pathParameters['gameId']!)),
      GoRoute(path: AppRoute.rewards.path, name: AppRoute.rewards.name,
          builder: (_, state) => RewardsScreen(gameId: state.pathParameters['gameId']!)),
      GoRoute(path: AppRoute.game.path, name: AppRoute.game.name,
          builder: (_, state) => GameScreen(gameId: state.pathParameters['gameId']!)),
      GoRoute(path: AppRoute.rules.path, name: AppRoute.rules.name,
          builder: (_, _) => const RulesScreen()),
      GoRoute(path: AppRoute.cardDetail.path, name: AppRoute.cardDetail.name,
          builder: (_, state) => CardDetailScreen(cardId: state.pathParameters['cardId']!)),
      GoRoute(path: AppRoute.userProfile.path, name: AppRoute.userProfile.name,
          builder: (_, state) => ProfileScreen(uid: state.pathParameters['uid']!)),
      GoRoute(path: AppRoute.profileEdit.path, name: AppRoute.profileEdit.name,
          builder: (_, _) => const EditProfileScreen()),
      GoRoute(path: AppRoute.history.path, name: AppRoute.history.name,
          builder: (_, _) => const HistoryScreen()),
      GoRoute(path: AppRoute.historyDetail.path, name: AppRoute.historyDetail.name,
          builder: (_, state) => HistoryDetailScreen(gameId: state.pathParameters['gameId']!)),
      GoRoute(path: AppRoute.friends.path, name: AppRoute.friends.name,
          builder: (_, _) => const FriendsScreen()),
      GoRoute(path: AppRoute.notifications.path, name: AppRoute.notifications.name,
          builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: AppRoute.settings.path, name: AppRoute.settings.name,
          builder: (_, _) => const SettingsScreen()),
      // Yönetim – yetki koruması _redirect + _routePermissions'ta (T-AD-03)
      GoRoute(path: AppRoute.admin.path, name: AppRoute.admin.name,
          builder: (_, _) => const AdminDashboardScreen()),
      GoRoute(path: AppRoute.adminUsers.path, name: AppRoute.adminUsers.name,
          builder: (_, _) => const AdminUsersScreen()),
      GoRoute(path: AppRoute.adminCardEdit.path, name: AppRoute.adminCardEdit.name,
          builder: (_, state) => AdminCardEditScreen(cardId: state.uri.queryParameters['cardId'])),
      GoRoute(path: AppRoute.adminCards.path, name: AppRoute.adminCards.name,
          builder: (_, _) => const AdminCardsScreen()),
      GoRoute(path: AppRoute.adminGameRoles.path, name: AppRoute.adminGameRoles.name,
          builder: (_, _) => const AdminGameRolesScreen()),
      GoRoute(path: AppRoute.adminReports.path, name: AppRoute.adminReports.name,
          builder: (_, _) => const AdminReportsScreen()),

      GoRoute(
        path: AppRoute.devScreens.path,
        name: AppRoute.devScreens.name,
        builder: (_, _) => const DevScreenIndex(),
      ),

      // Alt navigasyon kabuğu: Ana Sayfa · Albüm · Liderlik · Profil
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoute.home.path, name: AppRoute.home.name,
                builder: (_, _) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoute.cards.path, name: AppRoute.cards.name,
                builder: (_, _) => const AlbumScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoute.leaderboard.path, name: AppRoute.leaderboard.name,
                builder: (_, _) => LeaderboardScreen(
                      leading: IconButton(
                        tooltip: 'Menü',
                        icon: const Icon(Icons.menu_rounded),
                        onPressed: () => shellScaffoldKey.currentState?.openDrawer(),
                      ),
                    )),
          ]),
          StatefulShellBranch(
            initialLocation: AppRoute.profile.demo, // /profile/me
            routes: [
              GoRoute(path: AppRoute.profile.path, name: AppRoute.profile.name,
                  builder: (_, state) => ProfileScreen(uid: state.pathParameters['uid']!)),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => PlaceholderScreen.notFound(state.uri.toString()),
  );
});

/// Yönlendirme kuralları (FR-AUTH-05, FR-AUTH-08, docs/06 §3):
/// 1. Oturum durumu belli değil → Splash
/// 2. Oturum yok → yalnızca giriş/kayıt/şifre ekranları
/// 3. Oturum var ama kullanıcı dokümanı henüz yok (kayıt sürüyor) → olduğu yerde bekle
/// 4. Oturum var → giriş ekranlarından ana sayfaya
/// 5. Askıdaki kullanıcı ve yetkisiz rotalar → ana sayfa
String? _redirect(Ref ref, GoRouterState state) {
  final route = _routeOf(state);
  final isAuthRoute = _authRoutes.contains(route);
  final isSplash = route == AppRoute.splash;

  final auth = ref.read(authStateProvider);
  if (!auth.hasValue) return isSplash ? null : AppRoute.splash.path;

  if (auth.value == null) return isAuthRoute ? null : AppRoute.login.path;

  final user = ref.read(currentUserProvider).value;
  if (user == null) return (isAuthRoute || isSplash) ? null : AppRoute.splash.path;

  if (isAuthRoute || isSplash) return AppRoute.home.path;

  final required = _routePermissions[route];
  if (required == null) return null;

  if (user.isSuspendedNow) {
    _notify('Hesabın askıda olduğu için bu bölüme erişemezsin.');
    return AppRoute.home.path;
  }

  final perms = ref.read(currentPermissionsProvider);
  if (!perms.hasValue) return null; // yetkiler yükleniyor; gelince tekrar değerlendirilir
  if (!required.any(perms.value!.contains)) {
    _notify(AppStrings.noPagePermission);
    return AppRoute.home.path;
  }
  return null;
}

AppRoute? _routeOf(GoRouterState state) {
  final name = state.topRoute?.name;
  if (name == null) return null;
  return AppRoute.values.asNameMap()[name];
}

void _notify(String message) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    rootMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  });
}
