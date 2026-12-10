import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeState {
  final Color seedColor;
  final ThemeMode mode;

  const ThemeState({required this.seedColor, required this.mode});

  ThemeState copyWith({Color? seedColor, ThemeMode? mode}) => ThemeState(
        seedColor: seedColor ?? this.seedColor,
        mode: mode ?? this.mode,
      );
}

class ThemeNotifier extends Notifier<ThemeState> {
  static const _colorKey = 'seed_color';
  static const _modeKey = 'theme_mode';

  @override
  ThemeState build() {
    _load();
    return const ThemeState(seedColor: Colors.blue, mode: ThemeMode.system);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final color = prefs.getInt(_colorKey);
    final modeIndex = prefs.getInt(_modeKey);
    state = ThemeState(
      seedColor: color == null ? Colors.blue : Color(color),
      mode: modeIndex == null ? ThemeMode.system : ThemeMode.values[modeIndex],
    );
  }

  Future<void> setColor(Color color) async {
    state = state.copyWith(seedColor: color);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_colorKey, color.toARGB32());
  }

  Future<void> setMode(ThemeMode mode) async {
    state = state.copyWith(mode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_modeKey, mode.index);
  }
}

final themeProvider =
    NotifierProvider<ThemeNotifier, ThemeState>(ThemeNotifier.new);
