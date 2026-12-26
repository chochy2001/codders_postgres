import 'package:postgres/postgres.dart';

/// Thrown when the database connection settings were not supplied at build
/// time. The message names the missing variables, never their values.
class DatabaseConfigException implements Exception {
  DatabaseConfigException(this.missing);

  final List<String> missing;

  String get message =>
      'Missing database configuration: ${missing.join(', ')}. '
      'Pass each one with --dart-define, for example '
      '--dart-define=DB_HOST=... --dart-define=DB_NAME=... '
      '--dart-define=DB_USER=... --dart-define=DB_PASSWORD=... '
      '(DB_PORT is optional and defaults to 5432).';

  @override
  String toString() => 'DatabaseConfigException: $message';
}

/// Connection settings for the PostgreSQL server. Nothing is stored in the
/// source: every value comes from `--dart-define` at build or run time.
class DatabaseConfig {
  const DatabaseConfig({
    required this.host,
    required this.port,
    required this.name,
    required this.username,
    required this.password,
  });

  static const DatabaseConfig environment = DatabaseConfig(
    host: String.fromEnvironment('DB_HOST'),
    port: int.fromEnvironment('DB_PORT', defaultValue: 5432),
    name: String.fromEnvironment('DB_NAME'),
    username: String.fromEnvironment('DB_USER'),
    password: String.fromEnvironment('DB_PASSWORD'),
  );

  final String host;
  final int port;
  final String name;
  final String username;
  final String password;

  /// Names of the variables that are empty.
  List<String> get missing => [
        if (host.isEmpty) 'DB_HOST',
        if (name.isEmpty) 'DB_NAME',
        if (username.isEmpty) 'DB_USER',
        if (password.isEmpty) 'DB_PASSWORD',
      ];

  /// Throws [DatabaseConfigException] if any required value is missing.
  void validate() {
    final absent = missing;
    if (absent.isNotEmpty) {
      throw DatabaseConfigException(absent);
    }
  }

  /// Builds a TLS connection from these settings. Validates first, so an
  /// incomplete configuration fails with a clear message instead of trying to
  /// connect with empty credentials.
  PostgreSQLConnection createConnection() {
    validate();
    return PostgreSQLConnection(
      host,
      port,
      name,
      username: username,
      password: password,
      timeoutInSeconds: 300,
      queryTimeoutInSeconds: 300,
      allowClearTextPassword: false,
      useSSL: true,
    );
  }
}
