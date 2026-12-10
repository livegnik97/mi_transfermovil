import 'package:flutter/material.dart';
import 'package:mi_transfermovil/core/utils/size_config.dart';

class BankingStyles {
  BankingStyles._();

  static const Color primaryColor = Color(0xFF161D28);
  static const Color accentColor = Color(0xFF030C10);
  static const Color primaryWithOpacityColor = Color(0xFF212E3E);
  static const Color yellowColor = Color(0xFFDFE94B);
  static const Color greenColor = Color(0xFF024751);
  static const Color greyColor = Color(0xFFE6E8E8);
  static const Color whiteColor = Colors.white;
  static const Color buttonColor = Color(0xFF4C66EE);
  static const Color blueColor = Color(0xFF4BACF7);

  static TextStyle textStyle = TextStyle(
    fontSize: getProportionateScreenWidth(15),
  );
  static TextStyle titleStyle = TextStyle(
    fontFamily: 'DMSans',
    fontSize: getProportionateScreenWidth(19),
    fontWeight: FontWeight.w500,
  );
}
