import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:mi_transfermovil/core/constants/iconly/iconly_light.dart';
import 'package:mi_transfermovil/core/theme/banking_colors.dart';

AppBar bankingAppBar({
  required String title,
  required bool implyLeading,
  required BuildContext context,
  bool? hasAction,
}) {
  return AppBar(
    centerTitle: true,
    title: Text(
      title,
      style: TextStyle(
        color: BankingColors.textColor(context),
        fontSize: 18,
        fontFamily: 'DMSans',
      ),
    ),
    backgroundColor: Colors.transparent,
    elevation: 0,
    leading: implyLeading == true
        ? Transform.scale(
            scale: 0.7,
            child: IconButton(
              icon: Icon(
                Icons.keyboard_backspace_rounded,
                size: 33,
                color: BankingColors.textColor(context),
              ),
              onPressed: () => context.pop(),
            ),
          )
        : const SizedBox(),
    actions: hasAction == true
        ? [
            Icon(IconlyBroken.Search, color: BankingColors.textColor(context)),
            const Gap(15),
          ]
        : null,
  );
}
