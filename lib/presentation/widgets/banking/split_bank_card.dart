import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:mi_transfermovil/core/theme/banking_styles.dart';

//* Tarjeta bancaria "partida" (panel izquierdo + panel VALID derecho)
//* usada en Home y Wallet.
class SplitBankCard extends StatelessWidget {
  const SplitBankCard({
    super.key,
    required this.leftColor,
    required this.rightColor,
    required this.logoAsset,
    this.logoWidth = 60,
    required this.amount,
    this.amountColor = Colors.white,
    required this.cardNumber,
    this.labelColor = const Color(0x80FFFFFF),
    this.cardNumberColor = Colors.white,
    this.valid,
    this.validColor = BankingStyles.primaryColor,
    this.validLabelColor = BankingStyles.primaryColor,
    this.rightIconBg = BankingStyles.greenColor,
    this.rightIconColor = Colors.white,
  });

  final Color leftColor;
  final Color rightColor;
  final String logoAsset;
  final double logoWidth;
  final String amount;
  final Color amountColor;
  final String cardNumber;
  final Color labelColor;
  final Color cardNumberColor;
  final String? valid;
  final Color validColor;
  final Color validLabelColor;
  final Color rightIconBg;
  final Color rightIconColor;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return FittedBox(
      child: SizedBox(
        height: size.height * 0.23,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: size.width * 0.67,
              padding: const EdgeInsets.fromLTRB(16, 10, 0, 20),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(15),
                ),
                color: leftColor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    logoAsset,
                    width: logoWidth,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                  Text(
                    amount,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 32,
                      color: amountColor,
                    ),
                  ),
                  const Gap(20),
                  Text(
                    'NÚMERO DE TARJETA',
                    style: TextStyle(color: labelColor, fontSize: 12),
                  ),
                  const Gap(5),
                  Text(
                    cardNumber,
                    style: TextStyle(color: cardNumberColor, fontSize: 15),
                  ),
                ],
              ),
            ),
            Container(
              width: size.width * 0.27,
              padding: const EdgeInsets.fromLTRB(20, 10, 0, 20),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(15),
                ),
                color: rightColor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(top: 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: rightIconBg,
                    ),
                    child: Icon(
                      Icons.swipe_rounded,
                      color: rightIconColor,
                      size: 20,
                    ),
                  ),
                  const Spacer(),
                  if (valid != null) ...[
                    Text(
                      'VÁLIDA',
                      style: TextStyle(fontSize: 12, color: validLabelColor),
                    ),
                    const Gap(5),
                    Text(
                      valid!,
                      style: TextStyle(fontSize: 15, color: validColor),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
