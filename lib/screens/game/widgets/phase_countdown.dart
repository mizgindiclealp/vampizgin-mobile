import 'dart:async';

import 'package:flutter/material.dart';

/// Faz geri sayımı – games.phaseEndsAt'e göre (docs/03 §5). FR-GAME-06
class PhaseCountdown extends StatefulWidget {
  const PhaseCountdown({super.key, required this.endsAt, this.style});

  final DateTime? endsAt;
  final TextStyle? style;

  @override
  State<PhaseCountdown> createState() => _PhaseCountdownState();
}

class _PhaseCountdownState extends State<PhaseCountdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final end = widget.endsAt;
    if (end == null) return const SizedBox.shrink();
    final left = end.difference(DateTime.now());
    final secs = left.isNegative ? 0 : left.inSeconds;
    final text = '${(secs ~/ 60).toString().padLeft(2, '0')}:${(secs % 60).toString().padLeft(2, '0')}';
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Kalan süre $secs saniye',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hourglass_bottom_rounded, size: 18, color: secs <= 10 ? scheme.error : scheme.secondary),
          const SizedBox(width: 4),
          Text(
            secs == 0 ? 'Süre doldu' : text,
            style: (widget.style ?? Theme.of(context).textTheme.titleMedium)
                ?.copyWith(color: secs <= 10 ? scheme.error : null, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}
