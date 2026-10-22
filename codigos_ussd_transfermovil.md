# Códigos USSD de Transfermóvil — Análisis desde la APK descompilada

> **Fuente:** APK Transfermóvil (ETECSA) descompilada con jadx en `sources/` + `resources/`.
> **Objetivo:** contrastar y corregir el resumen obtenido por internet con lo que la app realmente marca por USSD.
> **Fecha del análisis:** octubre 2026.

---

## 1. La fórmula real (verificada en código)

El resumen de internet dice: `*444*TR*ID_BANCO*DATOS#`.
La APK construye la llamada así (flujos dinámicos):

```
tel:*{ACCESO}*{TR}*{PARAMS}*{VER}#
```

| Componente | Valor real | Origen en la APK |
|---|---|---|
| `ACCESO` | `444` por defecto | `R.string.codigoAcceso` = `444` (`resources/res/values/strings.xml:123`); guardado en BD `AppConfig.getCodigo()` y **puede actualizarse** desde servidor |
| `TR` | código de operación (2–3 dígitos) | argumento `codeService` de cada pantalla |
| `PARAMS` | **parámetros CODIFICADOS**, no texto en claro | `rDEl7rW1aN.code()` (ver §3) |
| `VER` | `1260416` por defecto | `R.string.version_transfermovil` (`strings.xml:1078`); guardado en `AppConfig.getNumber()` |
| cierre | `#` | `Uri.encode("#")` |

**Ejemplo real construido por la app:**

```
*444*45*<params codificados>*1260416#
```

### Excepciones (también presentes en la APK)

- **Códigos "a pelo" sin versión ni codificación** (diálogos con parámetro vacío):
  `*444*3#`, `*444*13#`, `*444*15#`, `*444*16#`, `*444*46#`, `*444*48#`, `*444*58#`,
  `*444*62#`, `*444*68*02#`, `*444*70#`, `*444*91#`, `*111#`, `*222#`,
  `*222*266#`, `*222*328#`, `*222*869#`, `*222*767#`, `*222*264#`, `*133#`, `*234*3#`
  (método `getAlertDialogBuilder()` con `codigoAccesoPlataforma` vacío → `cadena = "tel:" + codeToSend + "#"`,
  en `FBsQzP3Zfj.java` ~línea 1516).
- **Acceso `454`:** `actionCallUSSDBack454()` marca `*454*215*...#` (Votomóvil / canal de pago,
  `cdINOtQ3iN.java:419`).
- **Empaquetado multipaquete con `110`:** ver §4.

---

## 2. IDs de banco / agencia (verificados)

Fuente A — `resources/assets/agenciasBancarias.json` (menú de transferencias):

```json
{ "Code": "01", "Abreviatura": "BPA",    "Nombre": "Banco Popular de Ahorro" }
{ "Code": "02", "Abreviatura": "BANDEC", "Nombre": "Banco de Crédito y Comercio" }
{ "Code": "03", "Abreviatura": "BANMET", "Nombre": "Banco Metropolitano" }
```

Fuente B — mapeo enum → código en `Eqj43O0pUx.java:371-388` (switches idénticos en `L0JjVr9EwEF`, `TGMSi5UDp7`, etc.):

| Código | Agencia / entidad | Evidencia |
|---|---|---|
| `01` | **BPA** (Banco Popular de Ahorro) | enum `R1sDOSqZ2z.BPA` → `"01"` |
| `02` | **BANDEC** (Banco de Crédito y Comercio) | enum `R1sDOSqZ2z.BANDEC` → `"02"` |
| `03` | **BANMET** (Banco Metropolitano) | enum `R1sDOSqZ2z.Metropolitano` → `"03"` |
| `04` | **MiTransfer** | `H0oV6Ot0bS.java:173` `agencyCode = "04"` |
| `05` | **BFI** (Banco de Financiamiento Internacional) | `Eqj43O0pUx`: `BFI → "05"`; paquete `P2MO7cFkntPD` usa `"05"` |
| `08` | **Clásica Empresarial** (`CLASICAEMP`) | `Eqj43O0pUx`: `CLASICAEMP → "08"`; usado en transferencias con PIN (`l3GXbXAyUW`, `Z3kYdPwq6K2`) |

