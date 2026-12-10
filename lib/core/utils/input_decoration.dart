import 'package:flutter/material.dart';
import 'package:mi_transfermovil/core/theme/banking_colors.dart';
import 'package:mi_transfermovil/core/theme/banking_styles.dart';

inputDecoration({
  String? text,
  IconData? prefixIcon,
  Widget? suffixIcon,
  required BuildContext context,
}) {
  return InputDecoration(
    hintText: text,
    hintStyle: TextStyle(color: BankingColors.fieldColor(context)),
    prefixIcon: prefixIcon == null
        ? null
        : Icon(prefixIcon, color: BankingStyles.primaryColor),
    suffixIcon: suffixIcon,
    contentPadding: prefixIcon == null
        ? const EdgeInsets.only(top: 15, left: 15)
        : const EdgeInsets.only(top: 0),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(
        color: BankingColors.fieldColor(context),
        width: 1.6,
      ),
      borderRadius: BorderRadius.circular(10),
    ),
    border: OutlineInputBorder(
      borderSide: BorderSide(
        color: BankingColors.fieldColor(context),
        width: 1.6,
      ),
      borderRadius: BorderRadius.circular(10),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(
        color: BankingColors.fieldColor(context),
        width: 1.6,
      ),
      borderRadius: BorderRadius.circular(10),
    ),
  );
}
