import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:mi_transfermovil/core/theme/banking_colors.dart';
import 'package:mi_transfermovil/core/theme/banking_styles.dart';
import 'package:mi_transfermovil/core/utils/size_config.dart';
import 'package:mi_transfermovil/generated/assets.dart';
import 'package:mi_transfermovil/presentation/widgets/banking/banking_app_bar.dart';
import 'package:mi_transfermovil/presentation/widgets/banking/buttons.dart';
import 'package:mi_transfermovil/presentation/widgets/banking/default_text_field.dart';

//* Add Card (diseño mock, datos dummy)
class AddCardPage extends StatefulWidget {
  const AddCardPage({super.key});

  @override
  State<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<AddCardPage> {
  final TextEditingController _cardHolderName = TextEditingController();
  final TextEditingController _cardNumber = TextEditingController();
  final TextEditingController _expiry = TextEditingController();
  final TextEditingController _cvv = TextEditingController();

  final List<String> paymentCardsList = [
    Assets.cardsVisa,
    Assets.cardsMastercard,
    Assets.cardsPaypal,
    Assets.cardsSkrill,
  ];
  int selectedCard = 0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final cardSize = size.height * 0.23;
    SizeConfig.init(context);
    return Scaffold(
      backgroundColor: BankingColors.bgColor(context),
      appBar: bankingAppBar(
        title: 'Añadir tarjeta',
        implyLeading: true,
        context: context,
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          //* Preview de la tarjeta
          SizedBox(
            width: double.infinity,
            height: cardSize,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: cardSize * 0.35,
                  padding: const EdgeInsets.fromLTRB(16, 10, 20, 20),
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(15),
                    ),
                    color: BankingStyles.greenColor,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        Assets.cardsVisaWhite,
                        width: 60,
                        height: 45,
                        fit: BoxFit.cover,
                      ),
                      const Text(
                        r'$00.00',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 0, 20),
                  height: cardSize * 0.65,
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(15),
                    ),
                    color: BankingStyles.yellowColor,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      customColumn(
                        title: 'NÚMERO DE TARJETA',
                        subtitle: '**** **** **** ****',
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          customColumn(
                            title: 'TITULAR',
                            subtitle: 'N/A',
                          ),
                          const Gap(40),
                          customColumn(title: 'VÁLIDA', subtitle: 'N/A'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Gap(20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: paymentCardsList.map<Widget>((paymentCard) {
              return MaterialButton(
                elevation: 0,
                color: BankingColors.accentColor(context),
                minWidth: 70,
                height: 100,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: AssetImage(paymentCard),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const Gap(15),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 700),
                      child: Icon(
                        selectedCard == paymentCardsList.indexOf(paymentCard)
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color:
                            selectedCard == paymentCardsList.indexOf(paymentCard)
                                ? BankingColors.selectedItemColor(context)
                                : Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
                onPressed: () {
                  setState(() {
                    selectedCard = paymentCardsList.indexOf(paymentCard);
                  });
                },
              );
            }).toList(),
          ),
          const Gap(30),
          DefaultTextField(
            controller: _cardHolderName,
            title: 'Nombre del titular',
          ),
          DefaultTextField(
            controller: _cardNumber,
            title: 'Número de tarjeta',
            label: '5632-1587-536-256',
          ),
          Row(
            children: [
              Flexible(
                child: DefaultTextField(
                  controller: _expiry,
                  title: 'Vencimiento',
                  label: '05/2022',
                ),
              ),
              const Gap(10),
              Flexible(
                child: DefaultTextField(
                  controller: _cvv,
                  title: 'CVC/CVV',
                  label: '******',
                  obscure: true,
                ),
              ),
            ],
          ),
          const Gap(10),
          elevatedButton(
            color: BankingColors.selectedItemColor(context),
            context: context,
            callback: () {},
            text: 'Añadir tarjeta',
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
          style: const TextStyle(fontSize: 12),
        ),
        const Gap(4),
        Text(subtitle, style: const TextStyle(fontSize: 16)),
      ],
    );
  }
}
