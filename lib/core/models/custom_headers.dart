// SPDX-License-Identifier: GPL-3.0-only

import 'dart:convert';

/// Cabeceras HTTP extra por conexión (p. ej. Cloudflare Access).
///
/// Los valores pueden ser secretos (CF-Access-Client-Secret): se guardan en el
/// Keystore a través de `SecureStorage`, nunca en `shared_preferences` ni en
/// logs/diagnósticos.
abstract final class CustomHeaders {
  /// Nombres del preset Cloudflare Zero Trust → Access → Service Auth.
  static const cloudflareClientId = 'CF-Access-Client-Id';
  static const cloudflareClientSecret = 'CF-Access-Client-Secret';

  /// Cabeceras que administra la app; aceptarlas del usuario rompería la
  /// petición o la auth. Hop-by-hop + credenciales propias.
  static const reservedNames = <String>{
    'host',
    'content-length',
    'cookie',
    'authorization',
    'connection',
    'keep-alive',
    'transfer-encoding',
    'upgrade',
    'te',
    'trailer',
    'proxy-authorization',
    'proxy-authenticate',
    'x-hermes-session-token',
  };

  /// RFC 7230 token: `!#$%&'*+-.^_`|~` + DIGIT / ALPHA.
  static final _namePattern = RegExp(r"^[!#$%&'*+\-.^_`|~0-9A-Za-z]+$");

  /// null = válido; si no, un código estable que la UI traduce.
  static String? validateName(String raw) {
    final name = raw.trim();
    if (name.isEmpty) return 'empty';
    if (!_namePattern.hasMatch(name)) return 'invalid';
    if (reservedNames.contains(name.toLowerCase())) return 'reserved';
    return null;
  }

  /// Preset Cloudflare Access: solo las cabeceras con valor no vacío.
  static Map<String, String> cloudflareAccess({
    required String clientId,
    required String clientSecret,
  }) => <String, String>{
    if (clientId.trim().isNotEmpty) cloudflareClientId: clientId.trim(),
    if (clientSecret.isNotEmpty) cloudflareClientSecret: clientSecret,
  };

  /// Normaliza una lista nombre/valor: recorta, descarta filas vacías y las
  /// que repiten (gana la última). Las inválidas se descartan.
  static Map<String, String> normalize(Map<String, String> raw) {
    final out = <String, String>{};
    for (final e in raw.entries) {
      final name = e.key.trim();
      if (validateName(name) != null) continue;
      out[name] = e.value.trim();
    }
    return out;
  }

  /// Sin las cabeceras reservadas por la app (defensa en profundidad al leer
  /// datos antiguos o corruptos del Keystore).
  static Map<String, String> sanitize(Map<String, String> raw) {
    final out = <String, String>{};
    for (final e in raw.entries) {
      if (reservedNames.contains(e.key.toLowerCase())) continue;
      if (!_namePattern.hasMatch(e.key)) continue;
      out[e.key] = e.value;
    }
    return out;
  }

  /// JSON almacenado en el Keystore → mapa saneado. Nunca lanza: un valor
  /// corrupto se trata como «sin cabeceras».
  static Map<String, String> decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      final headers = <String, String>{};
      decoded.forEach((k, v) {
        if (k is String && v is String) headers[k] = v;
      });
      return sanitize(headers);
    } on FormatException {
      return const {};
    }
  }
}
