# Meu Saldo 💰

Aplicativo de controle financeiro pessoal desenvolvido em **Flutter**.

Protótipo no Figma: [Meu Saldo - Protótipo](https://www.figma.com/design/msZd4ulFnb8d27MMj2rXEP/Meu-Saldo---Prot%C3%B3tipo?node-id=0-1)

## Telas implementadas

- [x] Login
- [x] Cadastro (Criar uma conta)
- [x] Início / Dashboard (saldo, entradas, saídas e gastos por categoria)
- [x] Movimentação (Nova movimentação: receita/despesa, categoria, valor, data)
- [x] Histórico (lista de movimentações com filtro por tipo)
- [x] Orçamento (limite por categoria, com barra de progresso e ajuste)
- [x] Perfil (dados do usuário e opções da conta)

> Nesta etapa os dados de exemplo (histórico, gastos por categoria) são fixos (mock). Uma movimentação cadastrada em "Nova movimentação" fica guardada em memória (`lib/services/movimentacoes_store.dart`) e já aparece no Dashboard e no Histórico enquanto o app está aberto — mas ainda não há banco de dados nem autenticação real, então ela se perde ao fechar o app.

## Integração com API externa

O Dashboard busca a cotação do dólar (USD → BRL) em tempo real na API pública [exchangerate-api.com](https://www.exchangerate-api.com) (`lib/services/cotacao_service.dart`), cumprindo o requisito de integração com API externa.

## Como rodar

```bash
flutter create .     # gera as pastas de plataforma (android, ios, web...) se ainda não existirem
flutter pub get
flutter run
```

## Estrutura

```
lib/
├── main.dart                     # rotas do app
├── theme/app_theme.dart          # cores e tema
├── utils/formatters.dart         # formatação de valores em R$
├── widgets/
│   ├── labeled_field.dart        # campo de formulário com rótulo
│   └── app_bottom_nav.dart       # menu inferior (Início, Relatórios, Adicionar, Perfil)
└── screens/
    ├── login_screen.dart
    ├── cadastro_screen.dart
    ├── dashboard_screen.dart
    ├── movimentacao_screen.dart
    ├── historico_screen.dart
    ├── orcamento_screen.dart
    └── perfil_screen.dart
```

## Grupo

| Nome | RA |
|------|----|
| Milena Souza de Melo | 2025116202 |
| Karina da Costa Pereira | 2025112234 |
| Gabriella Alexia de Oliveira Santos | 2025112966 |
| Vitoria Regina Silva Santos | 2025118200 |
| Stefany Alves Bertolacini | 2025103757 |
