class AuthResult {
  final bool isOk;
  final String? message;

  const AuthResult._(this.isOk, this.message);

  factory AuthResult.ok() => const AuthResult._(true, null);

  factory AuthResult.error(String message) => AuthResult._(false, message);
}
