import 'dart:convert';

import 'package:http/http.dart' as http;

/// Busca a cotação atual do dólar (USD -> BRL) numa API pública e gratuita
/// (https://www.exchangerate-api.com, versão open/v6), sem precisar de
/// chave de acesso.
///
/// Essa chamada de rede é o que cumpre o requisito de "integrar com APIs
/// externas" do trabalho.
class CotacaoService {
  static const _url = 'https://open.er-api.com/v6/latest/USD';

  static Future<double> buscarCotacaoDolar() async {
    final resposta = await http.get(Uri.parse(_url));

    if (resposta.statusCode != 200) {
      throw Exception('Não foi possível buscar a cotação (${resposta.statusCode}).');
    }

    final dados = jsonDecode(resposta.body) as Map<String, dynamic>;
    final taxas = dados['rates'] as Map<String, dynamic>;
    return (taxas['BRL'] as num).toDouble();
  }
}
