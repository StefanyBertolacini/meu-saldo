import 'package:flutter/material.dart';

import 'screens/cadastro_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/historico_screen.dart';
import 'screens/login_screen.dart';
import 'screens/movimentacao_screen.dart';
import 'screens/orcamento_screen.dart';
import 'screens/perfil_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MeuSaldoApp());
}

class MeuSaldoApp extends StatelessWidget {
  const MeuSaldoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meu Saldo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: '/',
      routes: {
        '/': (_) => const LoginScreen(),
        '/cadastro': (_) => const CadastroScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        '/movimentacao': (_) => const MovimentacaoScreen(),
        '/historico': (_) => const HistoricoScreen(),
        '/orcamento': (_) => const OrcamentoScreen(),
        '/perfil': (_) => const PerfilScreen(),
      },
    );
  }
}
