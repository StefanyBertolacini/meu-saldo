import 'package:flutter/material.dart';

/// Menu inferior usado nas 4 telas principais (abas):
/// Início (Dashboard), Relatórios (Orçamento), Adicionar (Nova movimentação)
/// e Perfil.
///
/// [currentIndex] é a aba em que a tela atual está (0 a 3). Tocar na aba em
/// que já se está não faz nada; tocar em "Adicionar" empilha a tela de nova
/// movimentação (dá pra voltar); as outras trocam de aba substituindo a tela
/// atual, pra não empilhar o Dashboard/Relatórios/Perfil um em cima do outro.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  static const _rotas = ['/dashboard', '/orcamento', '/movimentacao', '/perfil'];

  void _onTap(BuildContext context, int index) {
    if (index == currentIndex) return;
    if (index == 2) {
      // Adicionar: empilha por cima, o usuário volta pra aba de onde saiu.
      Navigator.pushNamed(context, _rotas[2]);
    } else {
      Navigator.pushReplacementNamed(context, _rotas[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      backgroundColor: Colors.white,
      height: 64,
      onDestinationSelected: (i) => _onTap(context, i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Início'),
        NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Relatórios'),
        NavigationDestination(
            icon: Icon(Icons.add_circle_outline), label: 'Adicionar'),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'Perfil'),
      ],
    );
  }
}