> **Corrección al resumen de internet:** no son solo 3 bancos. La app maneja además `04` (MiTransfer), `05` (BFI) y `08` (Clásica Empresarial). Enum completo de agencias: `General, Metropolitano, BPA, BANDEC, ETECSA, MiTransfer, BFI, CLASICA, CLASICAEMP, MIBOLETO`.

---

## 3. Los parámetros NO van en claro (corrección importante)

Todos los flujos dinámicos pasan `PARAMS` por `rDEl7rW1aN.code(cadena)` (`rDEl7rW1aN.java:817-916`) antes de marcar:

1. Divide los parámetros por `*`.
2. Carga una **tabla de sustitución** a partir de `crude_code` (cadena binaria en `rDEl7rW1aN.java:119`) + semilla `code_version = "372653282298718711"` (clase `AFm1GraXBXUkpF1hmOdV.YzK9tTZsYVnC5kFxSie`).
3. Genera una **semilla aleatoria 0–99** por operación.
4. Para cada parámetro: sustitución de pares de dígitos + **XOR numérico** contra un keystream derivado de la tabla (`ytpPfHi93O3gQEyZrT9r.u7e3g2r1vaMGiuBXZCf`).
5. Reensambla con prefijo de longitud:

```
{SEMILLA:2d}{LONG_PARAM:2d}{PARAM_CIFRADO}*{LONG_PARAM2:2d}{PARAM2_CIFRADO}*...
```

6. **Texto no numérico** (usuarios Nauta con letras, etc.): cada carácter se convierte a 2 dígitos con un diccionario (`kR22DOzTiB.getCodes` / `EKB7Plln4L`, p.ej. `ñ→03`, `#→08`, `I→55`) — el USSD debe ser puramente numérico.

**Consecuencia práctica:** las plantillas "a mano" tipo `*444*45*01*Cuenta*Monto*PIN#` del resumen **no son lo que la app envía realmente**: la app marca un blob cifrado + versión final; el servidor de ETECSA decodifica. Códigos armados a mano solo aplican para las operaciones sin parámetros (§1).

(Existe además AES — `encryption()` con clave `cv` en `rDEl7rW1aN.java:66` — pero se usa para QR/backups, no para el USSD.)

---

## 4. Formato multipaquete (no aparece en el resumen de internet)

Cuando los parámetros son largos, la app activa "USSD parcial" (`AppConfig.isActivarussdparcial()`):
`pAzq93vIl3.principalEnviarUSSD(context, "110", codeOper, agency, maxParams, secuencia, ...)`.

Cada paquete (`encpackageUSSDByLimitChar`, `pAzq93vIl3.java:329-416`):

```
*{ACCESO}*110*{NN}{MM}*{SEQ}*{OPER}*{AGENCIA}*{params...}*{VER}#
```

| Campo | Significado |
|---|---|
| `NN` | posición del paquete (`01`, `02`, …) |
| `MM` | total de paquetes (`01`, `02`, …) |
| `SEQ` | id de secuencia = `mmss` (minutos+segundos) generado por envío |
| `OPER` | código de operación real (45, 46, 55, 62, …) |
| `AGENCIA` | ID de banco de §2 (`01`–`05`, `08`) |

Envío en cadena vía `TelephonyManager.sendUssdRequest()` (Android ≥ 26, clase `MX9gh9mLxd`) o vía **servicio de accesibilidad** (`H5bNyNZfB5K`/`WV9lIl58Oa`) en versiones antiguas, esperando la respuesta de cada paquete antes del siguiente.

