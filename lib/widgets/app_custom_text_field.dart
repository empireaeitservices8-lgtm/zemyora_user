import 'package:zemyora/utils/colors.dart';
import 'package:zemyora/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatelessWidget {
  final String? label;
  final String? hint;
  final Widget? prefixWidget;
  final Widget? suffixWidget;
  final bool? password;
  final int? numberOfLines;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? padding;
  final FocusNode? focusNode;
  final VoidCallback? onSuffixTap;
  final String? Function(String? value)? validator;
  final TextInputType? kbType;
  final String? initialValue;
  final TextEditingController? controller;
  final bool? obscureText;
  final bool isMandatory;
  final bool isEnabled;
  final bool? isTextCapital;
  final VoidCallback? onClick;
  final TextCapitalization textCapitalization;
  final int? minLines;
  final double? suffixWidgetWidth;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? labelStyle;
  final List<TextInputFormatter>? inputFormatters;
  final TextStyle? hintStyle;
  final bool enableRoundedBorder;
  final bool autoFocus;
  final double borderRadius;
  final EdgeInsetsGeometry? prefixPadding;
  final Color? borderColor;
  final Color? enabledBorderColor;
  final Color? fillColor;
  final BoxConstraints? prefixIconConstraints;
  final AutovalidateMode? autovalidateMode;
  final void Function(String)? onChanged;

  const CustomTextField({
    super.key,
    this.textStyle,
    this.padding,
    this.label,
    this.hint,
    this.prefixWidget,
    this.suffixWidget,
    this.password,
    this.numberOfLines,
    this.focusNode,
    this.onSuffixTap,
    this.kbType,
    this.initialValue,
    this.controller,
    this.obscureText,
    this.validator,
    this.contentPadding,
    this.labelStyle,
    this.hintStyle,
    this.isMandatory = false,
    this.isEnabled = true,
    this.minLines = 1,
    this.isTextCapital = false,
    this.suffixWidgetWidth = 50,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.enableRoundedBorder = false,
    this.borderRadius = 30,
    this.onClick,
    this.borderColor,
    this.enabledBorderColor,
    this.fillColor,
    this.prefixIconConstraints,
    this.autovalidateMode,
    this.prefixPadding,
    this.onChanged,
    this.autoFocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.only(top: 16),
      child: FormField<String>(
        builder: (FormFieldState<String> state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label != null)
                RichText(
                  text: TextSpan(
                    text: label,
                    style:
                        labelStyle ??
                        tsS12W400.copyWith(color: AppColors().colorBlack),
                    children: [
                      if (isMandatory)
                        TextSpan(
                          text: " *",
                          style: tsS12W400.copyWith(
                            color: AppColors().colorDE202B,
                          ),
                        ),
                    ],
                  ),
                ),
              // if (label != null) SizedBox(height: 4),
              SizedBox(
                //height: numberOfLines == null ? 50 : null,
                child: GestureDetector(
                  onTap: () {
                    if (!isEnabled) {
                      FocusScope.of(context).unfocus();
                      onClick!();
                    }
                  },
                  child: TextFormField(
                    autofocus: autoFocus,
                    validator: validator,
                    autovalidateMode:
                        autovalidateMode ?? AutovalidateMode.onUserInteraction,
                    cursorColor: AppColors().colorBlack,
                    controller: controller,
                    initialValue: initialValue,
                    onChanged: onChanged,
                    scrollPadding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    keyboardType: kbType,
                    focusNode: focusNode,
                    enabled: isEnabled,
                    textCapitalization: textCapitalization,
                    inputFormatters: inputFormatters,
                    maxLines: numberOfLines ?? 1,
                    minLines: minLines,
                    obscureText: password ?? false,
                    style:
                        textStyle ??
                        tsS16W500.copyWith(color: AppColors().colorBlack),
                    decoration: InputDecoration(
                      contentPadding: prefixWidget == null
                          ? contentPadding ??
                                EdgeInsets.only(
                                  left: 0,
                                  top: 12,
                                  right: 4,
                                  bottom: 16,
                                )
                          : contentPadding ??
                                EdgeInsets.only(
                                  left: 0,
                                  top: 12,
                                  right: 4,
                                  bottom: 4,
                                ),
                      filled: fillColor != null,
                      fillColor: fillColor,
                      isDense: true,
                      suffixIcon: suffixWidget != null
                          //  suffixIconConstraints: BoxConstraints(minWidth: 15, minHeight: 19,maxWidth: 15, maxHeight: 19,),
                          ? InkWell(
                              onTap: onSuffixTap,
                              child: SizedBox(
                                width: suffixWidgetWidth,
                                child: Padding(
                                  padding: EdgeInsets.only(right: 15),
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: suffixWidget,
                                  ),
                                ),
                              ),
                            )
                          : null,
                      errorStyle: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFC62828),
                        height: 1.25,
                      ),
                      errorBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: Color(0xFFC62828),
                        ),
                        borderRadius: BorderRadius.circular(
                          enableRoundedBorder ? borderRadius : 8,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: borderColor ?? AppColors().colorBlack,
                        ),
                        borderRadius: BorderRadius.circular(
                          enableRoundedBorder ? borderRadius : 8,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: Color(0xFFC62828),
                          width: 1.2,
                        ),
                        borderRadius: BorderRadius.circular(
                          enableRoundedBorder ? borderRadius : 8,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: enabledBorderColor ?? AppColors().colorBCBCBC,
                        ),
                        borderRadius: BorderRadius.circular(
                          enableRoundedBorder ? borderRadius : 8,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: enabledBorderColor ?? AppColors().colorBCBCBC,
                        ),
                        borderRadius: BorderRadius.circular(
                          enableRoundedBorder ? borderRadius : 8,
                        ),
                      ),
                      prefixIconConstraints: prefixIconConstraints,
                      prefixIcon: prefixWidget != null
                          ? Padding(
                              padding:
                                  prefixPadding ??
                                  EdgeInsets.only(left: 0, top: 4, right: 4),
                              child: prefixWidget,
                            )
                          : null,
                      // label: Text(label),
                      hintText: hint ?? '',
                      hintStyle:
                          hintStyle ??
                          tsS15W500.copyWith(color: AppColors().colorBDBDBD),
                    ),
                  ),
                ),
              ),
              if (state.hasError) const Text("erro"),
            ],
          );
        },
      ),
    );
  }
}
