// lib/app/app_core/utils/date_normalizer.dart

import 'package:nepali_utils/nepali_utils.dart'; // adjust import to your actual package

/// Normalizes date strings from the API — which have been observed
/// returning BOTH AD and BS dates interchangeably for the same field —
/// into a single canonical NepaliDateTime (BS).
///
/// Still a heuristic, not a certainty — the JSON carries no calendar
/// marker, so this infers intent from year magnitude. But it's grounded
/// in a real structural fact: BS runs ~56-57 years ahead of AD, so any
/// year past "today, AD" is almost certainly BS, not a legitimately
/// future-dated AD record. Self-adjusting — no hardcoded cutoff to
/// remember to bump every few years.
class DateNormalizer {
  DateNormalizer._();

  // Small buffer so genuinely near-future AD dates (e.g. a bill due
  // date a few months out) aren't misclassified as BS.
  static const int _futureAdBufferYears = 2;

  static final _dateStringPattern = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})');

  /// Returns a NepaliDateTime (BS) no matter which calendar [raw] was in,
  /// or null if [raw] can't be parsed as a date at all (e.g. literal
  /// placeholder text like "string" from bad seed data).
  static NepaliDateTime? normalizeToBs(String raw) {
    final match = _dateStringPattern.firstMatch(raw);
    if (match == null) return null;

    final year = int.tryParse(match.group(1)!);
    if (year == null) return null;

    final currentAdYear = DateTime.now().year;

    if (year <= currentAdYear + _futureAdBufferYears) {
      // Within plausible AD range (past, today, or near-future).
      final adDate = DateTime.tryParse(raw);
      if (adDate == null) return null;
      return adDate.toNepaliDateTime();
    }

    // Far enough past "today, AD" that it's almost certainly BS.
    try {
      return NepaliDateTime.parse(raw);
    } catch (_) {
      return null;
    }
  }

  /// [fallback] is what to show when [raw] cannot be read as a date at all.
  /// Callers that would rather echo the original value than claim the date is
  /// unknown can pass [raw] itself.
  static String normalizeToBsString(String raw, {String? fallback}) {
    final bs = normalizeToBs(raw);
    if (bs == null) return fallback ?? 'Unknown date';
    return '${bs.year}-${bs.month.toString().padLeft(2, '0')}-${bs.day.toString().padLeft(2, '0')}';
  }
}
