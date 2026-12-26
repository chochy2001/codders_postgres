# codders_postgres

Proyecto de Bases de Datos, con implementacion en postgreSQL

## Configuracion de la base de datos

La conexion no esta en el codigo: se entrega al compilar o ejecutar con
`--dart-define`. Sin ella la app muestra un aviso que nombra las variables
que faltan y no intenta conectarse.

```
flutter run \
  --dart-define=DB_HOST=<servidor> \
  --dart-define=DB_NAME=<base> \
  --dart-define=DB_USER=<usuario> \
  --dart-define=DB_PASSWORD=<clave>
```

`DB_PORT` es opcional (por defecto 5432). Nunca guardes estos valores en el
repositorio.

Los valores de `--dart-define` quedan dentro del programa compilado: quien tenga
el binario puede leerlos. Usa un usuario de base de datos con permisos minimos y
no distribuyas compilaciones que lleven su clave.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
