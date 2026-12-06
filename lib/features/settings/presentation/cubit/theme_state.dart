import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class ThemeState extends Equatable {
  const ThemeState({
    this.themeMode = ThemeMode.system,
    this.appBarBackgroundPath,
    this.appBarOverlayOpacity = 0.45,
    this.appLockEnabled = false,
  });

  final ThemeMode themeMode;
  final String? appBarBackgroundPath;
  final double appBarOverlayOpacity;
  final bool appLockEnabled;

  ThemeState copyWith({
    ThemeMode? themeMode,
    String? appBarBackgroundPath,
    bool clearAppBarBackground = false,
    double? appBarOverlayOpacity,
    bool? appLockEnabled,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      appBarBackgroundPath: clearAppBarBackground
          ? null
          : (appBarBackgroundPath ?? this.appBarBackgroundPath),
      appBarOverlayOpacity: appBarOverlayOpacity ?? this.appBarOverlayOpacity,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
    );
  }

  @override
  List<Object?> get props => [
        themeMode,
        appBarBackgroundPath,
        appBarOverlayOpacity,
        appLockEnabled,
      ];
}
