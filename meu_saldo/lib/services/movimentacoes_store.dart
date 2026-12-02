import 'package:flutter/foundation.dart';

enum TipoMovimentacao { receita, despesa }

/// Uma movimentação cadastrada pelo usuário na tela "Nova movimentação".
class Movimentacao {
  const Movimentacao({
    required this.categoria,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.data,
  });

  final String categoria;
  final String descricao;
  final double valor;
  final TipoMovimentacao tipo;
  final DateTime data;
}

/// Guarda, em memória, as movimentações cadastradas durante a sessão do app,
/// e avisa (ChangeNotifier) as telas que precisam se atualizar — o Dashboard
/// (saldo, entradas, saídas e gastos por categoria) e o Histórico.
///
/// O histórico de exemplo (mock) continua fixo nas próprias telas; o que é
/// cadastrado aqui entra JUNTO com ele, somado.
///
/// É um estado só em memória — fecha o app, perde tudo. O próximo passo
/// natural seria trocar isso por um banco de dados de verdade (ex: sqflite).
class MovimentacoesStore extends ChangeNotifier {
  MovimentacoesStore._();
  static final instance = MovimentacoesStore._();

  final List<Movimentacao> _adicionados = [];

  List<Movimentacao> get adicionados => List.unmodifiable(_adicionados);

  double get entradasAdicionadas => _total(TipoMovimentacao.receita);
  double get saidasAdicionadas => _total(TipoMovimentacao.despesa);

  double _total(TipoMovimentacao tipo) => _adicionados
      .where((m) => m.tipo == tipo)
      .fold(0.0, (soma, m) => soma + m.valor);

  /// Soma, por categoria, só das despesas adicionadas na sessão (usado pra
  /// somar em cima dos valores fixos do Dashboard).
  Map<String, double> get gastosAdicionadosPorCategoria {
    final mapa = <String, double>{};
    for (final m in _adicionados) {
      if (m.tipo == TipoMovimentacao.despesa) {
        mapa[m.categoria] = (mapa[m.categoria] ?? 0) + m.valor;
      }
    }
    return mapa;
  }

  void adicionar(Movimentacao movimentacao) {
    _adicionados.add(movimentacao);
    notifyListeners();
  }
}
