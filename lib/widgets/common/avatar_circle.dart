import 'package:flutter/material.dart';

/// Hazır avatarlar – görsel dosyası gerektirmez (emoji + renk).
/// `users.avatarId` alanında anahtar ('avatar_1' … 'avatar_8') saklanır.
abstract final class Avatars {
  static const items = <String, (String, Color)>{
    'avatar_1': ('🧛', Color(0xFFB3122E)),
    'avatar_2': ('🦇', Color(0xFF4B3B6B)),
    'avatar_3': ('🌙', Color(0xFF2E4A7A)),
    'avatar_4': ('🕯️', Color(0xFFB7801F)),
    'avatar_5': ('🧄', Color(0xFF6B7F4A)),
    'avatar_6': ('🐺', Color(0xFF5A5A66)),
    'avatar_7': ('🧙', Color(0xFF6A3E8C)),
    'avatar_8': ('🎩', Color(0xFF3A2F2A)),
  };

  static List<String> get ids => items.keys.toList();
}

class AvatarCircle extends StatelessWidget {
  const AvatarCircle({super.key, required this.avatarId, this.size = 48, this.selected = false});

  final String avatarId;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final (emoji, color) = Avatars.items[avatarId] ?? Avatars.items['avatar_1']!;
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.35),
        border: Border.all(
          color: selected ? scheme.secondary : color.withValues(alpha: 0.8),
          width: selected ? 3 : 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}
