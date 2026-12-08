import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

/// Reusable, production-grade EditText / TextField following SOLID principles:
/// - Single Responsibility (SRP): Manages devotional input layout, state decoration, clear trigger, and errors.
/// - Open/Closed (OCP): Configurable through formatters, actions, prefixes/suffixes, and custom validators without changing internal implementation.
/// - Liskov Substitution (LSP): Fully compatible with standard Flutter form workflows and controllers.
/// - Interface Segregation (ISP): Provides fine-grained properties without forcing unused dependencies.
/// - Dependency Inversion (DIP): Depends on abstract controller and callback signatures.
class AppTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? initialValue;
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final bool autofocus;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool showClearButton;
  final FocusNode? focusNode;
  final String? semanticLabel;

  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.inputFormatters,
    this.prefixIcon,
    this.suffixIcon,
    this.showClearButton = false,
    this.focusNode,
    this.semanticLabel,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late TextEditingController _effectiveController;
  bool _showClear = false;

  @override
  void initState() {
    super.initState();
    _effectiveController = widget.controller ?? TextEditingController(text: widget.initialValue);
    _showClear = widget.showClearButton && _effectiveController.text.isNotEmpty;
    _effectiveController.addListener(_onTextChange);
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onTextChange);
      _effectiveController = widget.controller ?? TextEditingController(text: widget.initialValue);
      _effectiveController.addListener(_onTextChange);
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _effectiveController.dispose();
    } else {
      _effectiveController.removeListener(_onTextChange);
    }
    super.dispose();
  }

  void _onTextChange() {
    final shouldShow = widget.showClearButton && _effectiveController.text.isNotEmpty;
    if (_showClear != shouldShow) {
      setState(() {
        _showClear = shouldShow;
      });
    }
  }

  void _handleClear() {
    _effectiveController.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final Widget? effectiveSuffix = _showClear
        ? IconButton(
            icon: const Icon(Icons.clear, size: 16, color: AppColors.textMuted),
            onPressed: _handleClear,
            tooltip: 'Clear',
          )
        : widget.suffixIcon;

    return Semantics(
      textField: true,
      enabled: widget.enabled,
      label: widget.semanticLabel ?? widget.label ?? widget.hintText ?? 'Input field',
      hint: widget.hintText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label != null) ...[
            Text(
              widget.label!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontFamilyFallback: AppTypography.fontFallbacks,
              ),
            ),
            const SizedBox(height: 6),
          ],
          TextFormField(
            controller: _effectiveController,
            focusNode: widget.focusNode,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            autofocus: widget.autofocus,
            obscureText: widget.obscureText,
            maxLines: widget.obscureText ? 1 : widget.maxLines,
            minLines: widget.minLines,
            maxLength: widget.maxLength,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            inputFormatters: widget.inputFormatters,
            validator: widget.validator,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onSubmitted,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              height: 1.4,
              fontFamilyFallback: AppTypography.fontFallbacks,
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
                fontFamilyFallback: AppTypography.fontFallbacks,
              ),
              helperText: widget.helperText,
              helperStyle: const TextStyle(fontSize: 10, color: AppColors.textMuted),
              errorText: widget.errorText,
              errorStyle: const TextStyle(fontSize: 10, color: AppColors.destructive),
              prefixIcon: widget.prefixIcon != null
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: widget.prefixIcon,
                    )
                  : null,
              prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              suffixIcon: effectiveSuffix,
              suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              filled: true,
              fillColor: widget.enabled ? AppColors.cardSurface : AppColors.cardAlt,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.saffron, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.destructive, width: 1.2),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.destructive, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

