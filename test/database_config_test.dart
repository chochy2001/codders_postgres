import 'dart:io';

import 'package:codders_postgres/database_config.dart';
import 'package:codders_postgres/main.dart' as app;
import 'package:codders_postgres/postgres_connection.dart';
import 'package:codders_postgres/screens/screens.dart';
import 'package:codders_postgres/widgets/eliminar_categoria.dart';
import 'package:codders_postgres/widgets/eliminar_empleado.dart';
import 'package:codders_postgres/widgets/eliminar_telefono.dart';
import 'package:codders_postgres/widgets/login_categoria.dart';
import 'package:codders_postgres/widgets/login_telefono.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records every socket the app tries to open and refuses it, so these tests
/// never reach a real server.
class RecordingSockets extends IOOverrides {
  final List<String> attempts = <String>[];

  @override
  Future<Socket> socketConnect(
    host,
    int port, {
    sourceAddress,
    int sourcePort = 0,
    Duration? timeout,
  }) {
    attempts.add('$host:$port');
    return Future<Socket>.error(const SocketException('blocked by the test'));
  }
}

// Run without any --dart-define: a build that was given no settings must not
// know which server to call. A connection written back into the source shows
// up as a socket attempt.
void main() {
  late RecordingSockets sockets;

  setUp(() {
    sockets = RecordingSockets();
    IOOverrides.global = sockets;
  });

  tearDown(() {
    IOOverrides.global = null;
  });

  // Stays first: the shared connection can only be opened once per process.
  test('the shared connection opens no socket', () async {
    await PostgresConnection().connect();
    await PostgresConnection().selectAllArticles();

    expect(sockets.attempts, isEmpty);
  });

  const screens = <String, Widget>{
    'EmployeeLogin': EmployeeLogin(),
    'LoginCategoria': LoginCategoria(),
    'LoginTelefono': LoginTelefono(),
    'EliminarEmpleado': EliminarEmpleado(),
    'EliminarCategoria': EliminarCategoria(),
    'EliminarTelefono': EliminarTelefono(),
  };

  for (final screen in screens.entries) {
    testWidgets('${screen.key} opens no socket', (tester) async {
      await tester.pumpWidget(MaterialApp(home: screen.value));

      expect(sockets.attempts, isEmpty);
      expect('${tester.takeException()}', contains('DB_PASSWORD'));
    });
  }

  const complete = DatabaseConfig(
    host: 'db.example.test',
    port: 6543,
    name: 'shop',
    username: 'app_user',
    password: 'not-a-real-password',
  );

  test('the build without --dart-define has no database settings', () {
    // Nothing is baked into the source: with no defines every value is empty.
    expect(DatabaseConfig.environment.missing, [
      'DB_HOST',
      'DB_NAME',
      'DB_USER',
      'DB_PASSWORD',
    ]);
    expect(
      DatabaseConfig.environment.validate,
      throwsA(isA<DatabaseConfigException>()),
    );
    expect(
      DatabaseConfig.environment.createConnection,
      throwsA(isA<DatabaseConfigException>()),
    );
  });

  test('a missing value fails with a message naming it, not its value', () {
    const partial = DatabaseConfig(
      host: 'db.example.test',
      port: 5432,
      name: 'shop',
      username: 'app_user',
      password: '',
    );
    expect(
      partial.validate,
      throwsA(
        isA<DatabaseConfigException>()
            .having((e) => e.missing, 'missing', ['DB_PASSWORD'])
            .having((e) => e.message, 'message', contains('DB_PASSWORD'))
            .having((e) => e.message, 'message', contains('--dart-define'))
            .having(
              (e) => e.message,
              'message',
              isNot(contains('db.example.test')),
            ),
      ),
    );
  });

  test('a complete configuration builds a TLS connection from its values', () {
    final connection = complete.createConnection();
    expect(connection.host, 'db.example.test');
    expect(connection.port, 6543);
    expect(connection.databaseName, 'shop');
    expect(connection.username, 'app_user');
    expect(connection.password, 'not-a-real-password');
    expect(connection.useSSL, isTrue);
  });

  testWidgets('main() says what to pass instead of starting the app', (
    tester,
  ) async {
    app.main();
    await tester.pump();

    final shown = tester.widget<Text>(
      find.byKey(const Key('missing-config-message')),
    );
    expect(shown.data, contains('DB_HOST'));
    expect(shown.data, contains('--dart-define'));
    expect(sockets.attempts, isEmpty);
  });
}
