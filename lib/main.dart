import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/auth_service.dart';
import 'services/leitura_service.dart';
import 'services/meta_service.dart';
import 'utils/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';


// Inicializa a aplicação configurando a injeção de dependências e os provedores de estado globais
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => LeituraService()),
        ChangeNotifierProvider(create: (_) => MetaService()),
      ],
      child: const AppLeitura(),
    ),
  );
}

// Configura o tema visual do aplicativo e define a tela inicial com base no fluxo de autenticação
class AppLeitura extends StatelessWidget {
  const AppLeitura({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Registro de Leituras',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const AuthWrapper(),
    );
  }
}

// Widget responsável por analisar se o usuário deve ver o onboarding, fazer login ou ir direto para a tela principal
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _checkingOnboarding = true;
  bool _onboardingDone = true;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  // Verifica no armazenamento persistente se o usuário já visualizou e concluiu a tela de onboarding
  Future<void> _checkOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    final done = prefs.getBool('onboarding_done') ?? false;
    if (mounted) {
      setState(() {
        _onboardingDone = done;
        _checkingOnboarding = false;
      });
    }
  }

  // Atualiza o estado da tela assim que o onboarding for concluído
  void _onOnboardingConcluido() {
    setState(() => _onboardingDone = true);
  }

  @override
  Widget build(BuildContext context) {
    // Exibe um indicador de progresso enquanto carrega as preferências de onboarding do dispositivo
    if (_checkingOnboarding) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Direciona o usuário para a apresentação inicial do aplicativo caso seja seu primeiro acesso
    if (!_onboardingDone) {
      return OnboardingScreen(onConcluido: _onOnboardingConcluido);
    }

    final authService = Provider.of<AuthService>(context);

    // Redireciona para a tela inicial se o usuário estiver autenticado, caso contrário, exibe a tela de login
    if (authService.isAuth) {
      return const HomeScreen();
    } else {
      return const LoginScreen();
    }
  }
}
