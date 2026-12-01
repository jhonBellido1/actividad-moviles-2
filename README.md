# app_form

Aplicación Flutter de práctica para formularios, validación de inicio de sesión y navegación con `go_router`.

## Ejecutar

```bash
flutter pub get
flutter run
```

La app inicia en `/login`. El formulario valida el formato del correo y que la contraseña no esté vacía; luego comprueba las credenciales contra el mapa de usuarios de demostración. Si son correctas, abre `/dashboard`. Las rutas redirigen al login cuando no hay una sesión activa y el botón **Cerrar sesión** termina la sesión.

## Usuarios de prueba

| Correo | Contraseña | Nombre |
| --- | --- | --- |
| `ana@demo.com` | `ana123` | Ana Martínez |
| `carlos@demo.com` | `carlos123` | Carlos Gómez |
| `maria@demo.com` | `maria123` | María Rodríguez |

Las credenciales y la sesión se guardan únicamente en memoria para esta actividad; no es un sistema de autenticación para producción.

## Pruebas

```bash
flutter test
```
