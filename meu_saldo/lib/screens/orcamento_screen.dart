import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_bottom_nav.dart';

class _Categoria {
  _Categoria(this.emoji, this.nome, this.gasto, this.limite);
  final String emoji;
  final String nome;
  final double gasto;
  double limite;
}

class OrcamentoScreen extends StatefulWidget {
  const OrcamentoScreen({super.key});

  @override
  State<OrcamentoScreen> createState() => _OrcamentoScreenState();
}

class _OrcamentoScreenState extends State<OrcamentoScreen> {
  final _categorias = [
    _Categoria('🍔', 'Alimentação', 450, 900),
    _Categoria('🏠', 'Casa', 900, 1200),
    _Categoria('🚗', 'Transporte', 300, 900),
    _Categoria('🎮', 'Lazer', 200, 750),
    _Categoria('💊', 'Saúde', 200, 750),
  ];

  double get _totalGasto =>
      _categorias.fold(0, (soma, c) => soma + c.gasto);
  double get _totalLimite =>
      _categorias.fold(0, (soma, c) => soma + c.limite);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Text(
              'Orçamento',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const Text(
              'Defina limites por categoria e acompanhe o quanto já usou.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: 16),
            _cardResumo(),
            const SizedBox(height: 24),
            const Text(
              'Categorias',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            for (final c in _categorias) _cardCategoria(c),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
    );
  }

  Widget _cardResumo() {
    final usado = _totalLimite == 0 ? 0.0 : (_totalGasto / _totalLimite);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          const Text('Orçamento total',
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            '${formatarReal(_totalGasto)} de ${formatarReal(_totalLimite)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: usado.clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: Colors.white24,
              color: usado > 1 ? AppColors.expense : AppColors.income,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardCategoria(_Categoria c) {
    final usado = c.limite == 0 ? 0.0 : (c.gasto / c.limite);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(c.emoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(c.nome,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              Text(
                '${formatarReal(c.gasto, centavos: false)} / ${formatarReal(c.limite, centavos: false)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: usado.clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: AppColors.track,
              color: usado > 1 ? AppColors.expense : AppColors.bar,
            ),
          ),
          Slider(
            value: c.limite,
            min: 100,
            max: 3000,
            divisions: 29,
            label: formatarReal(c.limite, centavos: false),
            activeColor: AppColors.primary,
            onChanged: (v) => setState(() => c.limite = v),
          ),
        ],
      ),
    );
  }
}
