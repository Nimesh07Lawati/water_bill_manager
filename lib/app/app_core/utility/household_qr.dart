/// Single source of truth for the household QR payload.
///
/// The admin app encodes it ([encode]) when showing/sharing a household's
/// QR; the employee scanner decodes it ([tryDecode]). Both sides go through
/// this class so the format can never drift between them — the previous
/// inline parsing in the scanner is exactly how the case-sensitive
/// `HouseHoldId` key became an invisible trap.
///
/// Canonical format:
///
///     jkkp://household?id=<firestoreDocId>&v=1
///
/// Design notes, because printed stickers outlive the code that made them:
///
/// * The payload carries **only** the Firestore document id. Meter number
///   and consumer name are deliberately left out — denormalised data on a
///   physical sticker goes stale the moment someone edits the household,
///   and then the sticker and the database disagree with no way to tell
///   which is right. Firestore stays the single source of truth.
/// * The custom `jkkp://` scheme makes a household QR self-identifying, so
///   a foreign QR (a Wi-Fi code, a product barcode, a random URL) is
///   rejected instantly without a Firestore round trip.
/// * [version] is stamped into every code so that if the payload ever
///   changes, already-printed stickers can still be told apart from new
///   ones instead of being silently misread. You cannot recall 600
///   stickers glued to meters.
class HouseholdQr {
  const HouseholdQr._();

  /// Custom URI scheme identifying a Jalayan Kanya Khaneypani QR code.
  static const String scheme = 'jkkp';

  /// URI host identifying this payload as a household pointer.
  static const String host = 'household';

  /// Current payload version, stamped into every generated code.
  static const int version = 1;

  static const String _idKey = 'id';
  static const String _versionKey = 'v';

  /// Legacy key from the REST-backend era, when the QR encoded the full
  /// `KhaneyPaniHouseHolds/MeterReading?HouseHoldId=<uuid>` API URL.
  /// Still accepted by [tryDecode] so any sticker already in the field
  /// keeps working after the Firestore migration; never produced by
  /// [encode].
  static const String _legacyIdKey = 'HouseHoldId';

  /// Builds the QR payload for [householdId] (a Firestore document id).
  ///
  /// Throws [ArgumentError] on an empty id — an unscannable sticker is far
  /// worse than a loud failure at generation time, since the mistake is
  /// only discovered once it is printed and in the field.
  static String encode(String householdId) {
    final id = householdId.trim();
    if (id.isEmpty) {
      throw ArgumentError.value(
        householdId,
        'householdId',
        'Cannot build a household QR code for an empty id',
      );
    }

    return Uri(
      scheme: scheme,
      host: host,
      queryParameters: <String, String>{
        _idKey: id,
        _versionKey: '$version',
      },
    ).toString();
  }

  /// Extracts the household id from a scanned [rawValue], or returns null
  /// if it is not a household QR code.
  ///
  /// Accepts the canonical `jkkp://household?id=…` form and the legacy
  /// `…?HouseHoldId=…` API URL. Anything else — plain text, a foreign URL,
  /// an empty id — returns null so the caller can reject it before
  /// touching Firestore.
  static String? tryDecode(String rawValue) {
    final uri = Uri.tryParse(rawValue.trim());
    if (uri == null) return null;

    final Map<String, String> params;
    try {
      params = uri.queryParameters;
    } on FormatException {
      // Malformed percent-escapes in the query string.
      return null;
    }

    final isCanonical =
        uri.scheme.toLowerCase() == scheme && uri.host.toLowerCase() == host;

    final id = isCanonical ? params[_idKey] : params[_legacyIdKey];
    if (id == null) return null;

    final trimmed = id.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
