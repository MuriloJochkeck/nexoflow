# NexoFlow

Aplicativo Flutter para controle de despesas pessoais, com registro de gastos, categorização, dashboard financeiro e gráficos comparativos.

## ✨ Funcionalidades

- **Registro de despesas**: valor, categoria, data e descrição.
- **Categorias predefinidas**: Alimentação, Transporte, Lazer, Moradia, Saúde e Educação — cada uma com ícone e cor próprios.
- **Categorias personalizadas**: crie, edite e exclua categorias próprias diretamente pelo app.
- **Edição e exclusão** de despesas já cadastradas.
- **Dashboard financeiro**:
  - Total gasto no mês atual
  - Categoria com maior gasto
  - Comparação percentual com o mês anterior
  - Insight automático (ex: se você gasta mais durante a semana ou no fim de semana)
  - Gráfico de pizza com gastos por categoria
  - Gráfico de barras comparando o mês atual com o anterior
- **Listagem por categoria**: visualize todos os gastos de uma categoria específica em um painel dedicado.
- **Tema claro/escuro**, com alternância manual pelo usuário.
- **Persistência local** via SQLite (dados salvos no dispositivo).

## 🛠️ Tecnologias

- [Flutter](https://flutter.dev/) / Dart
- [Provider](https://pub.dev/packages/provider) — gerenciamento de estado
- [sqflite](https://pub.dev/packages/sqflite) + [sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi) — banco de dados local (mobile e desktop)
- [fl_chart](https://pub.dev/packages/fl_chart) — gráficos de pizza e barras
- [intl](https://pub.dev/packages/intl) — formatação de datas

## 📁 Estrutura do projeto

```
lib/
├── constants/
│   └── expense_categories.dart   # Categorias predefinidas, ícones e cores
├── database/
│   ├── db.dart                   # Configuração e inicialização do SQLite
│   └── expense_dao.dart          # Operações de CRUD (despesas e categorias)
├── models/
│   └── expense.dart              # Modelo de dados da despesa
├── providers/
│   └── app_provider.dart         # Gerenciamento de estado global (Provider)
├── screens/
│   ├── add_screen.dart           # Tela de cadastro de despesas
│   └── financial_screen.dart     # Tela de dashboard financeiro
├── theme/
│   └── app_theme.dart            # Temas claro e escuro
├── widgets/
│   ├── category_picker.dart      # Seletor/gerenciador de categorias
│   ├── section_title.dart        # Títulos de seção e banner de insight
│   └── stat_card.dart            # Cartão de estatística
└── main.dart                     # Ponto de entrada da aplicação
```

## 🗄️ Banco de dados

O app usa SQLite local com duas tabelas:

- **expenses**: `id`, `value`, `category`, `date`, `description`
- **custom_categories**: `name`

## 🚀 Como executar

### Pré-requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado
- Um emulador/dispositivo mobile ou suporte a desktop (Windows/Linux/macOS) habilitado

### Passos

```bash
# Instale as dependências
flutter pub get

# Execute o app
flutter run
```

> **Nota:** em ambientes desktop (Windows, Linux, macOS), o app inicializa automaticamente o `sqflite_common_ffi`, já que o `sqflite` não tem suporte nativo a essas plataformas.

## 📱 Navegação

O app possui duas telas principais, acessíveis pela barra de navegação inferior:

1. **Adicionar** — formulário de cadastro de novas despesas e resumo rápido do mês.
2. **Financeiro** — dashboard completo com estatísticas, gráficos e histórico de gastos.

## 📄 Licença

Este projeto não possui licença definida.