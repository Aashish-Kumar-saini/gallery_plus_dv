import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/analytics_service.dart';
import 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit({
    required this._preferences,
    required this._analytics,
  })  : super(const ThemeState());

  final SharedPreferences _preferences;
  final AnalyticsService _analytics;

  void loadPreferences() {
    final storedMode = _preferences.getString(AppConstants.prefThemeMode);
    final bgPath = _preferences.getString(AppConstants.prefAppBarBgPath);
    final opacity =
        _preferences.getDouble(AppConstants.prefAppBarOverlayOpacity) ?? 0.45;
    final appLock =
        _preferences.getBool(AppConstants.prefAppLockEnabled) ?? false;

    final themeMode = switch (storedMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    emit(
      ThemeState(
        themeMode: themeMode,
        appBarBackgroundPath: bgPath,
        appBarOverlayOpacity: opacity.clamp(0.0, 0.85),
        appLockEnabled: appLock,
      ),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _preferences.setString(AppConstants.prefThemeMode, mode.name);
    await _analytics.logThemeChanged(mode: mode.name);
  }

  Future<void> setAppBarBackground(String? path) async {
    if (path == null) {
      emit(state.copyWith(clearAppBarBackground: true));
      await _preferences.remove(AppConstants.prefAppBarBgPath);
    } else {
      emit(state.copyWith(appBarBackgroundPath: path));
      await _preferences.setString(AppConstants.prefAppBarBgPath, path);
    }
  }

  Future<void> setAppBarOverlayOpacity(double opacity) async {
    final clamped = opacity.clamp(0.0, 0.85);
    emit(state.copyWith(appBarOverlayOpacity: clamped));
    await _preferences.setDouble(
      AppConstants.prefAppBarOverlayOpacity,
      clamped,
    );
  }

  Future<void> setAppLockEnabled(bool enabled) async {
    emit(state.copyWith(appLockEnabled: enabled));
    await _preferences.setBool(AppConstants.prefAppLockEnabled, enabled);
  }
}
