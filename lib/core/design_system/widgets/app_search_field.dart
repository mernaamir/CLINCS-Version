import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';

/// A search box (canvas Patients): white, 1 px controlLine, radius 12,
/// 48 high, a search icon first and a clear button once it holds text.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    required this.placeholder,
    required this.onChanged,
    required this.clearLabel,
    this.initialValue = '',
    super.key,
  });

  final String placeholder;
  final ValueChanged<String> onChanged;

  /// The clear button's spoken name («مسح البحث»).
  final String clearLabel;
  final String initialValue;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue &&
        widget.initialValue != _controller.text) {
      _controller.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
      borderSide: BorderSide(color: color, width: width),
    );
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      textInputAction: TextInputAction.search,
      style: context.texts.bodyLarge,
      cursorColor: context.scheme.primary,
      decoration: InputDecoration(
        isDense: true,
        hintText: widget.placeholder,
        hintStyle: context.texts.bodyLarge.copyWith(color: colors.muted),
        filled: true,
        fillColor: context.scheme.surface,
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget + 4),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: AppSpacing.s12,
        ),
        enabledBorder: border(colors.controlLine, 1),
        focusedBorder: border(context.scheme.primary, 2),
        prefixIcon: Icon(AppIcons.search, size: 20, color: colors.iconSoft),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: widget.clearLabel,
                onPressed: _clear,
                icon: Icon(AppIcons.close, size: 18, color: colors.muted),
              ),
      ),
    );
  }
}
