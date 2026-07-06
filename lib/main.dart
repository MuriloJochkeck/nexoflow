import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'providers/app_provider.dart';
import 'screens/add_screen.dart';
import 'screens/financial_screen.dart';
import 'theme/app_theme.dart';

/// Ponto de entrada principal da aplicação NexoFlow.
void main() {
  // Inicializa o suporte a banco de dados FFI para ambientes desktop.
  // Como o pacote sqflite não suporta Windows/Linux/MacOS nativamente,
  // precisamos usar sqflite_common_ffi para desenvolvimento local.
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Inicializa o aplicativo envolvendo-o com o provider principal.
  // Isso garante que o estado da aplicação (AppProvider) esteja disponível
  // globalmente em toda a árvore de widgets.
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppProvider(),
      child: const MyApp(),
    ),
  );
}

/// Widget raiz da aplicação que configura temas, rotas e propriedades principais.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Escuta mudanças de estado do AppProvider, particularmente úteis
    // para alternar entre os modos de tema (claro/escuro).
    final provider = Provider.of<AppProvider>(context);
    
    return MaterialApp(
      title: 'NexoFlow',
      theme: AppTheme.light(), // Tema claro padrão
      darkTheme: AppTheme.dark(), // Tema escuro padrão
      // Define se o app utilizará tema claro ou escuro baseado na configuração atual
      themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const HomePage(),
      debugShowCheckedModeBanner: false, // Oculta a faixa de debug no canto superior direito
    );
  }
}

/// Tela inicial responsável por gerenciar a navegação base usando uma barra inferior.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// Índice da aba atualmente selecionada
  int _selectedIndex = 0;

  /// Lista de telas que podem ser navegadas via BottomNavigationBar
  static const List<Widget> _screens = [
    AddScreen(),
    FinancialScreen(),
  ];

  /// Método chamado quando o usuário toca em um dos itens da barra de navegação
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Exibe a tela correspondente ao índice selecionado
      body: _screens[_selectedIndex],
      // Componente de navegação na parte inferior da tela
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Adicionar',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Financeiro',
          ),
        ],
      ),
    );
  }
}
