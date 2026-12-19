import 'package:flutter/material.dart';

import '../../../models/models.dart';
import '../../../widgets/common/avatar_circle.dart';

/// Oyuncu seçme ızgarası (gece hedefi, oy). Ölüler gri ve çatlak görünür.
class PlayerGrid extends StatelessWidget {
  const PlayerGrid({
    super.key,
    required this.players,
    this.selectedId,
    this.onTap,
    this.enabled,
    this.badges = const {},
    this.labels = const {},
  });

  final List<GamePlayer> players;
  final String? selectedId;
  final ValueChanged<GamePlayer>? onTap;

  /// Hangi oyuncular seçilebilir (null → hepsi)
  final bool Function(GamePlayer)? enabled;

  /// Oyuncu → küçük rozet metni (ör. oy sayısı)
  final Map<String, String> badges;

  /// Oyuncu → alt etiket (ör. rol adı)
  final Map<String, String> labels;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth > 600 ? 5 : 3; // tablet: 5, telefon: 3
        return GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.85,
          children: [
            for (final p in players)
              () {
                final can = (enabled?.call(p) ?? true) && onTap != null;
                final selected = p.uid == selectedId;
                return Opacity(
                  opacity: p.isAlive ? (can || selected ? 1 : 0.5) : 0.35,
                  child: Material(
                    color: selected ? scheme.primary.withValues(alpha: 0.3) : scheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: can ? () => onTap!(p) : null,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: selected ? scheme.secondary : Colors.transparent, width: 2),
                        ),
                        padding: const EdgeInsets.all(6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                AvatarCircle(avatarId: p.avatarId, size: 48),
                                if (!p.isAlive)
                                  const Positioned.fill(child: Center(child: Text('✖', style: TextStyle(fontSize: 28)))),
                                if (badges[p.uid] case final b?)
                                  Positioned(
                                    right: -8,
                                    top: -6,
                                    child: CircleAvatar(
                                      radius: 11,
                                      backgroundColor: scheme.secondary,
                                      child: Text(b, style: TextStyle(fontSize: 11, color: scheme.onSecondary)),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(p.displayName, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                            if (labels[p.uid] case final l?)
                              Text(l, maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelSmall),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }(),
          ],
        );
      },
    );
  }
}
