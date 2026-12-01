import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

void main() {
  runApp(const MyApp());
}

class DemoUser {
  const DemoUser({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    required this.initials,
  });

  final String name;
  final String email;
  final String password;
  final String role;
  final String initials;
}

class AuthController extends ChangeNotifier {
  static const Map<String, DemoUser> users = {
    'ana@demo.com': DemoUser(
      name: 'Ana Martínez',
      email: 'ana@demo.com',
      password: 'ana123',
      role: 'Diseñadora',
      initials: 'AM',
    ),
    'carlos@demo.com': DemoUser(
      name: 'Carlos Gómez',
      email: 'carlos@demo.com',
      password: 'carlos123',
      role: 'Desarrollador',
      initials: 'CG',
    ),
    'maria@demo.com': DemoUser(
      name: 'María Rodríguez',
      email: 'maria@demo.com',
      password: 'maria123',
      role: 'Administradora',
      initials: 'MR',
    ),
  };

  DemoUser? currentUser;

  bool signIn(String email, String password) {
    final user = users[email.trim().toLowerCase()];
    if (user == null || user.password != password) {
      return false;
    }

    currentUser = user;
    notifyListeners();
    return true;
  }

  void signOut() {
    currentUser = null;
    notifyListeners();
  }
}

class FormController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool validate() => formKey.currentState?.validate() ?? false;

  void dispose() {
    emailController.dispose();
    passwordController.dispose();
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthController _authController;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authController = AuthController();
    _router = GoRouter(
      initialLocation: '/login',
      refreshListenable: _authController,
      redirect: (context, state) {
        final isLoggedIn = _authController.currentUser != null;
        final isOnLogin = state.matchedLocation == '/login';

        if (!isLoggedIn && !isOnLogin) return '/login';
        if (isLoggedIn && isOnLogin) return '/dashboard';
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) =>
              LoginPage(authController: _authController),
        ),
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => DashboardPage(
            authController: _authController,
            user: _authController.currentUser!,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Nexa | Mi espacio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5965E9),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F7FC),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7F8FC),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE9EAF2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF5965E9), width: 1.5),
          ),
        ),
      ),
      routerConfig: _router,
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.authController});

  final AuthController authController;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formController = FormController();
  bool _showPassword = false;
  bool _invalidCredentials = false;

  @override
  void dispose() {
    _formController.dispose();
    super.dispose();
  }

  void _signIn() {
    FocusScope.of(context).unfocus();
    if (!_formController.validate()) return;

    final authenticated = widget.authController.signIn(
      _formController.emailController.text,
      _formController.passwordController.text,
    );
    setState(() => _invalidCredentials = !authenticated);
    if (authenticated) context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF0F1FF), Color(0xFFF8F9FD), Color(0xFFEFF8F8)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 740;
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF333B73)
                                .withValues(alpha: .1),
                            blurRadius: 45,
                            offset: const Offset(0, 20),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: isWide
                          ? Row(
                              children: [
                                const Expanded(child: _WelcomePanel()),
                                Expanded(child: _buildLoginForm()),
                              ],
                            )
                          : Column(
                              children: [
                                const _CompactWelcome(),
                                _buildLoginForm(),
                              ],
                            ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 38, 32, 34),
      child: Form(
        key: _formController.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Inicia sesión',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: const Color(0xFF20233A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ingresa tus datos para continuar a tu espacio.',
              style: TextStyle(color: Color(0xFF777B91), height: 1.5),
            ),
            const SizedBox(height: 27),
            const _FieldLabel('Correo electrónico'),
            const SizedBox(height: 9),
            TextFormField(
              key: const Key('emailField'),
              controller: _formController.emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              decoration: const InputDecoration(
                hintText: 'nombre@correo.com',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return 'Ingresa tu correo electrónico';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return 'Ingresa un correo electrónico válido';
                }
                return null;
              },
              onChanged: (_) {
                if (_invalidCredentials) {
                  setState(() => _invalidCredentials = false);
                }
              },
            ),
            const SizedBox(height: 19),
            const _FieldLabel('Contraseña'),
            const SizedBox(height: 9),
            TextFormField(
              key: const Key('passwordField'),
              controller: _formController.passwordController,
              obscureText: !_showPassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => _signIn(),
              decoration: InputDecoration(
                hintText: 'Escribe tu contraseña',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  tooltip: _showPassword
                      ? 'Ocultar contraseña'
                      : 'Mostrar contraseña',
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              validator: (value) => (value == null || value.isEmpty)
                  ? 'Ingresa tu contraseña'
                  : null,
              onChanged: (_) {
                if (_invalidCredentials) {
                  setState(() => _invalidCredentials = false);
                }
              },
            ),
            if (_invalidCredentials) ...[
              const SizedBox(height: 14),
              Container(
                key: const Key('credentialsError'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: Color(0xFFCE4545),
                      size: 19,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'El correo o la contraseña no son correctos.',
                        style: TextStyle(
                          color: Color(0xFFB63D3D),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton.icon(
                onPressed: _signIn,
                icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                label: const Text(
                  'Ingresar al panel',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF5965E9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 23),
            const _DemoCredentials(),
          ],
        ),
      ),
    );
  }
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 610),
      padding: const EdgeInsets.all(42),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5965E9), Color(0xFF3945BC)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Brand(isLight: true),
          const SizedBox(height: 65),
          Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(42),
              border: Border.all(color: Colors.white.withValues(alpha: .2)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.dashboard_customize_rounded,
                  size: 106,
                  color: Colors.white.withValues(alpha: .95),
                ),
                Positioned(
                  right: 24,
                  top: 24,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFC96A),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFF604B1F),
                      size: 19,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 37),
          Text(
            'Todo lo que necesitas,\nen un solo lugar.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Organiza tu día, revisa tus proyectos y mantén el ritmo desde tu panel personal.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: .78),
              height: 1.6,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 40),
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: Color(0xFFFFD37F),
                size: 19,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Un espacio seguro para tus proyectos',
                  style: TextStyle(color: Colors.white.withValues(alpha: .85)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompactWelcome extends StatelessWidget {
  const _CompactWelcome();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 27, 28, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF5965E9), Color(0xFF3945BC)],
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Brand(isLight: true),
          SizedBox(height: 23),
          Text(
            'Tu espacio para\nhacer grandes cosas.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              height: 1.25,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.isLight});

  final bool isLight;

  @override
  Widget build(BuildContext context) {
    final textColor = isLight ? Colors.white : const Color(0xFF242744);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: isLight
                ? Colors.white.withValues(alpha: .17)
                : const Color(0xFF5965E9),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            Icons.bubble_chart_rounded,
            color: Colors.white,
            size: 25,
          ),
        ),
        const SizedBox(width: 11),
        Text(
          'nexa',
          style: TextStyle(
            fontSize: 23,
            color: textColor,
            letterSpacing: -.7,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF353951),
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
    );
  }
}

