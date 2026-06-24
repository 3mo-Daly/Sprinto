import 'dart:async';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_state.dart';
part 'theme_cubit.freezed.dart';

/// Holds the user's [ThemeMode] and persists it.
///
/// The choice is non-sensitive, so it lives in [SharedPreferences] rather than
/// the keychain — there is no reason to pay the secure-storage tax for it.
/// Provided app-level and read by `MaterialApp.router`'s `themeMode`; the
/// Profile screen is the only UI that mutates it.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._prefs) : super(ThemeState(mode: _readMode(_prefs)));

  final SharedPreferences _prefs;

  static const String _storageKey = 'theme_mode';

  /// Switches the active theme mode and persists the choice.
  void setMode(ThemeMode mode) {
    if (mode == state.mode) return;
    emit(state.copyWith(mode: mode));
    // Persistence is fire-and-forget: the in-memory state is the source of
    // truth for this session, and a failed write only loses the preference.
    unawaited(_prefs.setString(_storageKey, mode.name));
  }

  static ThemeMode _readMode(SharedPreferences prefs) {
    final stored = prefs.getString(_storageKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == stored,
      orElse: () => ThemeMode.system,
    );
  }
}
