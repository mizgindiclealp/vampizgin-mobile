import 'package:flutter/material.dart';

/// Vampizgin Gazetesi görünümü – Mizgin duyuruları (docs/05 §5 S11)
class Newspaper extends StatelessWidget {
  const Newspaper({super.key, required this.day, required this.text});

  final int day;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEDE3CF),
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(blurRadius: 12, color: Colors.black54)],
      ),
      child: DefaultTextStyle(
        style: const TextStyle(color: Color(0xFF2A2118)),
        child: Column(
          children: [
            Text('VAMPİZGİN GAZETESİ',
                style: theme.textTheme.headlineSmall?.copyWith(color: const Color(0xFF2A2118), fontWeight: FontWeight.w800)),
            Text('Gün $day · Mizgin olsun!', style: const TextStyle(fontStyle: FontStyle.italic)),
            const Divider(color: Color(0xFF2A2118), thickness: 2),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: const Color(0xFF2A2118),
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NoteBox extends StatelessWidget {
  const NoteBox({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.secondary),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: const TextStyle(fontStyle: FontStyle.italic)),
      );
}
