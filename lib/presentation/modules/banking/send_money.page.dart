import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:mi_transfermovil/core/theme/banking_colors.dart';
import 'package:mi_transfermovil/core/utils/size_config.dart';
import 'package:mi_transfermovil/generated/assets.dart';
import 'package:mi_transfermovil/presentation/widgets/banking/banking_app_bar.dart';
import 'package:mi_transfermovil/presentation/widgets/banking/buttons.dart';
import 'package:mi_transfermovil/presentation/widgets/banking/people_slider.dart';

//* Send Money (diseño mock, datos dummy)
class SendMoneyPage extends StatefulWidget {
  const SendMoneyPage({super.key});

  @override
  State<SendMoneyPage> createState() => _SendMoneyPageState();
}

class _SendMoneyPageState extends State<SendMoneyPage> {
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    _amountController.text = r'$1600.00';
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      backgroundColor: BankingColors.bgColor(context),
      appBar: bankingAppBar(
        title: 'Enviar dinero',
        implyLeading: true,
        context: context,
      ),
      bottomSheet: Container(
        color: BankingColors.bgColor(context),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 40),
        child: elevatedButton(
          color: BankingColors.selectedItemColor(context),
          context: context,
          callback: () {},
          text: 'Enviar dinero',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          Stack(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: BankingColors.headerColor2(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Image.asset(
                          Assets.cardsVisaWhite,
                          width: 60,
                          height: 45,
                          fit: BoxFit.cover,
                        ),
                        const Padding(
                          padding: EdgeInsets.only(top: 20, right: 5),
                          child: Text(
                            r'$20,000.00',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 21,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(24),
                    customColumn(
                      title: 'NÚMERO DE TARJETA',
                      subtitle: '3829 4820 4629 5025',
                    ),
                    const Gap(15),
                  ],
                ),
              ),
              Positioned(
                bottom: 0,
                right: 70,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(50),
                    ),
                    color: BankingColors.bgColor(context),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: BankingColors.headerColor2(context),
                    ),
                    child: Icon(
                      Icons.keyboard_backspace_rounded,
                      color: Colors.white.withValues(alpha: 0.5),
                      size: 18,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 18,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(50),
                    ),
                    color: BankingColors.bgColor(context),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: BankingColors.headerColor2(context),
                    ),
                    child: Transform.rotate(
                      angle: math.pi,
                      child: const Icon(
                        Icons.keyboard_backspace_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Gap(20),
          const PeopleSlider(),
          const Gap(10),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: BankingColors.accentColor2(context),
              border: Border.all(color: BankingColors.accentColor(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        r'$1600.00',
                        style: TextStyle(
                          color: BankingColors.titleColor(context),
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: BankingColors.dividerColor(context),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'USD',
                              style: TextStyle(
                                color: BankingColors.titleColor(context),
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Gap(8),
                            Icon(
                              CupertinoIcons.chevron_down,
                              color: BankingColors.titleColor(context),
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                  color: BankingColors.dividerColor(context),
                  thickness: 2,
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Text(
                    'Propósito de la transferencia',
                    style: TextStyle(
                      color: BankingColors.subTextColor(context),
                    ),
                  ),
                ),
                const Gap(10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget customColumn({required String title, required String subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.5)),
        ),
        const Gap(2),
        Text(
          subtitle,
          style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.8)),
        ),
      ],
    );
  }
}
