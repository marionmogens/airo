import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/airo_theme.dart';
import '../widgets/aro_mascot.dart';
import '../widgets/location_picker.dart';
import 'home_tab.dart';
import 'journey_tab.dart';
import 'rooms_tab.dart';
import 'simulation_tab.dart';

class MainNavScreen extends StatefulWidget {
  final String userId;
  final String? email;
  final VoidCallback? onSignOut;
  final VoidCallback? onLogin;

  const MainNavScreen({
    super.key,
    required this.userId,
    this.email,
    this.onSignOut,
    this.onLogin,
  });

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  late final AppState _state;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _state = AppState(userId: widget.userId);
    _state.init();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        if (!_state.ready) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AroMascot(mood: AroMood.happy, size: 140),
                  SizedBox(height: 12),
                  Text(
                    'Menyiapkan udara segar...',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AiroColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (_state.place == null) {
          return LocationOnboarding(state: _state);
        }

        final eval = _state.evaluation;
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                AroMascot(
                  mood: moodForStatus(eval.status),
                  size: 40,
                  animate: false,
                ),
                const SizedBox(width: 8),
                const Text('Airo'),
              ],
            ),
          ),
          body: IndexedStack(
            index: _index,
            children: [
              HomeTab(state: _state),
              SimulationTab(state: _state),
              JourneyTab(state: _state),
              RoomsTab(
                state: _state,
                email: widget.email,
                onSignOut: widget.onSignOut,
                onLogin: widget.onLogin,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.air_outlined),
                selectedIcon: Icon(Icons.air),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(Icons.science_outlined),
                selectedIcon: Icon(Icons.science),
                label: 'Simulasi',
              ),
              NavigationDestination(
                icon: Icon(Icons.emoji_events_outlined),
                selectedIcon: Icon(Icons.emoji_events),
                label: 'Perjalanan',
              ),
              NavigationDestination(
                icon: Icon(Icons.meeting_room_outlined),
                selectedIcon: Icon(Icons.meeting_room),
                label: 'Ruangan',
              ),
            ],
          ),
        );
      },
    );
  }
}
