import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:water_kart/core/widgets/text_field_with_label.dart';

import '../utils/extensions.dart';


/// @Created by akash on 29-12-2025.
/// Know more about author at https://akash.cloudemy.in

class SearchTextField extends StatelessWidget {
  const SearchTextField({
    super.key,
    this.padding,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.label,

    this.readOnly = false, this.hint,
  });

  final EdgeInsetsGeometry? padding;
  final TextEditingController controller;
  final Function(String? value)? onChanged;
  final Function(String? value)? onSubmitted;

  final String? label;
  final String? hint;
  final bool readOnly;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    var isEmpty = controller.text.isEmpty.obs;
    return TextFieldWithLabel(
      controller: controller,
      padding: padding,
      label: label,
      readOnly: readOnly,
      isDense: true,
      hint: hint??"Search",
      focusNode: focusNode,
      textInputType: TextInputType.text,
      onChanged: (value) {
        onChanged?.call(value);
        isEmpty.value = controller.text.isEmpty;
      },
      onSubmitted: onSubmitted,
      inputAction: TextInputAction.search,
      suffix: Obx(
        () => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isEmpty.value)
              IconButton(
                onPressed: () {
                  controller.text = '';
                  isEmpty.value = controller.text.isEmpty;
                  onChanged?.call(null);
                  onSubmitted?.call(null);
                },
                icon: Icon(
                  Icons.close,
                  color: context.colorScheme.outlineVariant,
                ),
              ),
            IconButton(
              onPressed: () {
                Get.snackbar("Voice Search", "Listening for water suppliers...", snackPosition: SnackPosition.BOTTOM);
              },
              icon: Icon(Icons.mic_none_rounded, color: context.colorScheme.primary),
            ),
          ],
        ),
      ),
      prefix: Icon(Icons.search, color: context.colorScheme.outlineVariant),
    );
  }
}
