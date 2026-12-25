/// Converts ISO 3166-1 alpha-2 country codes (e.g. `DE`, `NL`, `TR`) to flag emojis.
String countryCodeToFlag(String code) {
  final upper = code.trim().toUpperCase();
  if (upper.length != 2) return '🌐';
  final first = upper.codeUnitAt(0);
  final second = upper.codeUnitAt(1);
  if (first < 65 || first > 90 || second < 65 || second > 90) return '🌐';
  return String.fromCharCodes(<int>[first + 127397, second + 127397]);
}
