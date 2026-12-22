// Input validation rules used by all forms.
class Validators {
  static String? required(String? v, String fieldName) {
    if (v == null || v.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final pattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
    if (!pattern.hasMatch(v.trim())) return 'Enter a valid email address';
    return null;
  }

  // For optional email fields: empty is fine, but if typed it must be valid.
  static String? optionalEmail(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    return email(v);
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'Please confirm your password';
    if (v != original) return 'Passwords do not match';
    return null;
  }

  // Proof link is optional, but if typed it must be a web link.
  static String? optionalUrl(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final u = Uri.tryParse(v.trim());
    if (u == null || !(u.scheme == 'http' || u.scheme == 'https') || u.host.isEmpty) {
      return 'Enter a valid link starting with http:// or https://';
    }
    return null;
  }
}
