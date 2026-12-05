import 'dart:math';

import 'package:flutter/material.dart';

import '../models/room_model.dart';
import '../services/air_engine_service.dart';
import '../state/app_state.dart';
import '../theme/airo_theme.dart';
import '../widgets/airo_card.dart';
import '../widgets/charts.dart';

/// Laboratorium mini: ubah kondisi ruangan dan lihat proyeksi CO2 3 jam ke depan.
class SimulationTab extends StatelessWidget {
  final AppState state;
  const SimulationTab({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final room = state.activeRoom;
    final eval = state.evaluation;
    final maxPeople = max(2, room.maxCapacity);
    final people = min(room.currentPeople, maxPeople).toDouble();

    final current = AirEngine.co2Curve(room, ventOn: room.ventilationOn);
    final alternative = AirEngine.co2Curve(room, ventOn: !room.ventilationOn);
    final verb = AirEngine.ventVerb(room).toLowerCase();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        AiroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle('Atur kondisi · ${room.name}'),
              const SizedBox(height: 8),
              _sliderRow(
                label: 'Jumlah orang',
                valueText: '${room.currentPeople} orang',
                slider: Slider(
                  value: people,
                  min: 1,
                  max: maxPeople.toDouble(),
                  divisions: maxPeople - 1,
                  onChanged: (v) {
                    room.currentPeople = v.round();
                    state.touch();
                  },
                ),
              ),
              _sliderRow(
                label: 'Sudah berapa lama di ruangan',
                valueText: '${room.durationMinutes} menit',
                slider: Slider(
                  value: room.durationMinutes.clamp(0, 180).toDouble(),
                  min: 0,
                  max: 180,
                  divisions: 36,
                  onChanged: (v) {
                    room.durationMinutes = v.round();
                    state.touch();
                  },
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${AirEngine.ventVerb(room)} (sedang berjalan)',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                value: room.ventilationOn,
                activeColor: AiroColors.primary,
                onChanged: (v) {
                  room.ventilationOn = v;
                  state.touch();
                },
              ),
              if (room.hasPurifier)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Air purifier menyala',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Menurunkan PM2.5, bukan CO2'),
                  value: room.purifierOn,
                  activeColor: AiroColors.primary,
                  onChanged: (v) {
                    room.purifierOn = v;
                    state.touch();
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AiroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Proyeksi CO2 3 jam ke depan'),
              const SizedBox(height: 4),
              Text(
                'Skor sekarang ${eval.score} (${eval.status}) · CO2 ≈ ${eval.estimatedCo2} ppm',
                style: const TextStyle(fontSize: 12, color: AiroColors.muted),
              ),
              const SizedBox(height: 10),
              Co2Chart(
                series: [
                  ChartSeries(alternative, AiroColors.primary, dashed: true),
                  ChartSeries(current, AiroColors.ink),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  _legend(
                    AiroColors.ink,
                    room.ventilationOn
                        ? 'Kondisi sekarang ($verb)'
                        : 'Kondisi sekarang (tertutup)',
                  ),
                  _legend(
                    AiroColors.primary,
                    room.ventilationOn ? 'Jika ditutup' : 'Jika $verb',
                    dashed: true,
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
              const SectionTitle('Bandingkan tindakan (15 menit)'),
              const SizedBox(height: 10),
              for (final o in eval.options) _compareRow(eval, o),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: state.startFreshSession,
          icon: const Icon(Icons.restart_alt_rounded),
          label: const Text('Mulai sesi baru (udara segar)'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Model: keseimbangan massa satu zona dengan asumsi awal (laju napas 0,3 L/menit per orang, kebocoran alami 0,3 pergantian udara/jam). '
          'Hasilnya estimasi, bukan hasil ukur sensor.',
          style: TextStyle(fontSize: 11, color: AiroColors.muted),
        ),
      ],
    );
  }

  Widget _sliderRow({
    required String label,
    required String valueText,
    required Widget slider,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            Text(
              valueText,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: AiroColors.primaryDark,
              ),
            ),
          ],
        ),
        slider,
      ],
    );
  }

  Widget _legend(Color c, String text, {bool dashed = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 4,
          decoration: BoxDecoration(
            color: dashed ? c.withValues(alpha: 0.6) : c,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _compareRow(AirEvaluation eval, AirAction o) {
    final color = AiroColors.forStatus(AirEngine.statusFor(o.projectedScore));
    final isBest = eval.best != null && eval.best!.id == o.id;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  o.title,
                  style: TextStyle(
                    fontWeight: isBest ? FontWeight.w900 : FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${o.projectedScore}',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: o.projectedScore / 100,
              minHeight: 10,
              backgroundColor: color.withValues(alpha: 0.14),
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'CO2 ≈ ${o.projectedCo2} ppm',
            style: const TextStyle(fontSize: 11, color: AiroColors.muted),
          ),
        ],
      ),
    );
  }
}
