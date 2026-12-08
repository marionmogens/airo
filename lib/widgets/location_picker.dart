import 'dart:async';

import 'package:flutter/material.dart';

import '../models/place.dart';
import '../services/location_service.dart';
import '../services/place_service.dart';
import '../state/app_state.dart';
import '../theme/airo_theme.dart';
import 'aro_mascot.dart';

/// Pemilih lokasi: pakai GPS, atau cari nama kota/daerah apa pun.
/// Harus ditaruh di tempat yang tingginya terbatas (sheet atau halaman penuh).
class LocationPicker extends StatefulWidget {
  final AppState state;
  final VoidCallback onDone;
  const LocationPicker({super.key, required this.state, required this.onDone});

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  final TextEditingController _q = TextEditingController();
  Timer? _debounce;
  List<Place> _results = [];
  bool _searching = false;
  bool _gpsLoading = false;
  bool _searched = false;
  String? _error;
  bool _canOpenSettings = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    if (v.trim().length < 2) {
      setState(() {
        _results = [];
        _searched = false;
        _error = null;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(v));
  }

  Future<void> _search(String v) async {
    setState(() {
      _searching = true;
      _error = null;
      _canOpenSettings = false;
    });
    try {
      final r = await PlaceService.search(v);
      if (!mounted || _q.text.trim() != v.trim()) return;
      setState(() {
        _results = r;
        _searched = true;
        _searching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _error = 'Tidak bisa mencari. Periksa internet kamu lalu coba lagi.';
      });
    }
  }

  Future<void> _useGps() async {
    setState(() {
      _gpsLoading = true;
      _error = null;
      _canOpenSettings = false;
    });
    final r = await LocationService.current();
    if (!mounted) return;
    if (r.place != null) {
      _pick(r.place!);
    } else {
      setState(() {
        _gpsLoading = false;
        _error = r.error;
        _canOpenSettings = r.canOpenSettings;
      });
    }
  }

  void _pick(Place p) {
    widget.state.setPlace(p);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final showRecents =
        _q.text.trim().length < 2 && widget.state.recentPlaces.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilledButton.icon(
          onPressed: _gpsLoading ? null : _useGps,
          icon: _gpsLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.my_location_rounded),
          label: Text(
            _gpsLoading ? 'Mencari lokasimu...' : 'Pakai lokasi saya',
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
            'Lokasi hanya dipakai untuk mengecek udara di sekitarmu dan disimpan di HP ini.',
            style: TextStyle(fontSize: 11, color: AiroColors.muted),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'atau cari nama kota atau daerah',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _q,
          onChanged: _onChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Contoh: Bandung, Grogol, Surabaya',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searching
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    ),
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AiroColors.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AiroColors.line),
            ),
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AiroColors.waspada,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (_canOpenSettings)
                  TextButton(
                    onPressed: LocationService.openSettings,
                    child: const Text('Buka pengaturan'),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              if (showRecents) ...[
                const Padding(
                  padding: EdgeInsets.only(top: 8, bottom: 2),
                  child: Text(
                    'Terakhir dipilih',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: AiroColors.muted,
                    ),
                  ),
                ),
                for (final p in widget.state.recentPlaces)
                  _tile(p, recent: true),
              ],
              for (final p in _results) _tile(p),
              if (_searched && _results.isEmpty && !_searching)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Text(
                    'Tidak ketemu. Coba tulis nama kota atau daerah lain.',
                    style: TextStyle(color: AiroColors.muted),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tile(Place p, {bool recent = false}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AiroColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          recent ? Icons.history_rounded : Icons.place_outlined,
          color: AiroColors.primaryDark,
        ),
      ),
      title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: p.subtitle.isEmpty ? null : Text(p.subtitle),
      onTap: () => _pick(p),
    );
  }
}

/// Membuka pemilih lokasi sebagai lembar bawah.
Future<void> showLocationPicker(BuildContext context, AppState state) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AiroColors.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      final media = MediaQuery.of(ctx);
      return Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: SizedBox(
          height: media.size.height * 0.82,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih lokasi',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: LocationPicker(
                    state: state,
                    onDone: () => Navigator.of(ctx).pop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Layar sambutan saat lokasi belum dipilih.
class LocationOnboarding extends StatelessWidget {
  final AppState state;
  const LocationOnboarding({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            children: [
              const _OnboardingHeader(),
              const SizedBox(height: 16),
              Expanded(
                child: LocationPicker(state: state, onDone: () {}),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        AroMascot(mood: AroMood.happy, size: 120),
        SizedBox(height: 8),
        Text(
          'Halo, aku Aro!',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
        SizedBox(height: 4),
        Text(
          'Aku bantu cek udara di sekitarmu. Kamu lagi di mana?',
          textAlign: TextAlign.center,
          style: TextStyle(color: AiroColors.muted, height: 1.3),
        ),
      ],
    );
  }
}
