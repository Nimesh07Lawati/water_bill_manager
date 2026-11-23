// lib/app/app_core/providers/thermal_printer_providers.dart

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:water_bill_manager/app/app_core/services/thermal_printer_service.dart';

const _savedPrinterKey = 'thermal_printer';

/// The printer the committee prints bills on, remembered across launches so
/// the picker is a one-time step rather than part of every print.
class SavedPrinterNotifier extends AsyncNotifier<ThermalPrinter?> {
  @override
  Future<ThermalPrinter?> build() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_savedPrinterKey);
    if (raw == null) return null;
    try {
      return ThermalPrinter.fromJson(
        json.decode(raw) as Map<String, dynamic>,
      );
    } on FormatException {
      // Written by an older build, or hand-edited. Treat as "none set".
      return null;
    }
  }

  Future<void> save(ThermalPrinter printer) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_savedPrinterKey, json.encode(printer.toJson()));
    state = AsyncData(printer);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_savedPrinterKey);
    state = const AsyncData(null);
  }
}

final savedPrinterProvider =
    AsyncNotifierProvider<SavedPrinterNotifier, ThermalPrinter?>(
      SavedPrinterNotifier.new,
    );

/// Devices paired in Android's Bluetooth settings.
///
/// autoDispose so the list is re-read each time the picker opens — the user
/// may well have stepped into system settings to pair the printer in between.
final pairedPrintersProvider = FutureProvider.autoDispose<List<ThermalPrinter>>(
  (ref) => ref.read(thermalPrinterServiceProvider).pairedPrinters(),
  // The failure here is almost always "Bluetooth is off" or a denied
  // permission; retrying behind the user's back just hides the message.
  retry: (retryCount, error) => null,
);
