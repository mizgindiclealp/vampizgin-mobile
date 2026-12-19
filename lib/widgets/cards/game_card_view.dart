import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/models.dart';

/// Kart görselleri – docs/modules/card-rewards.md §5
/// `assets/cards/` altında kartın görseli varsa o kullanılır; yoksa nadirlik renginde emojili tasarım.
abstract final class CardArt {
  static const emojis = <String, String>{
    'village_square': '🏘️',
    'lord_of_night': '🧛',
    'dawn_keepers': '🌅',
    'sneakiest_vampire': '🦇',
    'saviour_doctor': '🧄',
    'sharp_eyed': '👁️',
    'last_bullet': '🔫',
    'star_of_night': '⭐',
    'immortal_villager': '🛡️',
    'last_laughing_fool': '🃏',
    'headline': '📰',
    'masked_lord': '🎭',
    'blood_moon': '🌕',
    // Tasarımcının yeni kartlar için seçebileceği ek görseller (S30)
    'wolf_howl': '🐺',
    'garlic_wreath': '🧅',
    'coffin': '⚰️',
    'candle': '🕯️',
    'raven': '🦉',
    'crown': '👑',
    'skull': '💀',
    'potion': '🧪',
    'full_moon_night': '🌙',
    'stake': '🗡️',
  };

  /// `assets/cards/` altındaki seçilebilir görseller (S30 açılır listesi)
  static List<String> get assetPaths => [for (final k in emojis.keys) 'assets/cards/$k.png'];

  static String _key(String path) => path.split('/').last.split('.').first;

  static String emoji(String cardId) => emojis[cardId] ?? '🂠';

  /// Kartın görseli: önce kart kimliği (seed kartları), sonra seçilen görsel dosyası.
  static String forCard(GameCard card) => emojis[card.id] ?? emojis[_key(card.imageAsset)] ?? '🂠';

  static String forAsset(String path) => emojis[_key(path)] ?? '🂠';

  /// Kartın nasıl kazanıldığı – kart detayında gösterilir (07-game-rules §7)
  static String ruleText(AwardRule r) => switch (r) {
        AwardRule.participation => 'Bir oyunu sonuna kadar oyna.',
        AwardRule.winAsVampire => 'Vampir olarak kazan.',
        AwardRule.winAsVillage => 'Köy takımında kazan.',
        AwardRule.sneakiestVampire => 'Vampir olarak, hiç oy almadan kazan.',
        AwardRule.doctorSave => 'Doktor olarak en az bir kişiyi kurtar.',
        AwardRule.seerFoundVampire => 'Gözcü olarak bir vampiri bul.',
        AwardRule.hunterTookVampire => 'Avcı olarak son kurşununla bir vampiri vur.',
        AwardRule.mvp => 'Oyunun MVP\'si seçil.',
        AwardRule.survivorAllNights => 'Hiç ölmeden kazanan takımda yer al.',
        AwardRule.jesterWin => 'Köy Delisi olarak oylamayla sürül ve kazan.',
        AwardRule.heraldHit => 'Haberci olarak ihbarında bir vampiri göster.',
        AwardRule.lordFooledSeer => 'Vampir Lordu olarak Gözcü\'yü kandır ve kazan.',
        AwardRule.luckyDrop => 'Her oyunun sonunda %3 şans. Yüzyılda bir doğar…',
      };
}

/// Kartın ön yüzü
class GameCardFace extends StatelessWidget {
  const GameCardFace({super.key, required this.card, this.width = 160, this.count});

  final GameCard card;
  final double width;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = card.rarity.color;
    final h = width / 0.714;
    final glow = switch (card.rarity) {
      Rarity.legendary => 18.0,
      Rarity.epic => 10.0,
      _ => 0.0,
    };
    return Container(
      width: width,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width * 0.08),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.withValues(alpha: 0.55), const Color(0xFF14111A)],
        ),
        border: Border.all(color: c, width: width * 0.02 + 1),
        boxShadow: [if (glow > 0) BoxShadow(color: c.withValues(alpha: 0.7), blurRadius: glow, spreadRadius: 1)],
      ),
      padding: EdgeInsets.all(width * 0.06),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(width * 0.05),
              child: Image.asset(
                card.imageAsset,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, _, _) => Center(
                  child: Text(CardArt.forCard(card), style: TextStyle(fontSize: width * 0.38)),
                ),
              ),
            ),
          ),
          SizedBox(height: width * 0.04),
          Text(
            card.name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontSize: width * 0.085,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: width * 0.02),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: width * 0.04, vertical: 2),
                decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(20)),
                child: Text(
                  card.rarity.label,
                  style: TextStyle(fontSize: width * 0.06, color: Colors.black, fontWeight: FontWeight.w600),
                ),
              ),
              if (count != null && count! > 1) ...[
                SizedBox(width: width * 0.03),
                Text('×$count', style: TextStyle(fontSize: width * 0.07, color: Colors.white)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Kartın arka yüzü (açılmamış kart)
class GameCardBack extends StatelessWidget {
  const GameCardBack({super.key, this.width = 160});

  final double width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: width / 0.714,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width * 0.08),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, const Color(0xFF2A0A12)],
        ),
        border: Border.all(color: scheme.secondary, width: 2),
      ),
      alignment: Alignment.center,
      child: Text('🌙', style: TextStyle(fontSize: width * 0.35)),
    );
  }
}

/// Sahip olunmayan kart: silüet + kilit (FR-CARD-02)
class LockedCard extends StatelessWidget {
  const LockedCard({super.key, required this.card, this.width = 160});

  final GameCard card;
  final double width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: width / 0.714,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width * 0.08),
        color: scheme.surface,
        border: Border.all(color: scheme.onSurfaceVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Opacity(
            opacity: 0.15,
            child: ColorFiltered(
              colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcATop),
              child: Text(CardArt.forCard(card), style: TextStyle(fontSize: width * 0.35)),
            ),
          ),
          Icon(Icons.lock_outline_rounded, size: width * 0.14, color: scheme.onSurfaceVariant),
          SizedBox(height: width * 0.03),
          Text('???', style: TextStyle(color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

/// Y ekseninde dönen kart (kart açma ve detay ekranı)
class FlipCard extends StatelessWidget {
  const FlipCard({super.key, required this.front, required this.back, required this.showFront});

  final Widget front;
  final Widget back;
  final bool showFront;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: showFront ? pi : 0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, angle, _) {
        final isFront = angle > pi / 2;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0015)
            ..rotateY(angle),
          child: isFront
              ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(pi), child: front)
              : back,
        );
      },
    );
  }
}
