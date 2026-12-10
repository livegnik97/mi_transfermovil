import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:mi_transfermovil/core/theme/banking_colors.dart';
import 'package:mi_transfermovil/core/utils/input_decoration.dart';
import 'package:mi_transfermovil/core/utils/size_config.dart';

class DefaultTextField extends StatelessWidget {
  const DefaultTextField({
    super.key,
    this.focusNode,
    required this.controller,
    required this.title,
    this.mandatory = true,
    this.obscure,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.onFieldSubmitted,
    this.textInputAction,
    this.enabled,
    this.label,
  });

  final FocusNode? focusNode;
  final TextEditingController? controller;
  final String title;
  final String? label;
  final bool mandatory;
  final bool? obscure;
  final FormFieldValidator<String>? validator;
  final Widget? suffixIcon;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputAction? textInputAction;
  final bool? enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: BankingColors.subTextColor(context),
            fontWeight: FontWeight.w500,
            fontSize: 15,
          ),
        ),
        Gap(getProportionateScreenHeight(5)),
        TextFormField(
          obscureText: obscure ?? false,
          enabled: enabled,
          focusNode: focusNode,
          keyboardType: keyboardType,
          cursorColor: BankingColors.fieldColor(context),
          textInputAction: textInputAction ?? TextInputAction.next,
          onFieldSubmitted: onFieldSubmitted,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Este campo es obligatorio';
            }
            return validator?.call(value);
          },
          controller: controller,
          decoration: inputDecoration(
            text: label ?? title,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            context: context,
          ),
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: TextStyle(color: BankingColors.fieldColor(context)),
        ),
        Gap(getProportionateScreenHeight(20)),
      ],
    );
  }
}
