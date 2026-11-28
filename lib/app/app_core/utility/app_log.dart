import 'package:flutter/foundation.dart';

/// One console format for the whole app.
///
/// Every line is `time · tag · message`, with the tag padded so the messages
/// line up in a column no matter which subsystem wrote them:
///
/// ```
/// 11:03:21  NAV   → /login              from /splash
/// 11:03:24  HTTP  → POST  Authentication/login
/// 11:03:25  HTTP  ← 200   Authentication/login     812ms
/// 11:03:25  AUTH    signed in · role=khaneypaniadmin
/// ```
///
/// Replaces three different kinds of console noise that used to be mixed
/// together: GoRouter's `debugLogDiagnostics` (which redumped the whole
/// forty-route tree on every boot), Dio's `LogInterceptor` (one header per
/// line, no pairing between a request and its response), and bare
/// `debugPrint` calls with no shared shape.
///
/// Nothing here runs outside debug builds — every method returns early on
/// [kDebugMode], so release builds carry no logging cost. That guard is why
/// these are static calls rather than an injected logger: there is no
/// production behaviour to swap out.
class AppLog {
  AppLog._();

  /// Flip to `false` if your console prints the escape codes literally
  /// (`\x1B[36m`) instead of coloring the text. Terminals running
  /// `flutter run` and the VS Code debug console both handle them; some
  /// CI log viewers do not.
  static bool useColor = true;

  static const _reset = '\x1B[0m';
  static const _dim = '\x1B[2m';
  static const _red = '\x1B[31m';
  static const _green = '\x1B[32m';
  static const _yellow = '\x1B[33m';
  static const _blue = '\x1B[34m';
  static const _cyan = '\x1B[36m';

  /// Width of the tag column. Every tag below fits in five characters, which
  /// is what keeps the message column aligned.
  static const _tagWidth = 5;

  /// Where the arrow sits for NAV/HTTP lines. Tagless messages are indented
  /// by the same amount so they start in the same column.
  static const _arrowWidth = 2;

  static String _paint(String text, String color) =>
      useColor ? '$color$text$_reset' : text;

  static String get _stamp {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(now.hour)}:${two(now.minute)}:${two(now.second)}';
  }

  /// Pads first, then colors — the escape codes are invisible but still
  /// count as characters, so padding colored text throws the columns off.
  static void _emit(String tag, String tagColor, String body) {
    if (!kDebugMode) return;
    debugPrint(
      '${_paint(_stamp, _dim)}  '
      '${_paint(tag.padRight(_tagWidth), tagColor)}  '
      '$body',
    );
  }

  // ── Navigation ────────────────────────────────────────────────────────

  /// A completed navigation. [detail] carries the context that makes a jump
  /// explicable — the route departed from, or the redirect rule that fired.
  static void nav(String destination, {String? detail}) {
    _emit(
      'NAV',
      _cyan,
      '${_paint('→', _cyan)} ${destination.padRight(20)}'
          '${detail == null ? '' : _paint(detail, _dim)}',
    );
  }

  // ── Network ───────────────────────────────────────────────────────────

  static void request(String method, String path) {
    _emit('HTTP', _blue, '${_paint('→', _blue)} ${method.padRight(6)}$path');
  }

  /// [status] is null when the request never reached the server (timeout,
  /// no connectivity), which is why it is not an `int`.
  static void response(
    int? status,
    String path,
    Duration elapsed, {
    bool isError = false,
  }) {
    final ok = !isError && status != null && status >= 200 && status < 300;
    final color = ok ? _green : _red;
    _emit(
      'HTTP',
      _blue,
      '${_paint('←', color)} '
          '${_paint((status?.toString() ?? '---').padRight(6), color)}'
          '${path.padRight(44)}'
          '${_paint('${elapsed.inMilliseconds}ms', _dim)}',
    );
  }

  // ── General ───────────────────────────────────────────────────────────

  static void auth(String message) => _tagless('AUTH', _green, message);

  static void info(String message) => _tagless('INFO', _blue, message);

  static void warn(String message) => _tagless('WARN', _yellow, message);

  /// Stack traces print in full rather than truncated — a clipped trace is
  /// the one thing a log cannot reconstruct later — but dimmed and indented
  /// so they read as an attachment to the message rather than as more log.
  static void error(String message, [Object? error, StackTrace? stack]) {
    _tagless('ERROR', _red, error == null ? message : '$message: $error');

    if (!kDebugMode || stack == null) return;
    final indented = stack
        .toString()
        .trimRight()
        .split('\n')
        .map((line) => '    $line')
        .join('\n');
    debugPrint(_paint(indented, _dim));
  }

  static void _tagless(String tag, String color, String message) =>
      _emit(tag, color, '${' ' * _arrowWidth}$message');
}
