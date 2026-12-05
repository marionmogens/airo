import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/journey.dart';
import '../state/app_state.dart';
import '../theme/airo_theme.dart';
import '../widgets/airo_card.dart';
import '../widgets/aro_mascot.dart';
import '../models/room_model.dart';

/// Gamifikasi ringan: level Aro, streak harian, lencana, dan riwayat tindakan.
class JourneyTab extends StatelessWidget {
  final AppState state;
  const JourneyTab({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final points = state.points;
    final idx = state.level;
    final cur = aroLevels[idx];
    final next = idx + 1 < aroLevels.length ? aroLevels[idx + 1] : null;
    final fraction = next == null
        ? 1.0
        : (points - cur.minPoints) / (next.minPoints - cur.minPoints);
    final streak = state.streak;
    final badges = badgesFor(state.logs, streak);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        AiroCard(
          child: Column(
            children: [
              Row(
                children: [
                  const AroMascot(mood: AroMood.happy, size: 96),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Level ${idx + 1}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AiroColors.muted,
                          ),
                        ),
                        Text(
                          cur.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: math.min(1.0, math.max(0.0, fraction)),
                            minHeight: 10,
                            backgroundColor: AiroColors.primary.withValues(
                              alpha: 0.15,
                            ),
                            color: AiroColors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          next == null
                              ? '$points poin · level tertinggi'
                              : '$points / ${next.minPoints} poin menuju ${next.name}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AiroColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _stat(
                      Icons.local_fire_department_rounded,
                      '$streak hari',
                      'Streak',
                      AiroColors.waspada,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _stat(
                      Icons.air_rounded,
                      '${state.logs.length}x',
                      'Udara disegarkan',
                      AiroColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AiroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Lencana'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final b in badges) _badge(b)],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AiroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Riwayat'),
              const SizedBox(height: 8),
              if (state.logs.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Belum ada aktivitas. Selesaikan rekomendasi pertama di Beranda, dan Aro akan mulai tumbuh!',
                    style: TextStyle(color: AiroColors.muted, height: 1.35),
                  ),
                )
              else
                for (final l in state.logs.take(30)) _logTile(l),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stat(IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: AiroColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(AiroBadge b) {
    final on = b.unlocked;
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: on ? AiroColors.sun.withValues(alpha: 0.25) : AiroColors.bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: on ? AiroColors.sun : AiroColors.line,
          width: on ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            on ? Icons.emoji_events_rounded : Icons.lock_outline_rounded,
            color: on ? const Color(0xFF9A6A00) : AiroColors.muted,
          ),
          const SizedBox(height: 6),
          Text(
            b.title,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: on ? AiroColors.ink : AiroColors.muted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            b.desc,
            style: const TextStyle(fontSize: 11, color: AiroColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _logTile(ActionLog l) {
    final gain = l.scoreAfter - l.scoreBefore;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AiroColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.air_rounded, color: AiroColors.primaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l.roomName} · ${l.actionTitle}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  'Skor ${l.scoreBefore} → ${l.scoreAfter}'
                  '${gain > 0 ? ' (+$gain)' : ''} · '
                  '${DateFormat('d MMM, HH.mm', 'id_ID').format(l.timestamp)}',
                  style: const TextStyle(fontSize: 12, color: AiroColors.muted),
                ),
              ],
            ),
          ),
          Text(
            '+${l.points}',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: AiroColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
