/// Form field validators for HealthMate numeric inputs.
class Validators {
  /// Validates that [value] is a non-negative whole integer (0 or greater).
  ///
  /// Rejects empty values, decimals, letters, and negative numbers.
  static String? validateNonNegativeInt(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $fieldName';
    }

    final trimmed = value.trim();
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Please enter a valid whole number for $fieldName';
    }

    if (parsed < 0) {
      // Capitalise the first letter so the message reads as a sentence.
      final label = fieldName[0].toUpperCase() + fieldName.substring(1);
      return '$label cannot be negative';
    }

    return null;
  }
}
