// lib/app/app_core/providers/locale_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';

final localeProvider = StateProvider((ref) => const Locale('en'));
