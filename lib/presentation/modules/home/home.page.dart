import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:go_router/go_router.dart';
import 'package:mi_transfermovil/core/constants/iconly/iconly_bold.dart';
import 'package:mi_transfermovil/core/extensions/color_extension.dart';
import 'package:mi_transfermovil/core/extensions/custom_context.dart';
import 'package:mi_transfermovil/core/helpers/custom_log_print.dart';
import 'package:mi_transfermovil/core/helpers/custom_snackbar.dart';
import 'package:mi_transfermovil/core/helpers/dialog_manager.dart';
import 'package:mi_transfermovil/core/helpers/ussd_code_builder.dart';
import 'package:mi_transfermovil/core/theme/banking_colors.dart';
import 'package:mi_transfermovil/domain/enums/bank_agency.enum.dart';
import 'package:mi_transfermovil/domain/enums/currency.enum.dart';
import 'package:mi_transfermovil/presentation/modules/home/providers/home.provider.riverpod.dart';
import 'package:mi_transfermovil/presentation/providers/conectivity_status/connectivity_status_provider.riverpod.dart';
import 'package:mi_transfermovil/presentation/providers/socketio/socketio_provider.dart';
import 'package:mi_transfermovil/presentation/widgets/buttons/custom_filled_button.dart';
import 'package:mi_transfermovil/presentation/widgets/buttons/custom_outlined_button.dart';
import 'package:mi_transfermovil/presentation/widgets/forms_widget/custom_dropdown_button.dart';
import 'package:mi_transfermovil/presentation/widgets/shared/custom_appbar.dart';
import 'package:mi_transfermovil/presentation/widgets/shared/glass_morphism_widget.dart';
import 'package:mi_transfermovil/presentation/widgets/shared/theme_change.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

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
            backgroundColor: BankingColors.bgColor(context),
            body: SafeArea(
              child: Stack(
                children: [
                  Positioned.fill(child: navigationShell),
                  Positioned(
                    bottom: 24,
                    left: 8,
                    right: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: context.surface.withOpacity2(0.8),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      clipBehavior: Clip.hardEdge,
                      child: ClipRect(
                        child: GlassMorphismWidget(
                          blur: 2,
                          child: Row(
                            children: [
                              CustomBottomNavigationBarItem(
                                icon: IconlyBold.Home,
                                label: 'Inicio',
                                isCurrent: navigationShell.currentIndex == 0,
                                isExpanded: true,
                                onTap: () => goToIndex(0),
                              ),
                              CustomBottomNavigationBarItem(
                                icon: IconlyBold.Wallet,
                                label: 'Cartera',
                                isCurrent: navigationShell.currentIndex == 1,
                                isExpanded: true,
                                onTap: () => goToIndex(1),
                              ),
                              CustomBottomNavigationBarItem(
                                icon: IconlyBold.Chart,
                                label: 'Stats',
                                isCurrent: navigationShell.currentIndex == 2,
                                isExpanded: true,
                                onTap: () => goToIndex(2),
                              ),
                              CustomBottomNavigationBarItem(
                                icon: IconlyBold.Profile,
                                label: 'Perfil',
                                isCurrent: navigationShell.currentIndex == 3,
                                isExpanded: true,
                                onTap: () => goToIndex(3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void goToIndex(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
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
      CustomSnackbar.showCustom(
        context,
        text: e.message ?? 'Error (${e.code})',
      );
    }
  }
}

class CustomBottomNavigationBarItem extends StatelessWidget {
  const CustomBottomNavigationBarItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isCurrent,
    required this.isExpanded,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isCurrent;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              spacing: 2,
              children: <Widget>[
                Icon(icon, color: isCurrent ? context.primary : null),
                Text(label),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
