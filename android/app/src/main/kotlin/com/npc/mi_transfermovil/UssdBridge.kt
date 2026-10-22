package com.npc.mi_transfermovil

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.telephony.TelephonyManager
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicBoolean

class UssdBridge(private val context: Context) {

    companion object {
        const val CHANNEL_NAME = "com.npc.mi_transfermovil/ussd"
        private const val TIMEOUT_MS = 45_000L
    }

    //* Ejecución directa en silencio (sin UI) vía sendUssdRequest (API 26+)
    fun sendUssd(code: String, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            result.error("unsupported_api", "sendUssdRequest requires Android 8.0 (API 26) or higher", null)
            return
        }
        if (!hasCallPhonePermission()) {
            result.error("permission_denied", "CALL_PHONE permission is required", null)
            return
        }

        val telephonyManager = context.getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager
        val handler = Handler(Looper.getMainLooper())
        val completed = AtomicBoolean(false)

        handler.postDelayed({
            if (completed.compareAndSet(false, true)) {
                result.error("timeout", "No USSD response after ${TIMEOUT_MS / 1000} seconds", null)
            }
        }, TIMEOUT_MS)

        try {
            telephonyManager.sendUssdRequest(
                code,
                object : TelephonyManager.UssdResponseCallback() {
                    override fun onReceiveUssdResponse(
                        telephonyManager: TelephonyManager?,
                        request: String?,
                        response: CharSequence?
                    ) {
                        if (completed.compareAndSet(false, true)) {
                            result.success(response?.toString() ?: "")
                        }
                    }

                    override fun onReceiveUssdResponseFailed(
                        telephonyManager: TelephonyManager?,
                        request: String?,
                        failureCode: Int
                    ) {
                        if (completed.compareAndSet(false, true)) {
                            //* Valores AOSP: -1 = fallo, -2 = servicio no disponible,
                            //* -3 = la app no puede enviar USSD (constante oculta en el SDK)
                            val errorCode = when (failureCode) {
                                -3 -> "ussd_not_allowed"
                                -2 -> "ussd_service_unavail"
                                else -> "ussd_failure"
                            }
                            result.error(errorCode, "USSD request failed (code $failureCode)", failureCode)
                        }
                    }
                },
                handler
            )
        } catch (e: SecurityException) {
            if (completed.compareAndSet(false, true)) {
                result.error("permission_denied", e.message, null)
            }
        } catch (e: Exception) {
            if (completed.compareAndSet(false, true)) {
                result.error("ussd_failure", e.message, null)
            }
        }
    }

    //* Fallback: marca directo (ACTION_CALL) mostrando la UI del sistema telefónico
    fun dialUssd(code: String, result: MethodChannel.Result) {
        if (!hasCallPhonePermission()) {
            result.error("permission_denied", "CALL_PHONE permission is required", null)
            return
        }
        try {
            val uri = Uri.fromParts("tel", code, null)
            context.startActivity(Intent(Intent.ACTION_CALL, uri))
            result.success(null)
        } catch (e: Exception) {
            result.error("open_failed", e.message, null)
        }
    }

    private fun hasCallPhonePermission(): Boolean =
        ContextCompat.checkSelfPermission(context, Manifest.permission.CALL_PHONE) ==
            PackageManager.PERMISSION_GRANTED
}
