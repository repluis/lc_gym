/// Normaliza texto para búsquedas y para detectar duplicados:
/// minúsculas, sin tildes, sin espacios repetidos.
/// "  Extensión  de Cuádriceps " → "extension de cuadriceps"
abstract final class TextNormalizer {
  static const Map<String, String> _accents = {
    'á': 'a', 'à': 'a', 'ä': 'a', 'â': 'a',
    'é': 'e', 'è': 'e', 'ë': 'e', 'ê': 'e',
    'í': 'i', 'ì': 'i', 'ï': 'i', 'î': 'i',
    'ó': 'o', 'ò': 'o', 'ö': 'o', 'ô': 'o',
    'ú': 'u', 'ù': 'u', 'ü': 'u', 'û': 'u',
    'ñ': 'n',
  };

  static String normalize(String text) {
    final lower = text.toLowerCase().trim();
    final buffer = StringBuffer();
    for (final char in lower.split('')) {
      buffer.write(_accents[char] ?? char);
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// true si todas las palabras de [query] aparecen en [text].
  static bool matches(String text, String query) {
    final q = normalize(query);
    if (q.isEmpty) return true;
    final t = normalize(text);
    return q.split(' ').every(t.contains);
  }
}