class _DemoCredentials extends StatelessWidget {
  const _DemoCredentials();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 17,
                color: Color(0xFF5965E9),
              ),
              SizedBox(width: 7),
              Text(
                'Usuarios de prueba',
                style: TextStyle(
                  color: Color(0xFF373D83),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'ana@demo.com / ana123\n'
            'carlos@demo.com / carlos123\n'
            'maria@demo.com / maria123',
            style: TextStyle(
              color: Color(0xFF686D91),
              height: 1.6,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.authController,
    required this.user,
  });

  final AuthController authController;
  final DemoUser user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const _Brand(isLight: false),
                      const Spacer(),
                      OutlinedButton.icon(
                        onPressed: authController.signOut,
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: const Text('Cerrar sesión'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF535A78),
                          side: const BorderSide(color: Color(0xFFE2E4EF)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 34),
                  _DashboardHero(user: user),
                  const SizedBox(height: 25),
                  Text(
                    'Tu resumen',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: const Color(0xFF252841),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 700 ? 3 : 1;
                      final itemWidth =
                          (constraints.maxWidth - (columns - 1) * 14) / columns;
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          SizedBox(
                            width: itemWidth,
                            child: const _SummaryCard(
                              icon: Icons.folder_open_rounded,
                              label: 'Proyectos activos',
                              value: '04',
                              tint: Color(0xFFECEEFF),
                              iconColor: Color(0xFF5965E9),
                            ),
                          ),
                          SizedBox(
                            width: itemWidth,
                            child: const _SummaryCard(
                              icon: Icons.check_circle_outline_rounded,
                              label: 'Tareas completadas',
                              value: '18',
                              tint: Color(0xFFE6F7F1),
                              iconColor: Color(0xFF23A67A),
                            ),
                          ),
                          SizedBox(
                            width: itemWidth,
                            child: const _SummaryCard(
                              icon: Icons.local_fire_department_outlined,
                              label: 'Días de actividad',
                              value: '07',
                              tint: Color(0xFFFFF1E5),
                              iconColor: Color(0xFFE88938),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 23),
                  const _NextStepCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero({required this.user});

  final DemoUser user;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5965E9), Color(0xFF4753CF)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 570;
          final greeting = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hola, ${user.name.split(' ').first} 👋',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'Qué bueno verte de nuevo. Aquí tienes tu espacio de trabajo.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .8),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  '${user.role}  ·  ${user.email}',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          );
          final avatar = Container(
            width: 98,
            height: 98,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: .38),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                user.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          );
          return isWide
              ? Row(
                  children: [
                    Expanded(child: greeting),
                    const SizedBox(width: 20),
                    avatar,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [avatar, const SizedBox(height: 22), greeting],
                );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFEDEEF4)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 21,
                    color: Color(0xFF292C45),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF7C8095),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NextStepCard extends StatelessWidget {
  const _NextStepCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF8F5),
        borderRadius: BorderRadius.circular(19),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.tips_and_updates_outlined, color: Color(0xFF249572)),
          SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Un buen comienzo',
                  style: TextStyle(
                    color: Color(0xFF276D5A),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Revisa tus proyectos y elige una tarea para avanzar hoy.',
                  style: TextStyle(color: Color(0xFF5F8178), height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
