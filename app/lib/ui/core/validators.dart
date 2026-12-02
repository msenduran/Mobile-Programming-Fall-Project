import '../../l10n/app_localizations.dart';

/// Validator for a text field that must not be empty or only spaces.
String? requiredField(String? value, AppLocalizations l10n) =>
    (value == null || value.trim().isEmpty) ? l10n.fieldRequired : null;
