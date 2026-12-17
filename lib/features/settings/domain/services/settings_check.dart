/// The fields of «الإعدادات» a check can mark.
abstract final class SettingsField {
  static const nameAr = 'nameAr';
  static const nameEn = 'nameEn';
  static const current = 'current';
  static const email = 'email';
  static const next = 'next';
  static const confirm = 'confirm';
}

/// Why a field fails.
abstract final class SettingsGap {
  static const required = 'required';
  static const length = 'length';
  static const invalid = 'invalid';
  static const taken = 'taken';

  /// The confirmation is not the new password.
  static const mismatch = 'mismatch';

  /// The server refused the current password.
  static const wrong = 'wrong';
}

/// What keeps the clinic's name from saving (R35): both are required and
/// whitespace is empty (R53). Field → code, empty when it saves.
Map<String, String> nameGaps(String ar, String en) => {
  if (ar.trim().isEmpty) SettingsField.nameAr: SettingsGap.required,
  if (en.trim().isEmpty) SettingsField.nameEn: SettingsGap.required,
};

/// `PUT /account/password` accepts new passwords of 8 to 72 characters.
Map<String, String> passwordGaps({
  required String current,
  required String next,
  required String confirm,
}) => {
  if (current.isEmpty) SettingsField.current: SettingsGap.required,
  if (next.isEmpty)
    SettingsField.next: SettingsGap.required
  else if (next.runes.length < 8 || next.runes.length > 72)
    SettingsField.next: SettingsGap.length,
  if (confirm.isEmpty)
    SettingsField.confirm: SettingsGap.required
  else if (next.isNotEmpty && confirm != next)
    SettingsField.confirm: SettingsGap.mismatch,
};