Ejemplos reales extraídos:
- `principalEnviarUSSD(ctx, "110", "55", "01", …)` → amortizar crédito BPA
- `principalEnviarUSSD(ctx, "110", "55", "02", …)` → amortizar crédito BANDEC
- `principalEnviarUSSD(ctx, "110", "62", "03", …)` → límites BANMET
- `principalEnviarUSSD(ctx, "110", "41", "01"…"05", …)` → pago electricidad por banco
- `principalEnviarUSSD(ctx, "110", "220", "08", …)` → transferencia Clásica Empresarial

---

## 5. Catálogo de códigos de servicio (TR)

Leyenda: **OK** = verificado con mensaje/función en la APK · **parc.** = literal presente, etiqueta no confirmada al 100%.

### 5.1 Sesión y autenticación

| TR | Operación | Parámetros | Estado |
|---|---|---|---|
| `40` | Autenticarse (login) | `{banco}*{clave4d}` — el banco se embebe en el parámetro y se guarda en `AppConfig.setCode_bank()` | OK (`*444*40*0X*Clave#`) |
| `16` | Cerrar sesión (variante) | — | OK (`*444*16#`) |
| `70` | Cerrar sesión / desconectar | — | OK (`*444*70#`) |
| `49` | Registrarse (primera vez) | tarjeta/número; también multipaquete con agencia `04`/`05` | OK ("Desea registrarse en el sistema") |
| `68*01` | Agregar/guardar registro | — | OK |
| `68*02` | Eliminar registro (baja) | — | OK (`*444*68*02#`) |
| `110` | Menú raíz / contenedor multipaquete | ver §4 | OK |

### 5.2 Consultas

| TR | Operación | Parámetros / notas | Estado |
|---|---|---|---|
| `3` | Consulta genérica | — | OK (`*444*3#`) |
| `13` | Consultar saldo/stock | — | OK (`*444*13#`) |
| `46` | Consultar saldo | sub-opción de moneda `1`/`2` (`showDialogTipoMOneda`) | OK (`*444*46#` o `*444*46*1#`) |
| `47` | Consultar deuda de servicio/factura | `{factura}` | OK ("Desea consultar la deuda del servicio") |
| `48` | Últimas operaciones | sub-opción moneda `1`/`2` | OK (`*444*48#`) |
| `58` | Importe de todas las cuentas | — | OK (`*444*58#`) |
| `62` | Límites de cuentas | sub-opción moneda `1`/`2` | OK (`*444*62#`) |
| `63` | Últimos pagos realizados | `{tipoServicio}[*{cuenta}]` | OK |
| `65` | Consulta giro postal pendiente | `{CI}` | OK |
| `73` | Localizar transferencias pendientes | — | OK |
| `85` | Tipo de cambio vigente | — | OK |
| `56` | Consulta ONAT (vector fiscal) | `{RC05}*{código barra}` | OK |
| `57` | ONAT anual | — | parc. (sin literal `57` en la APK; ver §6) |
| `72` | Consultar créditos/financiamientos | diálogo `showDialogConsultaCreditoBPA` (BPA) | OK |
| `98` | Consultar multa por ID | `{idMulta}` | OK |
| `102`/`103` | Consulta por CI / integrada (bolsa) | sub-opciones de menú | parc. |
| `111` | Saldo/stock (también "asociar cuenta" Clásica) | `*111#` | OK |

### 5.3 Transferencias

