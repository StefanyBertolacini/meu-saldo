/// Formata um valor em reais, no padrão R$ 1.234,56.
String formatarReal(double valor, {bool centavos = true}) {
  final partes = valor.toStringAsFixed(2).split('.');
  final inteiro = partes[0].replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]}.',
  );
  return centavos ? 'R\$ $inteiro,${partes[1]}' : 'R\$ $inteiro';
}
