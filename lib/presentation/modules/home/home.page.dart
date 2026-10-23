import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:mi_transfermovil/core/helpers/custom_log_print.dart';
import 'package:mi_transfermovil/core/helpers/custom_snackbar.dart';
import 'package:mi_transfermovil/core/helpers/dialog_manager.dart';
import 'package:mi_transfermovil/core/helpers/ussd_code_builder.dart';
import 'package:mi_transfermovil/domain/enums/bank_agency.enum.dart';
import 'package:mi_transfermovil/domain/enums/currency.enum.dart';
import 'package:mi_transfermovil/presentation/modules/home/providers/home.provider.riverpod.dart';
import 'package:mi_transfermovil/presentation/providers/conectivity_status/connectivity_status_provider.riverpod.dart';
import 'package:mi_transfermovil/presentation/providers/socketio/socketio_provider.dart';
import 'package:mi_transfermovil/presentation/widgets/buttons/custom_filled_button.dart';
import 'package:mi_transfermovil/presentation/widgets/buttons/custom_outlined_button.dart';
import 'package:mi_transfermovil/presentation/widgets/forms_widget/custom_dropdown_button.dart';
import 'package:mi_transfermovil/presentation/widgets/shared/custom_appbar.dart';
import 'package:mi_transfermovil/presentation/widgets/shared/theme_change.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedBank = ref.watch(selectedBankProvider);
    final selectedCurrency = ref.watch(selectedCurrencyProvider);

    return Column(
      children: [
        //* keep alive providers
        Consumer(
          builder: (_, WidgetRef ref, _) {
            ref.watch(connectivityStatusProvider);
            ref.watch(socketioProvider);
            ref.watch(homeProvider);
            return SizedBox.shrink();
          },
        ),
        Expanded(
          child: Scaffold(
            appBar: CustomAppbar(
              context,
              title: 'Transfermóvil',
              actions: [ThemeChangeWidget()],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      spacing: 8,
                      children: <Widget>[
                        SizedBox(height: 8),
                        //* Banco (§2: IDs 01–05, 08)
                        CustomDropdownButton<BankAgencyEnum>(
                          items: BankAgencyEnum.values,
                          value: selectedBank,
                          hint: 'Selecciona un banco',
                          itemBuilder: (bank) =>
                              Text('${bank.name} (${bank.abbreviation})'),
                          onChanged: (bank) =>
                              ref.read(selectedBankProvider.notifier).state =
                                  bank,
                        ),
                        CustomFilledButton(
                          label: 'Autenticarme',
                          icon: Icons.lock_outline,
                          onPressed: () => _authenticate(context, ref),
                        ),
                        //* Moneda (§5.2: sub-opción 1/2)
                        CustomDropdownButton<CurrencyEnum>(
                          items: CurrencyEnum.values,
                          value: selectedCurrency,
                          hint: 'Selecciona la moneda',
                          itemBuilder: (currency) =>
                              Text('${currency.name} (${currency.symbol})'),
                          onChanged: (currency) =>
                              ref
                                      .read(selectedCurrencyProvider.notifier)
                                      .state =
                                  currency,
                        ),
                        CustomOutlinedButton(
                          label: 'Consultar saldo',
                          icon: Icons.account_balance_wallet_outlined,
                          onPressed: () => _checkBalance(context, ref),
                        ),
                        SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  //* Login §5.1: TR 40 → *444*40*{banco}*{pin}*1260416#
  //* Llamada directa: el sistema telefónico muestra su diálogo USSD ("code running")
  //* con el spinner y el resultado — no hay respuesta para capturar en Dart.
  Future<void> _authenticate(BuildContext context, WidgetRef ref) async {
    final bank = ref.read(selectedBankProvider);
    if (bank == null) {
      CustomSnackbar.showCustom(context, text: 'Selecciona un banco primero');
      return;
    }

    await DialogManager.showConfirmWithTextDialog(
      context,
      title: 'Autenticarse',
      message: 'Banco: ${bank.name}',
      textFieldLabel: 'PIN',
      textFieldHint: 'Clave de 4 dígitos',
      keyboardType: TextInputType.number,
      onConfirm: (pin) async {
        if (!RegExp(r'^\d{4}$').hasMatch(pin)) {
          return 'El PIN debe tener 4 dígitos';
        }
        final code = UssdCodeBuilder.build(
          operationCode: '40',
          params: [bank.ussdCode, pin],
        );
        try {
          final res = await FlutterPhoneDirectCaller.callNumber(code);
          CustomPrint.call('Resultado: $res');
          if (res != true) return 'No se pudo marcar el código USSD';
          return null; //* cierra el diálogo, el sistema muestra el USSD
        } on PlatformException catch (e) {
          return e.message ?? 'Error al ejecutar el código (${e.code})';
        }
      },
    );
  }

  //* Consulta §5.2: TR 46 + moneda → *444*46*1# (sin versión)
  //* Llamada directa: el diálogo USSD del sistema muestra spinner y resultado.
  Future<void> _checkBalance(BuildContext context, WidgetRef ref) async {
    final currency = ref.read(selectedCurrencyProvider) ?? CurrencyEnum.cup;
    final code = UssdCodeBuilder.build(
      operationCode: '46*${currency.ussdCode}',
    );
    try {
      final ok = await FlutterPhoneDirectCaller.callNumber(code);
      if (ok != true && context.mounted) {
        CustomSnackbar.showCustom(context, text: 'No se pudo marcar el código');
      }
    } on PlatformException catch (e) {
      if (!context.mounted) return;
      CustomSnackbar.showCustom(context, text: e.message ?? 'Error (${e.code})');
    }
  }
}
