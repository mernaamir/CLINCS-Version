import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';

/// A labelled text field (plan §4, canvas DoctorForm and LoginErrors):
/// label above, red "*" when required, "(optional)" when marked, 46 high,
/// 1 px controlLine, 2 px blue on focus. An error turns the border red at
/// 2 px and names the problem under the field with an icon, so colour is
/// never the only signal.
///
/// A password field always has the show/hide button (N-06, official).
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    this.controller,
    this.onChanged,
    this.hint,
    this.placeholder,
    this.readOnly = false,
    this.errorText,
    this.required = false,
    this.optional = false,
    this.password = false,
    this.keyboardType,
    this.textInputAction,
    this.textDirection,
    this.autofillHints,
    this.maxLines = 1,
    this.prefixText,
    this.suffixText,
    super.key,
  }) : assert(!(required && optional), 'A field is required or optional');

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  /// Help under the field (hidden while an error shows).
  final String? hint;

  /// Example text inside the empty field ("name@example.com").
  final String? placeholder;

  /// Shows the value without letting it change (canvas ForgotPassword,
  /// after sending).
  final bool readOnly;
  final String? errorText;
  final bool required;
  final bool optional;
  final bool password;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  /// Force LTR for emails, phones and links.
  final TextDirection? textDirection;
  final Iterable<String>? autofillHints;

  /// More than 1 makes a text area.
  final int maxLines;

  /// Fixed text before the value, such as «+965» (canvas PhoneBooking).
  final String? prefixText;

  /// After the value, muted: «٪» (canvas OfferForm).
  final String? suffixText;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final hasError = widget.errorText != null;

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
      borderSide: BorderSide(color: color, width: width),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        FieldLabel(
          label: widget.label,
          required: widget.required,
          optional: widget.optional,
        ),
        TextField(
          controller: widget.controller,
          onChanged: widget.onChanged,
          obscureText: widget.password && _obscured,
          enableSuggestions: !widget.password,
          autocorrect: !widget.password,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textDirection: widget.textDirection,
          autofillHints: widget.autofillHints,
          readOnly: widget.readOnly,
          maxLines: widget.password ? 1 : widget.maxLines,
          minLines: widget.maxLines > 1 ? 3 : 1,
          style: texts.bodyLarge,
          cursorColor: context.scheme.primary,
          decoration: InputDecoration(
            isDense: true,
            hintText: widget.placeholder,
            hintTextDirection: widget.textDirection,
            prefixText: widget.prefixText == null
                ? null
                : '${widget.prefixText} ',
            prefixStyle: texts.bodyLarge.copyWith(color: colors.muted),
            suffixText: widget.suffixText,
            suffixStyle: texts.bodyLarge.copyWith(color: colors.muted),
            filled: true,
            fillColor: context.scheme.surface,
            constraints: const BoxConstraints(minHeight: AppSizes.field),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s12,
            ),
            enabledBorder: hasError
                ? border(colors.danger, 2)
                : border(colors.controlLine, 1),
            focusedBorder: border(
              hasError ? colors.danger : context.scheme.primary,
              2,
            ),
            suffixIcon: widget.password
                ? _PasswordToggle(
                    obscured: _obscured,
                    onTap: () => setState(() => _obscured = !_obscured),
                  )
                : null,
          ),
        ),
        if (hasError)
          FieldError(widget.errorText!)
        else if (widget.hint != null)
          Text(
            widget.hint!,
            style: texts.label.copyWith(
              color: colors.muted,
              fontWeight: FontWeight.w400,
            ),
          ),
      ],
    );
  }
}

/// N-06: the eye on every password field. One label ("Show password") with
/// a toggled state, as the canvas names it.
class _PasswordToggle extends StatelessWidget {
  const _PasswordToggle({required this.obscured, required this.onTap});

  final bool obscured;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    toggled: !obscured,
    label: 'field_show_password'.tr(),
    excludeSemantics: true,
    child: IconButton(
      onPressed: onTap,
      icon: Icon(
        obscured ? AppIcons.showPassword : AppIcons.hidePassword,
        size: 20,
        color: context.colors.muted,
      ),
    ),
  );
}

/// A field's name above it, with «*» when required (canvas forms).
class FieldLabel extends StatelessWidget {
  const FieldLabel({
    required this.label,
    this.required = false,
    this.optional = false,
    super.key,
  });

  final String label;
  final bool required;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Text.rich(
      TextSpan(
        text: label,
        children: [
          if (required)
            TextSpan(
              text: ' *',
              style: TextStyle(color: colors.danger),
            ),
          if (optional)
            TextSpan(
              text: ' ${'field_optional'.tr()}',
              style: TextStyle(
                color: colors.muted,
                fontWeight: FontWeight.w400,
              ),
            ),
        ],
      ),
      style: context.texts.caption.copyWith(
        color: colors.ink,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

/// The red line under a field that failed, announced once shown.
class FieldError extends StatelessWidget {
  const FieldError(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s6,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 2),
          child: Icon(AppIcons.alert, size: 14, color: colors.danger),
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              text,
              style: context.texts.label.copyWith(
                color: colors.danger,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
