import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/strings.dart';
import '../core/router/app_routes.dart';
import '../widgets/state_views/empty_view.dart';
import 'shell/main_shell.dart';

/// Henüz yazılmamış ekranlar için geçici ekran.
/// Her ekran kendi prompt'unda gerçek hâliyle değiştirilecek (docs/prompts/00-how-to-use.md).
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.route,
    this.params = const {},
    this.showBack = true,
  }) : _notFoundPath = null;

  const PlaceholderScreen.notFound(String path, {super.key})
      : route = AppRoute.home,
        params = const {},
        showBack = true,
        _notFoundPath = path;

  final AppRoute route;
  final Map<String, String> params;
  final bool showBack;
  final String? _notFoundPath;

  @override
  Widget build(BuildContext context) {
    final notFound = _notFoundPath != null;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: showBack,
        // Kabuk sekmelerinde yan menü düğmesi
        leading: showBack
            ? null
            : IconButton(
                tooltip: 'Menü',
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => shellScaffoldKey.currentState?.openDrawer(),
              ),
        title: Text(notFound ? 'Sayfa bulunamadı' : route.title),
        actions: [
          IconButton(
            tooltip: AppStrings.devScreenIndex,
            icon: const Icon(Icons.map_outlined),
            onPressed: () => context.push(AppRoute.devScreens.path),
          ),
        ],
      ),
      body: notFound
          ? EmptyView(
              icon: Icons.explore_off_outlined,
              title: 'Bu yol köyde yok',
              message: _notFoundPath,
              actionLabel: AppStrings.navHome,
              onAction: () => context.go(AppRoute.home.path),
            )
          : EmptyView(
              icon: Icons.construction_rounded,
              title: '${route.screenId} · ${route.title}',
              message: [
                AppStrings.placeholderNote,
                if (params.isNotEmpty)
                  params.entries.map((e) => '${e.key}: ${e.value}').join('\n'),
              ].join('\n\n'),
              footer: Text(
                route.path,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
              ),
            ),
    );
  }
}
