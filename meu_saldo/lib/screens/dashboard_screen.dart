import 'package:flutter/material.dart';

import '../services/cotacao_service.dart';
import '../services/movimentacoes_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_bottom_nav.dart';

/// Gasto por categoria (dados fixos por enquanto, como no protótipo).
class Gasto {
  const Gasto(this.emoji, this.categoria, this.valor, this.limite);
  final String emoji;
  final String categoria;
  final double valor;
  final double limite;
}

const _gastos = [
  Gasto('🍔', 'Alimentação', 450, 900),
  Gasto('🏠', 'Casa', 900, 1200),
  Gasto('🚗', 'Transporte', 300, 900),
  Gasto('🎮', 'Lazer', 200, 750),
  Gasto('💊', 'Saúde', 200, 750),
];

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const double _entradasBase = 3800;
  static const double _saidasBase = 2050;

  double? _cotacaoDolar;
  bool _carregandoCotacao = true;

  @override
  void initState() {
    super.initState();
    _carregarCotacaoDolar();
  }

  Future<void> _carregarCotacaoDolar() async {
    try {
      final valor = await CotacaoService.buscarCotacaoDolar();
      if (!mounted) return;
      setState(() {
        _cotacaoDolar = valor;
        _carregandoCotacao = false;
      });
    } catch (_) {
      // Sem internet ou API fora do ar: a tela continua funcionando normal,
      // só sem mostrar a cotação.
      if (!mounted) return;
      setState(() => _carregandoCotacao = false);
    }
  }

  void _emBreve() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Em breve!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MovimentacoesStore.instance,
      builder: (context, _) {
        final entradas =
            _entradasBase + MovimentacoesStore.instance.entradasAdicionadas;
        final saidas =
            _saidasBase + MovimentacoesStore.instance.saidasAdicionadas;
        final gastosAdicionados =
            MovimentacoesStore.instance.gastosAdicionadosPorCategoria;

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                _cabecalho(),
                const SizedBox(height: 16),
                _cardSaldo(entradas, saidas),
                const SizedBox(height: 12),
                _cardCotacao(),
                const SizedBox(height: 16),
                const Text(
                  'Gastos do mês',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const Text(
                  'Gastos por categoria',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 12),
                for (final g in _gastos)
                  _linhaGasto(g, gastosAdicionados[g.categoria] ?? 0),
                const SizedBox(height: 4),
                Center(
                  child: TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/historico'),
                    child: const Text(
                      'Ver histórico completo',
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/movimentacao'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    side: BorderSide.none,
                  ),
                  child: const Text('+ Adicionar movimentação'),
                ),
              ),
              const AppBottomNav(currentIndex: 0),
            ],
          ),
        );
      },
    );
  }

  Widget _cabecalho() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Olá, Alexia! 👋',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              Text(
                'Aqui está um resumo das suas finanças.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ],
          ),
        ),
        Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF2F2F2),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: _emBreve,
          ),
        ),
      ],
    );
  }

  Widget _cardSaldo(double entradas, double saidas) {
    final saldo = entradas - saidas;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          const Text('Saldo disponível',
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            formatarReal(saldo),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _resumo(Icons.arrow_upward, AppColors.income, 'Entradas',
                  entradas),
              Container(width: 1, height: 28, color: Colors.white24),
              _resumo(Icons.arrow_downward, AppColors.expense, 'Saídas',
                  saidas),
            ],
          ),
        ],
      ),
    );
  }

  /// Cotação do dólar buscada numa API externa (frankfurter.app).
  Widget _cardCotacao() {
    if (_carregandoCotacao) {
      return const Row(
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 8),
          Text(
            'Buscando cotação do dólar...',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      );
    }

    if (_cotacaoDolar == null) {
      // API fora do ar ou sem internet: não quebra a tela, só não mostra nada.
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Text('💵', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('Dólar hoje',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          Text(
            formatarReal(_cotacaoDolar!),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _resumo(IconData icone, Color cor, String titulo, double valor) {
    return Row(
      children: [
        Icon(icone, color: cor, size: 16),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo,
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
            Text(
              formatarReal(valor),
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ],
    );
  }

  Widget _linhaGasto(Gasto g, double extra) {
    final valor = g.valor + extra;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Text(g.emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Expanded(child: Text(g.categoria)),
              Text(
                formatarReal(valor, centavos: false),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (valor / g.limite).clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: AppColors.track,
              color: valor > g.limite ? AppColors.expense : AppColors.bar,
            ),
          ),
        ],
      ),
    );
  }
}
