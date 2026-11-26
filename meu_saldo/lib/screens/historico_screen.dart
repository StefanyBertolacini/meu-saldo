import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';

enum _Tipo { receita, despesa }

class _Movimentacao {
  const _Movimentacao(this.emoji, this.nome, this.categoria, this.data,
      this.valor, this.tipo);
  final String emoji;
  final String nome;
  final String categoria;
  final String data;
  final double valor;
  final _Tipo tipo;
}

const _movimentacoes = [
  _Movimentacao('🔴', 'Supermercado', 'Alimentação', '15/09/2026', 150,
      _Tipo.despesa),
  _Movimentacao(
      '🔴', 'Uber', 'Transporte', '14/09/2026', 32, _Tipo.despesa),
  _Movimentacao(
      '🟢', 'Salário', 'Receita', '05/09/2026', 4500, _Tipo.receita),
  _Movimentacao(
      '🔴', 'Netflix', 'Lazer', '03/09/2026', 39.90, _Tipo.despesa),
];

const _filtros = ['Todas', 'Receitas', 'Despesas'];

class HistoricoScreen extends StatefulWidget {
  const HistoricoScreen({super.key});

  @override
  State<HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends State<HistoricoScreen> {
  String _filtro = _filtros.first;

  @override
  Widget build(BuildContext context) {
    final lista = _movimentacoes.where((m) {
      if (_filtro == 'Receitas') return m.tipo == _Tipo.receita;
      if (_filtro == 'Despesas') return m.tipo == _Tipo.despesa;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_circle_left_outlined),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: const Text(
          'Histórico',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Setembro 2026',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  DropdownButton<String>(
                    value: _filtro,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final f in _filtros)
                        DropdownMenuItem(value: f, child: Text(f)),
                    ],
                    onChanged: (v) => setState(() => _filtro = v!),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: lista.isEmpty
                    ? const Center(child: Text('Nenhuma movimentação.'))
                    : ListView.separated(
                        itemCount: lista.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _linha(lista[i]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _linha(_Movimentacao m) {
    final positivo = m.tipo == _Tipo.receita;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(m.emoji, style: const TextStyle(fontSize: 15)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.nome,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('${m.categoria} · ${m.data}',
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          Text(
            '${positivo ? '+' : '-'} ${formatarReal(m.valor)}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: positivo ? AppColors.primary : AppColors.expense,
            ),
          ),
        ],
      ),
    );
  }
}
