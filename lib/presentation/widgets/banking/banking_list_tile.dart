import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mi_transfermovil/core/extensions/custom_context.dart';
import 'package:mi_transfermovil/core/theme/banking_colors.dart';
import 'package:mi_transfermovil/core/theme/banking_styles.dart';
import 'package:mi_transfermovil/presentation/providers/theme/theme_provider.riverpod.dart';

//* Tile del menú Profile (Information, Security, ... y Dark Mode)
class BankingListTile extends ConsumerWidget {
  const BankingListTile({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
    this.callback,
    this.isDarkModeToggle = false,
  });

  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback? callback;
  final bool isDarkModeToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 2),
      leading: Container(
        width: 42,
        height: 42,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: BankingColors.accentColor(context),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      minLeadingWidth: 50,
      horizontalTitleGap: 13,
      title: Text(
        title,
        style: TextStyle(fontSize: 17, color: BankingColors.textColor(context)),
      ),
      trailing: isDarkModeToggle
          ? CupertinoSwitch(
              thumbColor: BankingStyles.blueColor,
              activeColor: BankingColors.activeColor(context),
              trackColor: BankingColors.activeColor(context),
              value: !_isLight(context, ref),
              onChanged: (v) => ref
                  .read(themeProvider.notifier)
                  .changeTheme(v ? 2 : 1),
            )
          : Icon(
              CupertinoIcons.arrow_right,
              color: BankingColors.textColor(context),
            ),
      onTap: callback,
    );
  }

  bool _isLight(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    if (theme == 0) return context.isLightMode;
    return theme == 1;
  }
}
