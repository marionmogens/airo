import 'package:flutter/material.dart';

import '../data/content.dart';
import '../models/room_model.dart';
import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../theme/airo_theme.dart';
import '../widgets/airo_card.dart';
import '../widgets/location_picker.dart';

class RoomsTab extends StatelessWidget {
  final AppState state;
  final String? email;
  final VoidCallback? onSignOut;
  final VoidCallback? onLogin;

  const RoomsTab({
    super.key,
    required this.state,
    this.email,
    this.onSignOut,
    this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    final p = state.place;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        AiroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle('Lokasi udara luar'),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.place_rounded,
                    color: AiroColors.primaryDark,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p?.name ?? 'Belum dipilih',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        if (p != null && p.subtitle.isNotEmpty)
                          Text(
                            p.subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AiroColors.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => showLocationPicker(context, state),
                    child: const Text('Ganti'),
                  ),
                ],
              ),
              const Divider(height: 24),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Mode sensitif',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: const Text(
                  'Untuk penderita asma, anak kecil, atau lansia. Penilaian dan saran lebih ketat.',
                ),
                value: state.sensitive,
                activeColor: AiroColors.primary,
                onChanged: state.setSensitive,
              ),
            ],
          ),
        ),
        if (AuthService.enabled) ...[
          const SizedBox(height: 12),
          AiroCard(
            child: Row(
              children: [
                const Icon(
                  Icons.account_circle_outlined,
                  color: AiroColors.primaryDark,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        email != null ? 'Akun' : 'Mode tamu',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        email ?? 'Datamu hanya tersimpan di HP ini.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AiroColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (email != null && onSignOut != null)
                  OutlinedButton(
                    onPressed: onSignOut,
                    child: const Text('Keluar'),
                  )
                else if (onLogin != null)
                  FilledButton(
                    onPressed: onLogin,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    child: const Text('Masuk'),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        const SectionTitle('Ruanganku'),
        const SizedBox(height: 8),
        for (int i = 0; i < state.rooms.length; i++) _roomCard(context, i),
        const SizedBox(height: 4),
        FilledButton.icon(
          onPressed: () => showRoomEditor(context, state),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Tambah ruangan'),
        ),
        const SizedBox(height: 16),
        const AiroCard(
          child: Text(
            'Airo memberi estimasi berbasis model dan data prakiraan udara luar. Airo bukan alat ukur resmi dan bukan pengganti saran medis. '
            'Jika kamu punya sensor CO2, gunakan sebagai pembanding.',
            style: TextStyle(
              fontSize: 12,
              color: AiroColors.muted,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _roomCard(BuildContext context, int i) {
    final r = state.rooms[i];
    final active = i == state.activeRoomIndex;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AiroCard(
        borderColor: active ? AiroColors.primary : null,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AiroColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_iconFor(r.preset), color: AiroColors.primaryDark),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    '${r.areaM2.toStringAsFixed(0)} m² · maks ${r.maxCapacity} orang · ${r.ventilationType}${r.hasPurifier ? ' + purifier' : ''}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AiroColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Ubah',
              onPressed: () => showRoomEditor(context, state, room: r),
              icon: const Icon(Icons.edit_outlined),
            ),
            if (state.rooms.length > 1)
              IconButton(
                tooltip: 'Hapus',
                onPressed: () => _confirmDelete(context, i),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String preset) {
    switch (preset) {
      case 'kamar':
        return Icons.bed_outlined;
      case 'kelas':
        return Icons.school_outlined;
      case 'kantor':
        return Icons.business_center_outlined;
      case 'keluarga':
        return Icons.weekend_outlined;
      case 'dapur':
        return Icons.soup_kitchen_outlined;
      default:
        return Icons.meeting_room_outlined;
    }
  }

  Future<void> _confirmDelete(BuildContext context, int i) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus ruangan?'),
        content: Text('"${state.rooms[i].name}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) state.removeRoom(i);
  }
}

Future<void> showRoomEditor(
  BuildContext context,
  AppState state, {
  RoomModel? room,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => _RoomEditor(state: state, room: room),
  );
}

class _RoomEditor extends StatefulWidget {
  final AppState state;
  final RoomModel? room;
  const _RoomEditor({required this.state, this.room});

  @override
  State<_RoomEditor> createState() => _RoomEditorState();
}

class _RoomEditorState extends State<_RoomEditor> {
  late final TextEditingController _name;
  late final TextEditingController _area;
  late final TextEditingController _height;
  late final TextEditingController _cap;
  late String _preset;
  late String _vent;
  late bool _purifier;
  String? _error;

  @override
  void initState() {
    super.initState();
    final r = widget.room;
    _name = TextEditingController(text: r?.name ?? '');
    _area = TextEditingController(text: (r?.areaM2 ?? 12).toStringAsFixed(0));
    _height = TextEditingController(text: (r?.heightM ?? 3.0).toString());
    _cap = TextEditingController(text: (r?.maxCapacity ?? 3).toString());
    _preset = r?.preset ?? 'kamar';
    _vent = r?.ventilationType ?? 'Jendela';
    _purifier = r?.hasPurifier ?? false;
    if (r == null) _name.text = presetLabels['kamar']!;
  }

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _height.dispose();
    _cap.dispose();
    super.dispose();
  }

  void _applyPreset(String key) {
    setState(() {
      _preset = key;
      final p = roomPresets[key];
      if (p != null) {
        _area.text = p[0].toStringAsFixed(0);
        _height.text = p[1].toString();
        _cap.text = p[2].toString();
      }
      if (widget.room == null) _name.text = presetLabels[key] ?? '';
    });
  }

  void _save() {
    final name = _name.text.trim();
    final area = double.tryParse(_area.text.replaceAll(',', '.'));
    final height = double.tryParse(_height.text.replaceAll(',', '.'));
    final cap = int.tryParse(_cap.text);
    if (name.isEmpty) {
      setState(() => _error = 'Nama ruangan belum diisi.');
      return;
    }
    if (area == null || area < 2 || area > 500) {
      setState(() => _error = 'Luas harus antara 2 dan 500 m².');
      return;
    }
    if (height == null || height < 2 || height > 10) {
      setState(() => _error = 'Tinggi langit-langit harus antara 2 dan 10 m.');
      return;
    }
    if (cap == null || cap < 1 || cap > 500) {
      setState(() => _error = 'Kapasitas harus antara 1 dan 500 orang.');
      return;
    }

    final existing = widget.room;
    if (existing == null) {
      final p = roomPresets[_preset];
      final startPeople = p == null ? 2 : p[3].toInt();
      widget.state.addRoom(
        RoomModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          preset: _preset,
          areaM2: area,
          heightM: height,
          maxCapacity: cap,
          ventilationType: _vent,
          hasPurifier: _purifier,
          currentPeople: startPeople > cap ? cap : startPeople,
          durationMinutes: 30,
        ),
      );
    } else {
      existing.name = name;
      existing.preset = _preset;
      existing.areaM2 = area;
      existing.heightM = height;
      existing.maxCapacity = cap;
      existing.ventilationType = _vent;
      existing.hasPurifier = _purifier;
      if (!_purifier) existing.purifierOn = false;
      if (existing.currentPeople > cap) existing.currentPeople = cap;
      widget.state.touch();
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.room == null ? 'Tambah ruangan' : 'Ubah ruangan',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            const Text(
              'Jenis ruangan (mengisi ukuran otomatis)',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final e in presetLabels.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: _preset == e.key,
                    onSelected: (_) => _applyPreset(e.key),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nama ruangan',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _area,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Luas (m²)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _height,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Tinggi (m)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _cap,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Maks orang',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Sumber udara segar utama',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final v in const ['Jendela', 'Exhaust Fan', 'Pintu'])
                  ChoiceChip(
                    label: Text(v),
                    selected: _vent == v,
                    onSelected: (_) => setState(() => _vent = v),
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Punya air purifier',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              value: _purifier,
              activeColor: AiroColors.primary,
              onChanged: (v) => setState(() => _purifier = v),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: AiroColors.tidakSehat,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            FilledButton(onPressed: _save, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}
