import 'package:water_bill_manager/app/app_core/network/failure.dart'; // update path

/// Exposes the current Failure message for convenience in UI error states.
/// Single shared definition — do NOT redeclare this in individual provider
/// files, or importing two of them together causes an ambiguous extension
/// member error on `.displayMessage`.
extension FailureMessage on Failure {
  String get displayMessage => message;
}
