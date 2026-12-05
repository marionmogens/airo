import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/airo_theme.dart';
import 'aro_mascot.dart';

/// Perayaan kecil setelah pengguna menyelesaikan tindakan sirkulasi.
Future<void> showCelebration(BuildContext context, ActionResult r) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      final improved = r.after > r.before;
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AroMascot(mood: AroMood.happy, size: 140),
            const SizedBox(height: 4),
            Text(
              improved ? 'Udara segar lagi!' : 'Tindakan selesai',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              'Skor ruangan ${r.before} → ${r.after}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AiroColors.muted,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _pill(Icons.star_rounded, '+${r.points} poin', AiroColors.sun),
                _pill(
                  Icons.local_fire_department_rounded,
                  'Streak ${r.streak} hari',
                  AiroColors.waspada,
                ),
              ],
            ),
            if (r.levelUp) ...[
              const SizedBox(height: 12),
              Text(
                'Aro naik level: ${r.levelName}!',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AiroColors.primaryDark,
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Siap!'),
            ),
          ],
        ),
      );
    },
  );
}

Widget _pill(IconData icon, String text, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AiroColors.ink),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    ),
  );
}