| TR | Operación | Parámetros reales en la APK | Estado |
|---|---|---|---|
| `45` | Transferencia de efectivo | variante BFI: `{cuenta}*{monto}*{moneda}*{destinatario}` · variante MiTransfer: `{agencia}*{clave}*{bancoDestino}*{cuentaDestino}*{importe}*{moneda}*{tel}*{enviarMiMovil}*{tipoBolsa}` | OK |
| `220` | Transferencia (variante Clásica/larga) | `{tipo}*{miCuenta}*{destino}*{monto}*…*{categoria}*{tipoBolsa}` | parc. |
| `234*1` | Transferencia a celular ETECSA | `{movil}*{clave}*{monto}` | OK |
| `234*2` | Cambiar clave de transferencia a celular | `{clave nueva}*{repetida}` | OK |
| `234*3` | "Adelanta" (adelanto de saldo) | — | OK |
| `55` | **Amortizar crédito** (pagar cuotas) | `{cuenta}*{meses}` — lo usan BPA, BANDEC y BFI | OK |
| `64` | Enviar giro postal | `{ciOrigen}*{ciDestino}*{monto}*{moneda}*{idTipoGiro}*{destinatario}` | OK |
| `7` | Pagar cuota de organización por CI | `{banco}*{CI}` | parc. |
| `121` | Consultar pagos de sindicato por CI | `{banco}*{CI}` | parc. |
| `122` | Cuota de sindicato por nº de meses | `{meses}` | parc. |

### 5.4 Servicios públicos, impuestos y multas

| TR | Operación | Parámetros | Estado |
|---|---|---|---|
| `41` | Pago de electricidad | `{cuenta}*0*{moneda}`; multipaquete `110/41/01-05` | OK |
| `42` | Pago de teléfono ETECSA | `{cuenta}*{monto}*{moneda}` | OK |
| `43` | Pago de impuestos / sello (ONAT) | `{entidad}…` | OK |
| `44` | Pago de multas | `{nroMulta}*{monto}…` | OK |
| `51` | Pago de agua | `{cuenta}*0*{moneda}` | OK |
| `67` | Pago de gas | `{cuenta}*0*{moneda}` | OK |
| `96` | Pagar multa por ID | `{idMulta}*{importe}*{moneda}` | OK |
| `97` | Pagar multa de tránsito por ID | `{idMulta}` | OK |

### 5.5 Recargas y telecomunicaciones

| TR | Operación | Parámetros | Estado |
|---|---|---|---|
| `54` | Recarga de saldo móvil CUP | `{movil}*{monto}*{monedaTarjeta}*{cuentaOrigen}` | OK |
| `88` | Recarga móvil en MLC (flag `loadMLC`) | igual que `54` | OK |
| `59` | Recarga Nauta (bono) | `{ticket}*{usuario}*{tipoCuenta}*{destino}` | OK |
| `91` | Recarga Nauta con clave de bono | — | OK (`*444*91#`) |
| `84` | Recarga/cuota Nauta Hogar | `{usuario}*{tipoCuenta}*…` | OK |
| `86` | Pago de deuda Nauta Hogar | `{usuario}*…` | OK |
| `77` | Recarga de tarjeta propia | `{serie}*{importe}*{moneda}` | OK |
| `93` | Recarga Joven Club | `{usuario}*{CI}*{importe}` | OK |
| `15` | Últimas recargas | — | OK (`*444*15#`) |

### 5.6 Configuración de cuenta y tarjetas

| TR | Operación | Notas | Estado |
|---|---|---|---|
| `53` | Actualizar cuenta/registro | — | OK ("Desea actualizar su cuenta") |
| `60` | Asociar/actualizar cuenta | mensaje en APK: "Desea actualizar su cuenta" | OK (semántica ambigua vs internet) |
| `61` | Cambio de límites temporales | `{atm}*{pos}*{total}` | OK |
| `69` | Cambio de PIN / clave | `{clave}` | OK |
| `74` | Reimpresión de tarjeta | sub-opción `1`/`2` | OK |
| `75` | Cambio de PIN de multibanca | — | OK |
| `76` | Apertura cuenta USD con respaldo MLC | — | OK |
| `79` | Generar código PIN digital | — | OK |
| `82` | Cerrar plazo fijo | — | parc. |
| `83` | Recuperar PIN tarjeta magnética | — | parc. |
| `87` | Cambiar cuenta CUC → CUP | — | parc. |

### 5.7 MiBoleto / boletos / agentes

