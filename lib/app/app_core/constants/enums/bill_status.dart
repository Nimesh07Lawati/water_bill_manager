// lib/app/app_core/enums/bill_status.dart

import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_strings.dart';

/// Global lifecycle status for a water bill.
///
/// Values match the backend's `billStatus` int field exactly —
/// keep `value` in sync with the API if it ever changes.
enum BillStatus {
  draft(1),
  generated(2),
  partiallyPaid(3),
  paid(4),
  overdue(5),
  cancelled(6);

  const BillStatus(this.value);
  final int value;

  static BillStatus fromInt(int value) => BillStatus.values.firstWhere(
    (s) => s.value == value,
    orElse: () => BillStatus.draft,
  );

  String get label => switch (this) {
    BillStatus.draft => 'Draft',
    BillStatus.generated => 'Generated',
    BillStatus.partiallyPaid => 'Partially Paid',
    BillStatus.paid => 'Paid',
    BillStatus.overdue => 'Overdue',
    BillStatus.cancelled => 'Cancelled',
  };

  Color get color => switch (this) {
    BillStatus.draft => Colors.grey,
    BillStatus.generated => Colors.blue,
    BillStatus.partiallyPaid => Colors.amber,
    BillStatus.paid => Colors.green,
    BillStatus.overdue => Colors.red,
    BillStatus.cancelled => Colors.blueGrey,
  };

  IconData get icon => switch (this) {
    BillStatus.draft => Icons.edit_note_rounded,
    BillStatus.generated => Icons.description_outlined,
    BillStatus.partiallyPaid => Icons.incomplete_circle_rounded,
    BillStatus.paid => Icons.check_circle_rounded,
    BillStatus.overdue => Icons.error_rounded,
    BillStatus.cancelled => Icons.block_rounded,
  };
}

/// The status in the user's language.
///
/// [BillStatus.label] stays English on purpose: it is what the PDF and the
/// thermal receipt print, and those builders are plain functions with no
/// access to a provider. Anything on screen should use this instead.
extension BillStatusL10n on BillStatus {
  String localized(AppStrings s) => switch (this) {
    BillStatus.draft => s.statusDraft,
    BillStatus.generated => s.statusGenerated,
    BillStatus.partiallyPaid => s.statusPartiallyPaid,
    BillStatus.paid => s.statusPaid,
    BillStatus.overdue => s.statusOverdue,
    BillStatus.cancelled => s.statusCancelled,
  };
}
