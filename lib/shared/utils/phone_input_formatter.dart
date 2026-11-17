import 'package:flutter/services.dart';

/// Formats Brazilian phone numbers while keeping international input possible.
///
/// Brazilian numbers without a country prefix use `(DD) 99999-9999` or
/// `(DD) 9999-9999`. Numbers beginning with `+55` receive the same national
/// mask after the country code. Other `+` numbers are left in the format the
/// person typed, with unsupported characters removed.
class PhoneNumberInputFormatter extends TextInputFormatter {
  const PhoneNumberInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) {
      return newValue;
    }

    final text = newValue.text;
    if (text.isEmpty) return newValue;

    final cursor = newValue.selection.extentOffset < 0
        ? text.length
        : newValue.selection.extentOffset.clamp(0, text.length).toInt();
    final typedPrefix = text.substring(0, cursor);
    final isInternational = text.trimLeft().startsWith('+');
    final digits = _digitsOnly(text);

    if (!isInternational) {
      final formatted = _formatBrazilian(
        digits.substring(0, digits.length.clamp(0, 11).toInt()),
      );
      final digitsBeforeCursor = _digitsOnly(typedPrefix).length
          .clamp(0, 11)
          .toInt();
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(
          offset: _offsetAfterDigits(formatted, digitsBeforeCursor),
        ),
      );
    }

    if (digits.startsWith('55')) {
      final nationalNumber = digits.substring(
        2,
        digits.length.clamp(2, 13).toInt(),
      );
      final formatted = nationalNumber.isEmpty
          ? '+55'
          : '+55 ${_formatBrazilian(nationalNumber)}';
      final digitsBeforeCursor = _digitsOnly(typedPrefix).length;
      final nationalDigitsBeforeCursor = (digitsBeforeCursor - 2)
          .clamp(0, nationalNumber.length)
          .toInt();
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(
          offset: nationalDigitsBeforeCursor == 0
              ? formatted.length.clamp(0, 4).toInt()
              : _offsetAfterDigits(formatted, nationalDigitsBeforeCursor + 2),
        ),
      );
    }

    final sanitized = _sanitizeInternational(text);
    final sanitizedPrefix = _sanitizeInternational(typedPrefix);
    return TextEditingValue(
      text: sanitized,
      selection: TextSelection.collapsed(
        offset: sanitizedPrefix.length.clamp(0, sanitized.length).toInt(),
      ),
    );
  }

  static String formatPhoneForInput(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    final selection = TextSelection.collapsed(offset: trimmed.length);
    return const PhoneNumberInputFormatter()
        .formatEditUpdate(
          const TextEditingValue(),
          TextEditingValue(text: trimmed, selection: selection),
        )
        .text;
  }

  static String _digitsOnly(String value) =>
      value.replaceAll(RegExp(r'[^0-9]'), '');

  static String _formatBrazilian(String input) {
    final digits = input.substring(0, input.length.clamp(0, 11).toInt());
    if (digits.length <= 2) return digits;

    final areaCode = digits.substring(0, 2);
    final local = digits.substring(2);
    if (local.isEmpty) return '($areaCode)';

    final mobile = local.startsWith('9') || local.length > 8;
    final firstPartLength = mobile ? 5 : 4;
    if (local.length <= firstPartLength) return '($areaCode) $local';

    return '($areaCode) ${local.substring(0, firstPartLength)}-'
        '${local.substring(firstPartLength)}';
  }

  static String _sanitizeInternational(String value) {
    final trimmed = value.trimLeft();
    final hasLeadingPlus = trimmed.startsWith('+');
    final result = StringBuffer();
    var digits = 0;
    var previousWasSeparator = false;
    if (hasLeadingPlus) result.write('+');

    for (final character
        in trimmed.substring(hasLeadingPlus ? 1 : 0).split('')) {
      if (RegExp(r'[0-9]').hasMatch(character)) {
        if (digits == 15) continue;
        result.write(character);
        digits++;
        previousWasSeparator = false;
      } else if (' ()-'.contains(character) &&
          result.isNotEmpty &&
          !previousWasSeparator) {
        result.write(character);
        previousWasSeparator = true;
      }
    }
    return result.toString();
  }

  static int _offsetAfterDigits(String value, int digitCount) {
    if (digitCount <= 0) return value.startsWith('+') ? 1 : 0;
    var count = 0;
    for (var index = 0; index < value.length; index++) {
      if (!RegExp(r'[0-9]').hasMatch(value[index])) continue;
      count++;
      if (count == digitCount) return index + 1;
    }
    return value.length;
  }
}