| TR | Operación | Estado |
|---|---|---|
| `102`–`108` | Consultas/operaciones de boletos (agencia `04`/`05`) | parc. |
| `112` | Últimos boletos MiBoleto | parc. |
| `113` | Últimas operaciones del boleto | parc. |
| `114`/`115` | Estado del boleto / actualizar clave | parc. |
| `116` | Habilitar versión Agente / MiBoleto | parc. |
| `117` | Consulta oferta MiBoleto / factura por teléfono | parc. |
| `118` | Comprar oferta MiBoleto | parc. |
| `119` | Validar boleto (desde QR) | parc. |
| `123` | Activación de vendedor MiBoleto | parc. |
| `215` | Canal de pago Votomóvil (acceso **`454`**) | parc. |

### 5.8 Códigos con otros accesos (ETECSA / planes)

| Código completo | Operación |
|---|---|
| `*111#` / `*222#` | Consultar saldo/stock |
| `*133#` | Gesplanes |
| `*222*266#` | Bono |
| `*222*328#` | Plan de datos |
| `*222*869#` | Plan de voz |
| `*222*767#` | Plan de SMS |
| `*222*264#` | Plan amigos |
| `*234*3#` | Adelanta (adelanto) |

### 5.9 Códigos presentes con función aún sin etiquetar

`8, 9, 10, 11, 11*2/4/6, 12, 14, 17, 18, 19, 20, 21, 22, 23, 24–45 (variantes), 52 (facturas contratadas, 4 sub-operaciones), 66, 71, 78, 80, 81, 89, 94, 95, 99, 104–108, 110 (sellos CI), 120, 234 (sin sub-código)`.

Todos aparecen como argumento `codeService` en llamadas `actionCallUSSD*` de la APK.

---

## 6. Revisión punto por punto del resumen de internet

| Afirmación del resumen | Veredicto en la APK |
|---|---|
| `*444*TR*ID_BANCO*DATOS#` | **A medias.** La app agrega `*{VER}` final (`1260416`) y **codifica** DATOS (§3). Sin `*{VER}` solo los códigos "a pelo" de §1. |
| `444` es el código de acceso | Correcto (`codigoAcceso`), pero además existen acceso `454` (cód. 215) y accesos directos `111`/`222`/`133`/`234`. |
| IDs: 01 BPA / 02 BANDEC / 03 Metropolitano | Correcto y verificado; **faltan** 04 MiTransfer, 05 BFI, 08 Clásica Empresarial. |
| `46` = consultar saldo | Correcto; a menudo lleva sub-opción de moneda (`*444*46*1#`). |
| `45` = transferir | Correcto; los parámetros varían por banco (§5.3) y van cifrados. |
| `40` = autenticarse | Correcto: `*444*40*0X*Clave#` (banco dentro del parámetro). |
| `70` = cerrar sesión | Correcto; también existe `16`. |
| `49*0X*número_tarjeta` = registro | Correcto en intención; la app puede usar el flujo multipaquete `110/49/agencia`. |
| `68*02` = eliminar registro | Correcto; además `68*01` = agregar registro. |
| Crédito: `55` (BANDEC) / `72` (BPA) | **Parcial.** `72` = **consultar** créditos (diálogo BPA). `55` = **amortizar** crédito (la usan BPA, BANDEC y BFI; no es consulta). |
| `57` ONAT anual | **No verificado** — no aparece el literal `57` en esta versión de la APK (sí `56`). |
| `54*0X*Número*Monto` = recarga | A medias: parámetros reales `{movil}*{monto}*{monedaTarjeta}*{cuentaOrigen}` — sin `0X` inicial en el flujo simple. |
| `41*0X*ID_Padrón` = electricidad | A medias: parámetros reales `{cuenta}*0*{moneda}`; el banco (`01`–`05`) viaja como campo `AGENCIA` en el flujo multipaquete `110/41/..`. |
| `62` límites, `58` todas las cuentas, `48` últimas operaciones, `63` últimos pagos, `65` giro postal, `73` localizar, `85` tipo cambio | Todos **correctos** (verificados con sus diálogos). |
| `47` consultar servicio, `44` multas, `43` ONAT, `42` ETECSA, `51` agua, `67` gas, `64` giro | Todos **correctos**. |
| `59`/`84`/`86`/`77`/`93` (Nauta, tarjeta propia, Joven Club) | **Correctos**. |
| `60` asociar / `53` actualizar / `69` PIN / `61` límites / `76` MLC / `74` reimprimir / `79` PIN digital | **Correctos** (nota: en la APK `60` muestra el mensaje "Desea actualizar su cuenta"). |
| Formato multipaquete `110` | **No aparece** en el resumen — existe realmente (§4). |
| Codificación de parámetros | **No aparece** en el resumen — existe realmente (§3). |

