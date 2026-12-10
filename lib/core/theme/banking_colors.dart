import 'package:flutter/material.dart';
import 'package:mi_transfermovil/core/theme/banking_styles.dart';

//* Paleta contextual (light/dark) del diseño banking —
//* equivalente a Repository.dart del template, usando el brightness del tema app.
class BankingColors {
  BankingColors._();

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bgColor(BuildContext context) =>
      _isDark(context) ? BankingStyles.primaryColor : BankingStyles.whiteColor;

  static Color cardColor(BuildContext context) =>
      _isDark(context) ? BankingStyles.greenColor : BankingStyles.accentColor;

  static Color cardColor2(BuildContext context) =>
      _isDark(context) ? BankingStyles.accentColor : BankingStyles.greenColor;

  static Color navbarColor(BuildContext context) => _isDark(context)
      ? BankingStyles.primaryWithOpacityColor
      : BankingStyles.whiteColor;

  static Color selectedItemColor(BuildContext context) =>
      _isDark(context) ? BankingStyles.blueColor : BankingStyles.greenColor;

  static Color textColor(BuildContext context) =>
      _isDark(context) ? BankingStyles.whiteColor : BankingStyles.primaryColor;

  static Color fieldColor(BuildContext context) => _isDark(context)
      ? BankingStyles.whiteColor.withValues(alpha: 0.5)
      : Colors.grey;

  static Color headerColor(BuildContext context) =>
      _isDark(context) ? BankingStyles.primaryColor : BankingStyles.greenColor;

  static Color dividerColor(BuildContext context) =>
      _isDark(context) ? BankingStyles.primaryColor : BankingStyles.greyColor;

  static Color subTextColor(BuildContext context) => _isDark(context)
      ? BankingStyles.whiteColor.withValues(alpha: 0.7)
      : BankingStyles.primaryColor.withValues(alpha: 0.7);

  static Color iconColor(BuildContext context) => _isDark(context)
      ? BankingStyles.whiteColor.withValues(alpha: 0.2)
      : BankingStyles.greyColor;

  static Color headerColor2(BuildContext context) => _isDark(context)
      ? BankingStyles.primaryWithOpacityColor
      : BankingStyles.greenColor;

  static Color accentColor(BuildContext context) => _isDark(context)
      ? BankingStyles.primaryWithOpacityColor
      : BankingStyles.greyColor;

  static Color accentColor2(BuildContext context) => _isDark(context)
      ? BankingStyles.primaryWithOpacityColor
      : Colors.transparent;

  static Color notificationColor(BuildContext context) => _isDark(context)
      ? BankingStyles.whiteColor
      : BankingStyles.primaryColor;

  static Color thumbColor(BuildContext context) =>
      _isDark(context) ? BankingStyles.blueColor : BankingStyles.greyColor;

  static Color activeColor(BuildContext context) =>
      _isDark(context) ? BankingStyles.whiteColor : BankingStyles.greyColor;

  static Color titleColor(BuildContext context) =>
      _isDark(context) ? BankingStyles.whiteColor : BankingStyles.greenColor;
}
