import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';

class Themenotifier extends StateNotifier<ThemeMode> {
  Themenotifier() : super(ThemeMode.light);

  void toogleTheme() {
    if (state == ThemeMode.light) {
      state = ThemeMode.dark;
    } else {
      state = ThemeMode.light;
    }

    print('called');
  }
}

final themeprovider = StateNotifierProvider<Themenotifier, ThemeMode>((ref) {
  return Themenotifier();
});