---

## 7. Archivos clave de la APK

| Archivo | Rol |
|---|---|
| `sources/cu/etecsa/cubacel/tr/tm/l08fNVC4KOKK/FBsQzP3Zfj.java` | Constructor central USSD: `actionCallUSSDBack*`, diálogos hardcodeados `*444*..`, `getAlertDialogBuilder`, `actionCallUSSDBack454` |
| `sources/cu/etecsa/cubacel/tr/tm/l08fNVC4KOKK/rDEl7rW1aN.java` | `code()` (codificación de parámetros), `actionCallUSSDCodeAccess`, cifrado AES/QR |
| `sources/AFm1GraXBXUkpF1hmOdV/` | Algoritmo de codificación (`YzK9tTZsYVnC5kFxSie`, `ytpPfHi93O3gQEyZrT9r`, `hKRRh7lnIpNaVleqsuo`) |
| `sources/cu/etecsa/cubacel/tr/tm/l08fNVC4KOKK/FY4jCHXwyiP/ZJaneAnYYBm/pAzq93vIl3.java` | `principalEnviarUSSD` + empaquetado multipaquete `110` |
| `sources/cu/etecsa/cubacel/tr/tm/l08fNVC4KOKK/FY4jCHXwyiP/.../MX9gh9mLxd.java` | Envío USSD vía `TelephonyManager.sendUssdRequest` |
| `sources/cu/etecsa/cubacel/tr/tm/l08fNVC4KOKK/piM0KeORWQz/R1sDOSqZ2z.java` | Enum de agencias (bancos) |
| `resources/assets/agenciasBancarias.json` | IDs 01/02/03 de los 3 bancos |
| `resources/res/values/strings.xml` | `codigoAcceso`=444, `version_transfermovil`=1260416 |
| `sources/cu/etecsa/cubacel/tr/tm/B0jOLrWx09th/sJ0peDJzVjo/` y `p1CEgMEeWUbD/` | Pantallas (fragments) que invocan cada código |

---

## 8. Sesión "autenticada" (badge del drawer): duración y mecanismo

**Duración: 1 hora exacta, hardcoded, puramente cliente.** La app no consulta al servidor si la sesión sigue viva.

### 8.1 Flujo

1. **Al confirmar el diálogo de login** (`actionCallUSSDBack(banco, …)` en `FBsQzP3Zfj.java:526-529`), *antes incluso de marcar el USSD*, se persiste en la base local (SQLite/Room, tabla `AppConfig`):
   - `code_bank` = `"01"`..`"05"` (banco autenticado)
   - `fechaHoraAuthBank` = `new Date()` (instante del clic en "Confirmar")
2. **Validación** — `validateAuthBank()` (`FBsQzP3Zfj.java:625-636`):

```java
calendar.setTime(appConfig.getFechaHoraAuthBank());
calendar.add(10, 1);   // 10 = Calendar.HOUR → +1 hora
return calendar.after(ahora) ? code_bank : "-1";
```

3. **Badge** — `menuControlBanks(Menu)` (`FBsQzP3Zfj.java:674-733`): si `validateAuthBank()` devuelve el código del banco, se le añade al título del ítem del drawer el texto `" actual "` con fondo naranja `#ff9800` (es ese badge naranja). Si devuelve `"-1"` → título limpio.

