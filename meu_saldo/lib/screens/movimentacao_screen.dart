import 'package:flutter/material.dart';

import '../services/movimentacoes_store.dart';
import '../theme/app_theme.dart';
import '../widgets/labeled_field.dart';

const _categorias = [
  'Alimentação',
  'Casa',
  'Transporte',
  'Lazer',
  'Saúde',
  'Educação',
  'Outros',
];

class MovimentacaoScreen extends StatefulWidget {
  const MovimentacaoScreen({super.key});

  @override
  State<MovimentacaoScreen> createState() => _MovimentacaoScreenState();
}

class _MovimentacaoScreenState extends State<MovimentacaoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _valorController = TextEditingController();
  final _descricaoController = TextEditingController();

  bool _isDespesa = true;
  String _categoria = _categorias.first;
  DateTime _data = DateTime.now();

  @override
  void dispose() {
    _valorController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (escolhida != null) setState(() => _data = escolhida);
  }

  void _salvar() {
    if (_formKey.currentState!.validate()) {
      final valor =
          double.tryParse(_valorController.text.replaceAll(',', '.')) ?? 0;

      // Por enquanto não há banco de dados: fica guardado em memória,
      // compartilhado com o Dashboard e o Histórico enquanto o app está aberto.
      MovimentacoesStore.instance.adicionar(
        Movimentacao(
          categoria: _isDespesa ? _categoria : 'Receita',
          descricao: _descricaoController.text.trim(),
          valor: valor,
          tipo: _isDespesa ? TipoMovimentacao.despesa : TipoMovimentacao.receita,
          data: _data,
        ),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Movimentação salva!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataFormatada = '${_data.day.toString().padLeft(2, '0')}/'
        '${_data.month.toString().padLeft(2, '0')}/${_data.year}';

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
          'Nova movimentação',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'O que deseja registrar?',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _tipoBotao('🟢 Receita', despesa: false)),
                    const SizedBox(width: 10),
                    Expanded(child: _tipoBotao('🔴 Despesa', despesa: true)),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Categoria',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _categoria,
                  items: [
                    for (final c in _categorias)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) => setState(() => _categoria = v!),
                ),
                const SizedBox(height: 16),
                LabeledField(
                  label: 'Valor',
                  hint: 'R\$ 0,00',
                  controller: _valorController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Informe o valor'
                      : null,
                ),
                const SizedBox(height: 16),
                LabeledField(
                  label: 'Descrição',
                  hint: 'Compras do mercado',
                  controller: _descricaoController,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Informe uma descrição'
                      : null,
                ),
                const SizedBox(height: 16),
                const Text('Data',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _escolherData,
                  child: InputDecorator(
                    decoration: const InputDecoration(),
                    child: Text(dataFormatada),
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _salvar,
                  child: const Text('SALVAR MOVIMENTAÇÃO'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tipoBotao(String texto, {required bool despesa}) {
    final selecionado = _isDespesa == despesa;
    final cor = despesa ? AppColors.expense : AppColors.income;
    return OutlinedButton(
      onPressed: () => setState(() => _isDespesa = despesa),
      style: OutlinedButton.styleFrom(
        backgroundColor: selecionado ? cor.withValues(alpha: 0.15) : Colors.white,
        foregroundColor: AppColors.text,
        side: BorderSide(color: selecionado ? cor : AppColors.border),
        minimumSize: const Size.fromHeight(46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(texto, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}
