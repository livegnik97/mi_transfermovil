import 'dart:io';

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

/// Ejecuta códigos USSD (ej. `*444*3#`) en la plataforma nativa.
///
/// Métodos:
/// - [sendUssd]: ejecución directa.
///   * Android: en **silencio** (sin UI) vía `TelephonyManager.sendUssdRequest`
///     y devuelve la respuesta de la red.
///   * iOS: no existe API silenciosa; abre el Teléfono con el código
///     (iOS muestra su alerta de confirmación) y devuelve `null`.
/// - [dialUssd]: fallback con la UI del sistema telefónico visible
///   (Android `ACTION_CALL`; iOS igual que [sendUssd]).
///
/// Errores ([PlatformException.code]):
/// - `permission_denied` — falta el permiso CALL_PHONE (Android)
/// - `unsupported_api` — Android < 8.0 en [sendUssd]
/// - `ussd_not_allowed` — la app no puede enviar USSD (no es dialer);
///   usar entonces [dialUssd] como fallback
/// - `ussd_failure` / `ussd_service_unavail` — la red o el servicio falló
/// - `timeout` — sin respuesta en 45 s (Android)
/// - `invalid_code` / `open_failed` — código vacío o Teléfono no disponible
class UssdBridge {
  static const MethodChannel _channel =
      MethodChannel('com.npc.mi_transfermovil/ussd');

  /// Ejecuta el código USSD directamente. Ver clase para diferencias por plataforma.
  Future<String?> sendUssd(String code) => _invoke('sendUssd', code);

  /// Ejecuta el código USSD con UI visible (fallback). No devuelve respuesta.
  Future<void> dialUssd(String code) async {
    await _invoke<void>('dialUssd', code);
  }

  Future<T?> _invoke<T>(String method, String code) async {
    final clean = code.trim();
    if (clean.isEmpty) {
      throw PlatformException(code: 'invalid_code', message: 'USSD code is required');
    }
    if (Platform.isAndroid) {
      await _ensureCallPhonePermission();
    }
    return _channel.invokeMethod<T>(method, clean);
  }

  Future<void> _ensureCallPhonePermission() async {
    var status = await Permission.phone.status;
    if (status.isGranted) return;
    status = await Permission.phone.request();
    if (!status.isGranted) {
      throw PlatformException(
        code: 'permission_denied',
        message: 'The CALL_PHONE permission is required to run USSD codes',
      );
    }
  }
}