### 8.2 Por qué sobrevive al cerrar y reabrir la APK

El timestamp vive en la **base de datos persistente**, no en memoria. Al reabrir: `UpdateMenu()` (`IHVTCBmiLV.java:641`, `S9ycHcoxAzy.java:155,747`) → `menuControlBanks()` → relee la DB. Si <1h desde el login → sigue mostrando "actual". Pasada la hora → "-1" → título normal.

### 8.3 Detalles importantes

- **Arranca al pulsar "Confirmar", no al autenticarse de verdad**: el timestamp se graba antes de enviar el USSD `40`. Si el PIN es incorrecto, la app igualmente muestra "autenticado" 1 hora (solo el lado ETECSA decide si la sesión real existe).
- **"Cerrar sesión" lo borra ya**: `closeSessionBank()` (`FBsQzP3Zfj.java:782-790`) → `code_bank=""` → badge desaparece al instante. Se invoca desde los diálogos de cierre de sesión de cada banco (usos en `SqtuHONWS9`, `yDpeA65zCe`, `VYOSpQMJgQ`, `TJzyszIDKqc/R7PmVxXLJZC`, etc.).
- **1 hora fija** — no hay refresh por uso ni configuración.
- Los 5 fragments de login que usan la sobrecarga que sella el timestamp: BPA `lzGEfceoJu.java:47`, BANDEC `TGFziPh3KJ.java:47`, Metropolitano `PAZK2sdsJ5.java:51`, MiTransfer `R5fFZkKuVnr.java:50`, BFI `SvY0xjeNSz.java:51` (todos: `actionCallUSSDBack("0X", …, "40", clave, "Desea autenticarse en el sistema", …)`).
- La sesión real del banco (core USSD del lado ETECSA) es independiente; su timeout no es visible en la APK.
- Existe también una pantalla de "bloqueo" (`o263eoyep9cask.xml`: candado + "Debe estar autenticado para acceder a esta sección." + botón "Acceder") usada por fragmentos protegidos (`G4wGs16qPA.java`), separada del badge del drawer.

---

## 9. Checklist para reimplementar una APK (brechas y próximos pasos)

### 9.1 Ya se tiene (verificado en el código)

| Componente | Estado | Fuente |
|---|---|---|
| Catálogo de códigos TR + parámetros | ✅ | §5, §4 |
| Fórmula de composición + versión final | ✅ | §1 |
| Algoritmo de codificación completo (tabla + XOR + semilla) | ✅ código fuente | `rDEl7rW1aN.code()` (817-916), `Tz34gww2TFwrsuT8ukpL`, `YzK9tTZsYVnC5kFxSie`, `hKRRh7lnIpNaVleqsuo`, `ytpPfHi93O3gQEyZrT9r` |
| Constantes del cifrado | ✅ | `code_version="372653282298718711"`, `crude_code` (704 dígitos binarios, `rDEl7rW1aN.java:119`) |
| Diccionario texto→dígitos (nauta, nombres) | ✅ | `EKB7Plln4L` (mapa completo `ñ→03`…), `kR22DOzTiB.getCodes()` en `F0VSiFomrqH/` |
| Protocolo multipaquete `110` | ✅ | §4, `pAzq93vIl3.java:329-416` |
| Sesión "autenticada" 1h + badge | ✅ | §8 |
| Envío USSD (2 vías) | ✅ | `TelephonyManager.sendUssdRequest` API 26+ (`MX9gh9mLxd`); fallback **AccessibilityService** sobre `com.android.phone` con `canRetrieveWindowContent=true` (`accessibility_service_config.xml`) |
| Activación vía SMS (registro/activación de módulos) | ✅ | `g0xM9kQCsqu.parse_fill_sms_data()` (1625-1671): parsea SMS "Bienvenido al sistema TRANSFERMOVIL…", códigos de activación por módulo (agente/banco/bulevar/boleto) |
| Esquema de config local | ✅ | `AppConfig`: `codigo`(444), `number`(versión), `imei`, `phone`, `code_bank`, `fechaHoraAuthBank`, flags `activarussdparcial`, `activarmodulomiboleto`, `activarMejoraQR`, `comprapaquetes` |
| Permisos y SDK | ✅ | Manifest: `CALL_PHONE`, `SEND/RECEIVE_SMS`, `READ_SMS`, `CAMERA`, `READ_CONTACTS`, `INTERNET`… `minSdk=21`, `targetSdk=33` |
| Deep links | ✅ | `https://transfermovil.app/action?` (`UTk9UWZYxf.java:86` y variants) |

