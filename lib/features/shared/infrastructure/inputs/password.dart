import 'package:formz/formz.dart';

// Define input validation errors
enum PasswordError { empty, length, uppercase, lowercase, number, specialChar }

// Extend FormzInput and provide the input type and error type.
class Password extends FormzInput<String, PasswordError> {
  // Call super.pure to represent an unmodified form input.
  const Password.pure() : super.pure('');

  // Call super.dirty to represent a modified form input.
  const Password.dirty(String value) : super.dirty(value);

  String? get errorMessage {
    if (isValid || isPure) return null;

    switch (displayError) {
      case PasswordError.empty:
        return 'El campo es requerido';
      case PasswordError.length:
        return 'Mínimo 6 caracteres';
      case PasswordError.uppercase:
        return 'Debe incluir al menos una letra mayúscula';
      case PasswordError.lowercase:
        return 'Debe incluir al menos una letra minúscula';
      case PasswordError.number:
        return 'Debe incluir al menos un número';
      case PasswordError.specialChar:
        return 'Debe incluir al menos un carácter especial (ej. !, @, #, \$)';
      case null:
        return null;
    }
  }

  // Override validator to handle validating a given input value.
  @override
  PasswordError? validator(String value) {
    if (value.isEmpty || value.trim().isEmpty) return PasswordError.empty;
    if (value.length < 6) return PasswordError.length;
    if (!RegExp(r'[A-Z]').hasMatch(value)) return PasswordError.uppercase;
    if (!RegExp(r'[a-z]').hasMatch(value)) return PasswordError.lowercase;
    if (!RegExp(r'\d').hasMatch(value)) return PasswordError.number;
    if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(value)) {
      return PasswordError.specialChar;
    }

    return null;
  }
}