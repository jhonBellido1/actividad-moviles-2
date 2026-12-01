import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_form/main.dart';

void main() {
  testWidgets('el formulario valida los campos obligatorios', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.ensureVisible(find.text('Ingresar al panel'));
    await tester.tap(find.text('Ingresar al panel'));
    await tester.pumpAndSettle();

    expect(find.text('Ingresa tu correo electrónico'), findsOneWidget);
    expect(find.text('Ingresa tu contraseña'), findsOneWidget);
  });

  testWidgets('credenciales incorrectas muestran un mensaje', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byKey(const Key('emailField')), 'ana@demo.com');
    await tester.enterText(
      find.byKey(const Key('passwordField')),
      'incorrecta',
    );
    await tester.ensureVisible(find.text('Ingresar al panel'));
    await tester.tap(find.text('Ingresar al panel'));
    await tester.pumpAndSettle();

    expect(
      find.text('El correo o la contraseña no son correctos.'),
      findsOneWidget,
    );
    expect(find.text('Inicia sesión'), findsOneWidget);
  });

  testWidgets('inicia sesión y cierra sesión desde el dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byKey(const Key('emailField')), 'ana@demo.com');
    await tester.enterText(find.byKey(const Key('passwordField')), 'ana123');
    await tester.ensureVisible(find.text('Ingresar al panel'));
    await tester.tap(find.text('Ingresar al panel'));
    await tester.pumpAndSettle();

    expect(find.text('Hola, Ana 👋'), findsOneWidget);
    expect(find.text('Diseñadora  ·  ana@demo.com'), findsOneWidget);

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Inicia sesión'), findsOneWidget);
  });
}
