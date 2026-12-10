import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:mi_transfermovil/core/constants/iconly/iconly_bold.dart';
import 'package:mi_transfermovil/core/theme/banking_colors.dart';
import 'package:mi_transfermovil/core/theme/banking_styles.dart';
import 'package:mi_transfermovil/generated/assets.dart';
import 'package:mi_transfermovil/presentation/widgets/banking/banking_app_bar.dart';
import 'package:mi_transfermovil/presentation/widgets/banking/split_bank_card.dart';

//* Wallet: todas las tarjetas (diseño, datos mock)
class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BankingColors.bgColor(context),
      appBar: bankingAppBar(
        title: 'Todas las tarjetas',
        implyLeading: false,
        context: context,
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () => context.push('/add_card'),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.78,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    color: BankingColors.accentColor(context),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        CupertinoIcons.add,
                        color: BankingColors.textColor(context),
                        size: 20,
                      ),
                      const Gap(10),
                      Text(
                        'AÑADIR NUEVA TARJETA',
                        style: TextStyle(
                          color: BankingColors.textColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              CircleAvatar(
                backgroundColor: BankingColors.accentColor(context),
                child: Icon(
                  IconlyBold.Scan,
                  color: BankingColors.textColor(context),
                ),
                radius: 23,
              ),
            ],
          ),
          const Gap(22),
          //* Visa (teal + lima)
          FittedBox(
            child: SplitBankCard(
              leftColor: BankingStyles.greenColor,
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
          const Gap(20),
          //* Mastercard (menta + teal)
          FittedBox(
            child: SplitBankCard(
              leftColor: const Color(0xFF7BE8B8),
              rightColor: BankingStyles.greenColor,
              logoAsset: Assets.cardsMastercard,
              amount: r'$20,000.00',
              amountColor: BankingStyles.primaryColor,
              cardNumber: '3829 4820 4629 5025',
              labelColor: BankingStyles.primaryColor.withValues(alpha: 0.7),
              cardNumberColor: BankingStyles.primaryColor,
              valid: '06/22',
              validColor: Colors.white,
              validLabelColor: Colors.white.withValues(alpha: 0.5),
              rightIconBg: Colors.white,
              rightIconColor: BankingStyles.greenColor,
            ),
          ),
          const Gap(20),
          //* Payoneer (naranja + lima)
          FittedBox(
            child: SplitBankCard(
              leftColor: const Color(0xFFFF9E44),
              rightColor: BankingStyles.yellowColor,
              logoAsset: Assets.cardsPaionner,
              logoWidth: 80,
              amount: r'$20,000.00',
              amountColor: Colors.white,
              cardNumber: '3829 4820 4629 5025',
              labelColor: Colors.white.withValues(alpha: 0.5),
              cardNumberColor: Colors.white,
              valid: '05/22',
              validColor: BankingStyles.primaryColor,
              validLabelColor: BankingStyles.primaryColor,
              rightIconBg: BankingStyles.primaryColor,
              rightIconColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
