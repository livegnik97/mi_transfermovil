import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:mi_transfermovil/core/constants/iconly/iconly_bold.dart';
import 'package:mi_transfermovil/core/constants/mock/shortcut_list_mock.dart';
import 'package:mi_transfermovil/core/constants/mock/transactions_mock.dart';
import 'package:mi_transfermovil/core/theme/banking_colors.dart';
import 'package:mi_transfermovil/core/theme/banking_styles.dart';
import 'package:mi_transfermovil/core/utils/size_config.dart';
import 'package:mi_transfermovil/generated/assets.dart';
import 'package:mi_transfermovil/presentation/modules/home/providers/home.provider.riverpod.dart';
import 'package:mi_transfermovil/presentation/providers/conectivity_status/connectivity_status_provider.riverpod.dart';
import 'package:mi_transfermovil/presentation/providers/socketio/socketio_provider.dart';
import 'package:mi_transfermovil/presentation/widgets/banking/split_bank_card.dart';

//* Home del diseño banking (plantilla) — datos mock.
class BankingHomePage extends ConsumerWidget {
  const BankingHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    SizeConfig.init(context);
    final size = MediaQuery.of(context).size;

    return Material(
      color: BankingColors.bgColor(context),
      elevation: 0,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            height: size.height * 0.44,
            color: BankingColors.headerColor(context),
          ),
          ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            children: [
              //* keep alive providers
              Consumer(
                builder: (_, WidgetRef ref, _) {
                  ref.watch(connectivityStatusProvider);
                  ref.watch(socketioProvider);
                  ref.watch(homeProvider);
                  return const SizedBox.shrink();
                },
              ),
              Gap(getProportionateScreenHeight(50)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola Tino',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 16,
                        ),
                      ),
                      const Gap(3),
                      const Text(
                        'Bienvenido de nuevo',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: const Icon(
                        IconlyBold.Notification,
                        color: BankingStyles.accentColor,
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(25),
              FittedBox(
                child: SplitBankCard(
                  leftColor: BankingColors.cardColor(context),
                  rightColor: BankingStyles.yellowColor,
                  logoAsset: Assets.cardsVisaYellow,
                  amount: r'$20,000.00',
                  amountColor: Colors.white,
                  cardNumber: '3829 4820 4629 5025',
                  labelColor: Colors.white.withValues(alpha: 0.5),
                  cardNumberColor: Colors.white,
                  valid: '05/22',
                  validColor: BankingStyles.primaryColor,
                  validLabelColor: BankingStyles.primaryColor,
                  rightIconBg: BankingStyles.greenColor,
                  rightIconColor: Colors.white,
                ),
              ),
              const Gap(15),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: BankingColors.accentColor(context),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: shortcutListMock.map<Widget>((item) {
                    return InkWell(
                    onTap: () {
                      final route = item['route'] as String?;
                      if (route == null) return;
                      //* pestañas del shell → cambiar de pestaña;
                      //* rutas secundarias → apilar encima
                      const tabs = ['/home', '/wallet', '/stats', '/profile'];
                      if (tabs.contains(route)) {
                        context.go(route);
                      } else {
                        context.push(route);
                      }
                    },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (item['color'] as Color).withValues(
                            alpha: 0.15,
                          ),
                        ),
                        child: Icon(item['icon'] as IconData, color: item['color'] as Color),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const Gap(20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Transacciones',
                    style: TextStyle(
                      color: BankingColors.textColor(context),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        'Hoy',
                        style: TextStyle(
                          color: BankingColors.subTextColor(context),
                          fontSize: 16,
                        ),
                      ),
                      const Gap(3),
                      Icon(
                        CupertinoIcons.chevron_down,
                        color: BankingColors.subTextColor(context),
                        size: 17,
                      ),
                    ],
                  ),
                ],
              ),
              MediaQuery.removePadding(
                removeTop: true,
                context: context,
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: transactionsMock.length,
                  itemBuilder: (c, i) {
                    final trs = transactionsMock[i];
                    return ListTile(
                      isThreeLine: true,
                      minLeadingWidth: 10,
                      minVerticalPadding: 20,
                      contentPadding: const EdgeInsets.all(0),
                      leading: Container(
                        width: 40,
                        height: 40,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: BankingColors.accentColor(context),
                          boxShadow: [
                            BoxShadow(
                              offset: const Offset(0, 1),
                              color: Colors.white.withValues(alpha: 0.1),
                              blurRadius: 2,
                              spreadRadius: 1,
                            ),
                          ],
                          image: i == 0
                              ? null
                              : DecorationImage(
                                  image: AssetImage(trs['avatar'] as String),
                                  fit: BoxFit.cover,
                                ),
                          shape: BoxShape.circle,
                        ),
                        child: i == 0
                            ? Icon(
                                trs['icon'] as IconData,
                                color: const Color(0xFFFF736C),
                                size: 20,
                              )
                            : const SizedBox(),
                      ),
                      title: Text(
                        trs['name'] as String,
                        style: TextStyle(
                          color: BankingColors.textColor(context),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        trs['date'] as String,
                        style: TextStyle(
                          color: BankingColors.subTextColor(context),
                        ),
                      ),
                      trailing: Text(
                        trs['amount'] as String,
                        style: TextStyle(
                          fontSize: 17,
                          color: BankingColors.textColor(context),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