### 9.2 Falta / hay que hacer antes de codificar la APK

1. **Reimplementar `code()` y probarla** — es el bloque más crítico: sin generador de parámetros correcto ningún código TR funciona. Plan: portar a Python/Kotlin desde el Java ya extraído y validar contra capturas reales (ver punto 4).
2. **Mapear el parseo de RESPUESTAS USSD** — tenemos el envío; falta catalogar cómo la app interpreta cada respuesta (qué patrones busca en el texto devuelto para pintar saldos, errores, confirmaciones). El código de parseo está en los fragments (`getElement(patron, cadena)` en `g0xM9kQCsqu.java` y diálogos de `FBsQzP3Zfj`); requiere un recorrido pantalla por pantalla.
3. **Capturas reales end-to-end** — con un SIM cubano y logcat/`sendUssdRequest` interceptado (o teléfono root + `ussd.log`), grabar: código generado → respuesta del operador. Es la única forma de validar el algoritmo y el parseo. *Sin esto, cualquier reimplementación es a ciegas.*
4. **Decidir alcance del MVP** — la app original incluye módulos gigantes: Banca (bancos), MiBoleto (ofertas, QR, agente), Bulevar (ONAT, tránsito, sello), Nauta, giro postal, encuestas, promociones, actualizador propio (`UrwqJEz77K` descarga e instala APKs). Recomendado: empezar solo con **módulo Banca** (login 40, saldo 46/13, transferencia 45, recarga 54) que son los códigos más usados.
5. **Servidor / versionado** — la app descarga actualizaciones (URL de descarga no localizada en el descompilado; `UrwqJEz77K` recibe la URL como parámetro — buscar quién la pasa, probablemente desde un `strings.xml` o config remota). Para una APK propia: decidir canal de distribución (la AppGallery/otras stores cubanas vs APK directo).
6. **Limitaciones de Android moderno** — `sendUssdRequest` está deprecado/restringido desde API 30+; el fallback de accesibilidad exige al usuario activar el servicio manualmente (pantalla de ajustes). Cualquier APK nueva debe contemplar ambas vías como la original.
7. **Cuestiones legales/prácticas** — firmar con certificado propio (no replicar la firma ETECSA), package name distinto (ej. no usar `cu.etecsa.cubacel.tr.tm`), y probar que ETECSA no rechaza códigos por versión/IMEI (la app envía `imei` y `number` en registro — verificar si el core USSD valida versión `1260416` contra el servidor; si lo hace, una APK con otra versión podría ser rechazada — esto solo se sabrá con la prueba del punto 3).

### 9.3 Orden de trabajo sugerido

1. Portar `code()` a una función autocontenida (Kotlin o Python) + tests con ejemplos conocidos.
2. Capturar 2-3 diálogos USSD reales (login + saldo) para fijar el formato de respuesta.
3. Scaffold de APK Android nueva: drawer con 5 bancos, pantalla login, pantalla saldo, envío USSD por `sendUssdRequest` + accesibilidad, `AppConfig` minimal (prefs, no hace falta Room).
4. Añadir transferencia/recarga y parseo de respuestas incrementalmente, probando en dispositivo real con SIM.



