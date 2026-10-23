import 'package:mi_transfermovil/core/helpers/custom_log_print.dart';

/// Constructor general de códigos USSD.
///
/// Fórmula verificada en la APK (codigos_ussd_transfermovil.md §1):
///
/// ```
/// con parámetros:  *{ACCESO}*{TR}*{PARAMS}*{VER}#
/// sin parámetros:  *{ACCESO}*{TR}#
/// ```
///
/// - `ACCESO` = `444` por defecto (puede actualizarse desde servidor, §1)
/// - `VER` = `1260416` (solo se anexa cuando hay parámetros)
/// - Los parámetros van **en claro** hasta portar `code()` (§3, fase posterior);
///   para cifrarlos inyectar [encodeParams].
class UssdCodeBuilder {
  UssdCodeBuilder._();

  static const String defaultAccess = '444';
  static const String defaultVersion = '1260416';

  /// Construye el código USSD general.
  ///
  /// - [operationCode] es el TR (ej. `'40'`, `'46'`) y puede incluir
  ///   sub-opciones literales (ej. `'68*02'`, `'46*1'` → sin versión).
  /// - [params] parámetros dinámicos en orden; se unen con `*`.
  /// - [encodeParams] hook opcional de codificación (§3) — por defecto
  ///   los parámetros van en claro.
  static String build({
    required String operationCode,
    List<String> params = const [],
    String access = defaultAccess,
    String version = defaultVersion,
    String Function(List<String> params)? encodeParams,
  }) {
    final base = '*$access*$operationCode';
    if (params.isEmpty) {
      //* Sin parámetros no se anexa versión (§1: códigos "a pelo")
      return '$base#';
    }
    final encoded = encodeParams?.call(params) ?? params.join('*');
    CustomPrint.call('USSD code running: $base*$encoded*$version#');
    return '$base*$encoded*$version#';
  }

  /// Códigos directos sin fórmula (§1/§5.8):
  /// `buildDirect('111')` → `*111#` · `buildDirect('222*266')` → `*222*266#`
  static String buildDirect(String rawCode) => '*${rawCode.trim()}#';
}
