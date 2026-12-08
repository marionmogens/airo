import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/content.dart';
import '../models/room_model.dart';
import '../services/ispu.dart';
import '../state/app_state.dart';
import '../theme/airo_theme.dart';
import '../widgets/airo_card.dart';
import '../widgets/aro_mascot.dart';
import '../widgets/celebration.dart';
import '../widgets/charts.dart';
import '../widgets/location_picker.dart';
import '../widgets/score_ring.dart';

class HomeTab extends StatefulWidget {
  final AppState state;
  const HomeTab({super.key, required this.state});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  Timer? _timer;
  AirAction? _running;
  int _remaining = 0;
  int _total = 0;
  String? _selectedId;
  int _tipIndex = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start(AirAction a) {
    _timer?.cancel();
    setState(() {
      _running = a;
      _total = a.minutes * 60;
      _remaining = _total;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 1) {
        t.cancel();
        _finish();
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _finish() {
    _timer?.cancel();
    final a = _running;
    if (a == null || !mounted) return;
    final result = widget.state.completeAction(a);
    setState(() {
      _running = null;
      _remaining = 0;
      _selectedId = null;
    });
    showCelebration(context, result);
  }

  void _cancel() {
    _timer?.cancel();
    setState(() {
      _running = null;
      _remaining = 0;
    });
  }

  String _mmss(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final room = state.activeRoom;
    final eval = state.evaluation;
    final color = AiroColors.forStatus(eval.status);
    final inkColor = AiroColors.inkForStatus(eval.status);

    return RefreshIndicator(
      onRefresh: state.refreshOutdoor,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _locationPill(context, state),
          const SizedBox(height: 10),
          _roomChips(state),
          const SizedBox(height: 12),
          _hero(room, eval, color, inkColor),
          const SizedBox(height: 12),
          _recommendation(eval),
          const SizedBox(height: 12),
          _outdoorCard(state),
          const SizedBox(height: 12),
          _adviceCard(state),
          const SizedBox(height: 12),
          _tipCard(),
        ],
      ),
    );
  }

  Widget _locationPill(BuildContext context, AppState state) {
    final p = state.place;
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => showLocationPicker(context, state),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AiroColors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.place_rounded,
                size: 18,
                color: AiroColors.primaryDark,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  p == null
                      ? 'Pilih lokasi'
                      : (p.subtitle.isEmpty
                            ? p.name
                            : '${p.name}, ${p.subtitle.split(', ').first}'),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.expand_more_rounded, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roomChips(AppState state) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: state.rooms.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final r = state.rooms[i];
          return ChoiceChip(
            label: Text(r.name),
            selected: i == state.activeRoomIndex,
            onSelected: _running != null ? null : (_) => state.selectRoom(i),
          );
        },
      ),
    );
  }

  Widget _hero(RoomModel room, AirEvaluation eval, Color color, Color ink) {
    final mood = moodForStatus(eval.status);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AroMascot(mood: mood, size: 112),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                      bottomLeft: Radius.circular(4),
                    ),
                  ),
                  child: Text(
                    eval.headline,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              ScoreRing(score: eval.score, color: color, size: 104),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusChip(
                      label: eval.status,
                      color: color,
                      textColor: ink,
                    ),
                    const SizedBox(height: 10),
                    _metric(
                      Icons.cloud_outlined,
                      'CO2 perkiraan',
                      '${eval.estimatedCo2} ppm',
                    ),
                    const SizedBox(height: 6),
                    _metric(
                      Icons.grain,
                      'PM2.5 dalam ruangan',
                      '${eval.indoorPm25.toStringAsFixed(1)} µg/m³',
                    ),
                    const SizedBox(height: 6),
                    _metric(
                      Icons.timer_outlined,
                      'Mencapai 1.000 ppm',
                      eval.minutesToCo2Limit == null
                          ? 'tidak dalam 4 jam'
                          : (eval.minutesToCo2Limit == 0
                                ? 'sudah terlewati'
                                : '${eval.minutesToCo2Limit} menit lagi'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AiroColors.muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: AiroColors.muted),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }

  Widget _recommendation(AirEvaluation eval) {
    if (_running != null) {
      final a = _running!;
      final progress = _total == 0 ? 0.0 : 1 - _remaining / _total;
      return AiroCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle('Sedang berjalan: ${a.title}'),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: AiroColors.primary.withValues(alpha: 0.15),
                color: AiroColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Sisa waktu ${_mmss(_remaining)}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _cancel,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _finish,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Selesai sekarang'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final actionable = eval.options.where((o) => o.id != 'stay').toList();
    final stay = eval.options.firstWhere((o) => o.id == 'stay');

    if (eval.best == null) {
      return AiroCard(
        child: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AiroColors.aman,
              size: 30,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Tidak ada yang perlu dilakukan sekarang. Pertahankan sirkulasi udara seperti ini.',
                style: TextStyle(fontWeight: FontWeight.w700, height: 1.3),
              ),
            ),
          ],
        ),
      );
    }

    final selected = actionable.firstWhere(
      (o) => o.id == _selectedId,
      orElse: () => eval.best!,
    );

    return AiroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Yang sebaiknya kamu lakukan'),
          const SizedBox(height: 10),
          for (final o in actionable) ...[
            _optionTile(eval, o, o.id == selected.id, o.id == eval.best!.id),
            const SizedBox(height: 8),
          ],
          Text(
            'Jika dibiarkan: skor ${eval.score} → ${stay.projectedScore} dalam ${stay.minutes} menit.',
            style: const TextStyle(fontSize: 12, color: AiroColors.muted),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => _start(selected),
            child: Text('Mulai · ${selected.minutes} menit'),
          ),
        ],
      ),
    );
  }

  Widget _optionTile(
    AirEvaluation eval,
    AirAction o,
    bool selected,
    bool isBest,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => setState(() => _selectedId = o.id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? AiroColors.primary.withValues(alpha: 0.07)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AiroColors.primary : AiroColors.line,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: AiroColors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          o.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (isBest) ...[
                        const SizedBox(width: 8),
                        const StatusChip(
                          label: 'Terbaik',
                          color: AiroColors.sun,
                          textColor: Color(0xFF7A5200),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Skor ${eval.score} → ${o.projectedScore} · CO2 ≈ ${o.projectedCo2} ppm',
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
      ),
    );
  }

  Widget _outdoorCard(AppState state) {
    final o = state.outdoor;
    final level = ispuLevel(o.pm25);
    final color = AiroColors.forIspu(level);
    final bestIdx = bestWindowStart(o.hourlyPm25);
    final h1 = (o.startHour + bestIdx) % 24;
    final h2 = (h1 + 2) % 24;
    String hh(int h) => '${h.toString().padLeft(2, '0')}.00';

    return AiroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            'Udara luar · ${(state.place?.name ?? '')}',
            trailing: state.loadingOutdoor
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  )
                : IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: state.refreshOutdoor,
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Perbarui',
                  ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                o.pm25.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'µg/m³ PM2.5',
                style: TextStyle(color: AiroColors.muted, fontSize: 12),
              ),
              const Spacer(),
              StatusChip(
                label: ispuLabel(level),
                color: color,
                textColor: AiroColors.ink,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'PM10 ${o.pm10.toStringAsFixed(0)} µg/m³'
            '${o.usAqi != null ? ' · US AQI ${o.usAqi}' : ''}',
            style: const TextStyle(fontSize: 12, color: AiroColors.muted),
          ),
          const SizedBox(height: 14),
          const Text(
            '24 jam ke depan',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
          const SizedBox(height: 6),
          HourlyBars(
            values: o.hourlyPm25,
            startHour: o.startHour,
            bestStart: bestIdx,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.wb_twilight_rounded,
                size: 18,
                color: AiroColors.primaryDark,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  bestIdx == 0
                      ? 'Sekarang termasuk jam paling segar (${hh(h1)}–${hh(h2)}).'
                      : 'Jam paling segar untuk buka jendela atau olahraga: ${hh(h1)}–${hh(h2)}.',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            o.isFallback
                ? 'Data contoh karena belum ada koneksi. Tarik layar ke bawah untuk coba lagi.'
                : 'Sumber: Open-Meteo${o.updatedAt != null ? ' · diperbarui ${DateFormat('HH.mm').format(o.updatedAt!)}' : ''}. Kategori mengacu ambang ISPU (perkiraan).',
            style: const TextStyle(fontSize: 11, color: AiroColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _adviceCard(AppState state) {
    final items = outdoorAdvice(state.outdoor.pm25, state.sensitive);
    IconData iconFor(String k) {
      switch (k) {
        case 'run':
          return Icons.directions_run;
        case 'mask':
          return Icons.masks;
        default:
          return Icons.window;
      }
    }

    Color colorFor(int lv) => lv == 0
        ? AiroColors.aman
        : (lv == 1 ? AiroColors.sirkulasi : AiroColors.tidakSehat);
    Color inkFor(int lv) => lv == 0
        ? AiroColors.inkForStatus('Aman')
        : (lv == 1
              ? AiroColors.inkForStatus('Perlu Sirkulasi')
              : AiroColors.inkForStatus('Tidak Sehat'));

    return AiroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Aman keluar rumah?'),
          const SizedBox(height: 10),
          for (final it in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colorFor(it.level).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(iconFor(it.key), color: inkFor(it.level)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          it.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          it.verdict,
                          style: TextStyle(
                            color: inkFor(it.level),
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (state.sensitive)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'Mode sensitif aktif: saran dibuat lebih hati-hati.',
                style: TextStyle(fontSize: 11, color: AiroColors.muted),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tipCard() {
    return AiroCard(
      color: AiroColors.mint,
      borderColor: AiroColors.line,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, size: 20),
              SizedBox(width: 8),
              Text(
                'Tahukah kamu?',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            airTips[_tipIndex % airTips.length],
            style: const TextStyle(height: 1.35, fontWeight: FontWeight.w600),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _tipIndex++),
              child: const Text('Tips lain'),
            ),
          ),
        ],
      ),
    );
  }
}
