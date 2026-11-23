// lib/app/app_core/services/thermal_printer_service.dart

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

/// A paired Bluetooth receipt printer.
class ThermalPrinter {
  const ThermalPrinter({required this.name, required this.address});

  final String name;

  /// Bluetooth MAC address — the stable identity, since two printers of the
  /// same model advertise the same name.
  final String address;

  Map<String, dynamic> toJson() => {'name': name, 'address': address};

  factory ThermalPrinter.fromJson(Map<String, dynamic> json) => ThermalPrinter(
    name: json['name'] as String? ?? 'Printer',
    address: json['address'] as String? ?? '',
  );

  @override
  bool operator ==(Object other) =>
      other is ThermalPrinter && other.address == address;

  @override
  int get hashCode => address.hashCode;
}

/// Anything that stopped a receipt from reaching the paper. [message] is
/// written to be shown to the user as-is.
class ThermalPrinterException implements Exception {
  const ThermalPrinterException(this.message);
  final String message;

  @override
  String toString() => 'ThermalPrinterException: $message';
}

/// Talks to a 58 mm Bluetooth Classic (SPP) ESC/POS printer.
///
/// This is deliberately separate from the `printing` package used elsewhere in
/// the app. `Printing.layoutPdf` hands a PDF to the Android print framework,
/// which only reaches printers that ship an Android print service — Mopria,
/// IPP, or a vendor plugin. Receipt printers like the GOOJPRT PT-210 have
/// none of that; they are raw byte sinks over an SPP socket, so they never
/// appear in the system print dialog no matter what the PDF looks like.
///
/// Android only. The PT-210 speaks Bluetooth Classic, which iOS does not open
/// to apps outside the MFi programme, so [isSupported] is false there and the
/// UI offers the PDF path instead.
class ThermalPrinterService {
  ThermalPrinterService();

  /// Breathing room between commands, so the printer is never handed the next
  /// band before it has drained the last. One band is ~3 mm of paper, which at
  /// these print speeds is roughly 50 ms of work.
  static const Duration _unitGap = Duration(milliseconds: 50);

  /// The printer we believe the socket is currently attached to, so repeat
  /// prints skip the ~2 s connect handshake.
  String? _connectedAddress;

  static bool get isSupported => Platform.isAndroid;

  /// Paired devices, as Android's Bluetooth settings know them. There is no
  /// discovery step on purpose: pairing a thermal printer needs a PIN, which
  /// is the OS's job, not ours.
  Future<List<ThermalPrinter>> pairedPrinters() async {
    await _ensureReady();
    final devices = await PrintBluetoothThermal.pairedBluetooths;
    return devices
        .map((d) => ThermalPrinter(name: d.name, address: d.macAdress))
        .toList();
  }

  /// Connects if needed and writes [units] to [printer].
  ///
  /// Each unit is one complete ESC/POS command and goes out in a single write.
  /// That boundary is load-bearing, not tidiness: the receipt used to be sent
  /// as one flat byte list split every 512 bytes, which put pauses *inside* a
  /// 21 KB raster command. The printer treated the stall as a broken command,
  /// dropped the image, then obeyed the feed that followed — so the paper
  /// advanced and came out blank. See `buildEscPosReceipt`.
  Future<void> printReceipt(
    List<List<int>> units,
    ThermalPrinter printer,
  ) async {
    await _ensureReady();
    await _connect(printer);

    for (final unit in units) {
      final written = await PrintBluetoothThermal.writeBytes(unit);
      if (!written) {
        // A failed write means the socket is gone; forget it so the next
        // attempt reconnects instead of writing into a dead handle.
        _connectedAddress = null;
        throw const ThermalPrinterException(
          'Lost the connection to the printer while printing. '
          'Check that it is on and has paper, then try again.',
        );
      }
      await Future.delayed(_unitGap);
    }
  }

  /// Drops the socket. Worth calling when switching printers — the plugin
  /// holds a single connection, so a stale one blocks the new device.
  Future<void> disconnect() async {
    _connectedAddress = null;
    if (await PrintBluetoothThermal.connectionStatus) {
      await PrintBluetoothThermal.disconnect;
    }
  }

  Future<void> _connect(ThermalPrinter printer) async {
    final live = await PrintBluetoothThermal.connectionStatus;
    if (live && _connectedAddress == printer.address) return;

    // Connected to a *different* printer: the plugin keeps one socket, so the
    // old one has to go before the new connect will take.
    if (live) await PrintBluetoothThermal.disconnect;
    _connectedAddress = null;

    final connected = await PrintBluetoothThermal.connect(
      macPrinterAddress: printer.address,
    );
    if (!connected) {
      throw ThermalPrinterException(
        'Could not connect to ${printer.name}. Make sure it is switched on '
        'and in range.',
      );
    }
    _connectedAddress = printer.address;
  }

  /// Bluetooth permission + radio state, with messages the user can act on.
  Future<void> _ensureReady() async {
    if (!isSupported) {
      throw const ThermalPrinterException(
        'Bluetooth receipt printing is only available on Android.',
      );
    }

    // The plugin's own request is used rather than permission_handler: its
    // native side gates *every* method call on holding BLUETOOTH_CONNECT and
    // BLUETOOTH_SCAN together on Android 12+, and asking for a narrower set
    // here would leave each call failing with PERMISSION_DENIED. SCAN is not
    // something this feature uses — we read the paired list, never discover —
    // but the plugin insists on it, so it is part of the prompt. On Android 11
    // and below the call resolves true without showing anything.
    if (!await PrintBluetoothThermal.isPermissionBluetoothGranted) {
      throw const ThermalPrinterException(
        'Bluetooth permission is needed to reach the printer.',
      );
    }

    if (!await PrintBluetoothThermal.bluetoothEnabled) {
      throw const ThermalPrinterException(
        'Bluetooth is turned off. Switch it on and try again.',
      );
    }
  }
}

final thermalPrinterServiceProvider = Provider<ThermalPrinterService>(
  (ref) => ThermalPrinterService(),
);
