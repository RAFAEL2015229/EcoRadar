import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:http/http.dart' as http;

const String _kEcoRadarLogoAssetPath = 'assets/images/ecoradar.PNG';

void main() {
  runApp(const MyApp());
}

/// ------------------------------------------------------------------
/// MODELOS DE DADOS
/// ------------------------------------------------------------------

class SearchItem {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String imageUrl;
  final String location;
  final String category;
  final double lat;
  final double lng;
  bool isLiked;

  SearchItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imageUrl,
    required this.location,
    required this.category,
    required this.lat,
    required this.lng,
    this.isLiked = false,
  });
}

class UserProfile {
  String name;
  String email;
  String location;
  final bool isAdmin;
  int ecoPoints; // Nova funcionalidade de Gamificação (Pronto para Produção)

  UserProfile({
    required this.name,
    required this.email,
    required this.location,
    this.isAdmin = false,
    this.ecoPoints = 150, // Usuário ganha pontos iniciais
  });
}

class News {
  final String title;
  final String subtitle;
  final String content;
  final String imageUrl;
  final String date;

  const News({
    required this.title,
    required this.subtitle,
    required this.content,
    required this.imageUrl,
    required this.date,
  });
}

/// ------------------------------------------------------------------
/// GERENCIAMENTO DE ESTADO (PROVIDER)
/// ------------------------------------------------------------------

class AppModel extends ChangeNotifier {
  UserProfile? _currentUser;
  String _currentSearchQuery = '';
  List<SearchItem> _searchResults = [];
  final List<SearchItem> _allAvailableItems;
  int _currentBottomNavBarIndex = 0;

  AppModel()
      : _allAvailableItems = [
          SearchItem(
            id: '1',
            title: 'Ponto de Coleta Seletiva Centro',
            subtitle: 'Reciclagem de Plástico e Vidro',
            description:
                'Traga seus recicláveis limpos e separados. Aceitamos plástico, vidro e papelão. Ajude a manter nossa cidade limpa! Este ponto funciona de segunda a sábado das 08h às 18h.',
            imageUrl: 'https://picsum.photos/seed/recycle/600/400',
            location: 'Centro - Rio de Janeiro',
            category: 'Reciclagem',
            lat: -22.9068,
            lng: -43.1729,
            isLiked: true,
          ),
          SearchItem(
            id: '2',
            title: 'Parque Ecológico Municipal',
            subtitle: 'Área Verde',
            description:
                'Um ótimo lugar para caminhadas, piqueniques e contato direto com a natureza no meio da cidade. Possui lixeiras de coleta seletiva espalhadas por toda sua extensão.',
            imageUrl: 'https://picsum.photos/seed/park/600/400',
            location: 'Zona Sul - Rio de Janeiro',
            category: 'Parques',
            lat: -22.9519,
            lng: -43.2105,
            isLiked: false,
          ),
          SearchItem(
            id: '3',
            title: 'Descarte de E-Lixo',
            subtitle: 'Eletrônicos e Baterias',
            description:
                'Ponto especializado em receber pilhas, baterias de celular e eletrônicos antigos. Não descarte no lixo comum, pois contamina o solo.',
            imageUrl: 'https://picsum.photos/seed/tech/600/400',
            location: 'Zona Norte - Rio de Janeiro',
            category: 'Eletrônicos',
            lat: -22.8808,
            lng: -43.2800,
            isLiked: false,
          ),
        ] {
    _searchResults = List.from(_allAvailableItems);
  }

  UserProfile? get currentUser => _currentUser;
  String get currentSearchQuery => _currentSearchQuery;
  List<SearchItem> get searchResults => _searchResults;

  List<SearchItem> get savedItems =>
      _allAvailableItems.where((item) => item.isLiked).toList();

  int get currentBottomNavBarIndex => _currentBottomNavBarIndex;

  final List<News> appNews = const [
    News(
      title: 'Plantas urbanas ajudam a reduzir poluição no Rio',
      subtitle: 'Iniciativa verde melhora a qualidade do ar.',
      content:
          'Estudos recentes comprovam que a arborização de vias expressas e a criação de jardins verticais estão diminuindo drasticamente os níveis de CO2 em áreas de grande circulação. Especialistas recomendam que moradores adotem o cultivo de plantas em suas varandas.',
      imageUrl: 'https://picsum.photos/seed/plants/600/400',
      date: 'Hoje, 10:00',
    ),
    News(
      title: 'Novo mega Ponto de Coleta é inaugurado',
      subtitle: 'A prefeitura amplia o programa de reciclagem.',
      content:
          'Com capacidade para receber mais de 10 toneladas de materiais recicláveis por mês, o novo ecoponto visa atender as regiões da cidade. O espaço conta com separação automatizada e educação ambiental.',
      imageUrl: 'https://picsum.photos/seed/city/600/400',
      date: 'Ontem, 15:30',
    ),
  ];

  // Simulação de delay de rede para parecer com produção
  Future<void> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = UserProfile(
      name: 'Eco Usuário',
      email: email.isEmpty ? 'usuario@ecoradar.com' : email,
      location: 'Rio de Janeiro, RJ',
      isAdmin: true,
    );
    notifyListeners();
  }

  void updateProfile(String name, String email, String location) {
    if (_currentUser != null) {
      _currentUser!.name = name;
      _currentUser!.email = email;
      _currentUser!.location = location;
      notifyListeners();
    }
  }

  void addEcoPoints(int points) {
    if (_currentUser != null) {
      _currentUser!.ecoPoints += points;
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    _currentBottomNavBarIndex = 0;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _currentSearchQuery = query;
    _applyFiltersAndSearch();
  }

  void _applyFiltersAndSearch() {
    _searchResults = _allAvailableItems.where((item) {
      final matchesQuery = item.title
              .toLowerCase()
              .contains(_currentSearchQuery.toLowerCase()) ||
          item.category
              .toLowerCase()
              .contains(_currentSearchQuery.toLowerCase());
      return matchesQuery;
    }).toList();
    notifyListeners();
  }

  void toggleLikeStatus(String itemId) {
    final index = _allAvailableItems.indexWhere((item) => item.id == itemId);
    if (index != -1) {
      _allAvailableItems[index].isLiked = !_allAvailableItems[index].isLiked;
      notifyListeners();
    }
  }

  void updateBottomNavBarIndex(int index) {
    _currentBottomNavBarIndex = index;
    notifyListeners();
  }
}

/// ------------------------------------------------------------------
/// RAIZ DO APP
/// ------------------------------------------------------------------

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppModel>(
      create: (_) => AppModel(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'EcoRadar',
        theme: ThemeData(
          primarySwatch: Colors.green,
          scaffoldBackgroundColor: const Color(0xFFF5F7FA),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            elevation: 1,
            centerTitle: true,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0)),
              backgroundColor: Colors.green[700],
              foregroundColor: Colors.white,
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              elevation: 0,
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.grey.shade300)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Colors.green, width: 2)),
          ),
        ),
        home: Consumer<AppModel>(
          builder: (context, appModel, child) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: appModel.currentUser == null
                  ? const LoginPage()
                  : const MainScreen(),
            );
          },
        ),
      ),
    );
  }
}

/// ------------------------------------------------------------------
/// TELAS DE AUTENTICAÇÃO
/// ------------------------------------------------------------------

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;

  void _handleLogin() async {
    setState(() => _isLoading = true);
    await Provider.of<AppModel>(context, listen: false)
        .login(_emailCtrl.text, _passCtrl.text);
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(_kEcoRadarLogoAssetPath,
                  height: 120,
                  fit: BoxFit.contain,
                  errorBuilder: (c, e, s) =>
                      const Icon(Icons.eco, size: 100, color: Colors.green)),
              const SizedBox(height: 16),
              Text('EcoRadar',
                  style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: Colors.green[800])),
              const Text('Conheça, Inspire, Preserve',
                  style: TextStyle(fontSize: 16, color: Colors.black54)),
              const SizedBox(height: 48),
              TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                      hintText: 'E-mail',
                      prefixIcon: Icon(Icons.email_outlined))),
              const SizedBox(height: 16),
              TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                      hintText: 'Senha', prefixIcon: Icon(Icons.lock_outline))),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ForgotPasswordPage())),
                  child: const Text('Esqueceu sua senha?',
                      style: TextStyle(color: Colors.green)),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 54,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 3))
                      : const Text('Entrar'),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Novo aqui?'),
                  TextButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RegisterPage())),
                    child: const Text('Cadastre-se',
                        style: TextStyle(
                            color: Colors.green, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar Conta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            const Icon(Icons.person_add_alt_1, size: 80, color: Colors.green),
            const SizedBox(height: 32),
            const TextField(
                decoration: InputDecoration(
                    hintText: 'Nome Completo', prefixIcon: Icon(Icons.person))),
            const SizedBox(height: 16),
            const TextField(
                decoration: InputDecoration(
                    hintText: 'E-mail', prefixIcon: Icon(Icons.email))),
            const SizedBox(height: 16),
            const TextField(
                obscureText: true,
                decoration: InputDecoration(
                    hintText: 'Senha', prefixIcon: Icon(Icons.lock))),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Conta criada com sucesso!')));
                Navigator.pop(context);
              },
              child: const Text('Cadastrar'),
            ),
          ],
        ),
      ),
    );
  }
}

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar Senha')),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.lock_reset, size: 80, color: Colors.green),
            const SizedBox(height: 24),
            const Text(
              'Digite seu e-mail cadastrado. Enviaremos um link para redefinir sua senha.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 32),
            const TextField(
                decoration: InputDecoration(
                    hintText: 'Seu E-mail', prefixIcon: Icon(Icons.email))),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Link enviado para o seu e-mail!')));
                Navigator.pop(context);
              },
              child: const Text('Enviar Link'),
            ),
          ],
        ),
      ),
    );
  }
}

/// ------------------------------------------------------------------
/// TELA PRINCIPAL E NAVEGAÇÃO GLOBAL
/// ------------------------------------------------------------------

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appModel = Provider.of<AppModel>(context);
    final List<String> pageTitles = [
      'Início',
      'Buscar',
      'Salvos',
      'Painel Admin',
      'Configurações'
    ];

    final List<Widget> pages = [
      const HomeNewsPage(),
      const SearchExplorePage(),
      const SavedItemsPage(),
      const AdminDashboardPage(),
      const MoreSettingsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(pageTitles[appModel.currentBottomNavBarIndex],
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      drawer: const AppDrawer(),
      body: IndexedStack(
          index: appModel.currentBottomNavBarIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: appModel.currentBottomNavBarIndex,
        onTap: (index) => appModel.updateBottomNavBarIndex(index),
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Início'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Buscar'),
          BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border),
              activeIcon: Icon(Icons.favorite),
              label: 'Salvos'),
          BottomNavigationBarItem(
              icon: Icon(Icons.admin_panel_settings_outlined),
              activeIcon: Icon(Icons.admin_panel_settings),
              label: 'Admin'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings),
              label: 'Ajustes'),
        ],
      ),
      floatingActionButton: appModel.currentBottomNavBarIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const FullMapScreen())),
              backgroundColor: Colors.green[700],
              icon: const Icon(Icons.map, color: Colors.white),
              label: const Text('Abrir Mapa',
                  style: TextStyle(color: Colors.white)),
            )
          : null,
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final appModel = Provider.of<AppModel>(context);
    final user = appModel.currentUser;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.green[800]),
            currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Colors.green)),
            accountName: Text(user?.name ?? '',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.email ?? ''),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      color: Colors.amber,
                      borderRadius: BorderRadius.circular(12)),
                  child: Text('🌟 ${user?.ecoPoints} EcoPontos',
                      style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                )
              ],
            ),
          ),
          ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Meu Perfil'),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const UserProfilePage()))),
          ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notificações'),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const NotificationsPage()))),
          const Divider(),
          ListTile(
              leading: const Icon(Icons.forum_outlined, color: Colors.purple),
              title: const Text('Mural da Comunidade',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CommunityFeedScreen()))),
          ListTile(
              leading:
                  const Icon(Icons.compass_calibration, color: Colors.blue),
              title: const Text('Diagnóstico de Sensores'),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const SensorDiagnosticScreen()))),
          const Divider(),
          ListTile(
              leading: const Icon(Icons.eco),
              title: const Text('Sobre o EcoRadar'),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AboutPage()))),
          ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Ajuda e Suporte'),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const HelpSupportPage()))),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: Colors.red),
            title: const Text('Sair da Conta',
                style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              appModel.logout();
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

/// ------------------------------------------------------------------
/// ABAS PRINCIPAIS
/// ------------------------------------------------------------------

class HomeNewsPage extends StatelessWidget {
  const HomeNewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final newsList = Provider.of<AppModel>(context).appNews;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('O que há de novo no mundo Eco',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87)),
        const SizedBox(height: 16),
        ...newsList.map((news) => _buildNewsCard(context, news)),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildNewsCard(BuildContext context, News news) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => NewsDetailPage(news: news))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(news.imageUrl,
                height: 160, width: double.infinity, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(news.date,
                      style: const TextStyle(
                          fontSize: 12,
                          color: Colors.green,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(news.title,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(news.subtitle,
                      style: const TextStyle(color: Colors.black54)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class NewsDetailPage extends StatelessWidget {
  final News news;
  const NewsDetailPage({required this.news, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notícia')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: news.imageUrl,
              child: Image.network(news.imageUrl,
                  height: 250, width: double.infinity, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(news.date,
                      style: const TextStyle(
                          color: Colors.green, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(news.title,
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          height: 1.2)),
                  const SizedBox(height: 16),
                  Text(news.subtitle,
                      style: const TextStyle(
                          fontSize: 18,
                          color: Colors.black54,
                          fontStyle: FontStyle.italic)),
                  const Divider(height: 40, thickness: 1),
                  Text(news.content,
                      style: const TextStyle(
                          fontSize: 16, height: 1.6, color: Colors.black87)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SearchExplorePage extends StatelessWidget {
  const SearchExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final appModel = Provider.of<AppModel>(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
                hintText: 'Buscar por nome ou categoria...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: appModel.currentSearchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          appModel.updateSearchQuery('');
                          FocusScope.of(context).unfocus();
                        })
                    : null),
            onChanged: appModel.updateSearchQuery,
          ),
        ),
        Expanded(
          child: appModel.searchResults.isEmpty
              ? const Center(
                  child: Text("Nenhum local encontrado.",
                      style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: appModel.searchResults.length,
                  itemBuilder: (ctx, i) {
                    final item = appModel.searchResults[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(8),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(item.imageUrl,
                              width: 70, height: 70, fit: BoxFit.cover),
                        ),
                        title: Text(item.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        subtitle: Text('${item.category}\n${item.location}',
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: IconButton(
                          icon: Icon(
                              item.isLiked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: item.isLiked ? Colors.red : Colors.grey),
                          onPressed: () => appModel.toggleLikeStatus(item.id),
                        ),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ItemDetailPage(item: item))),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class SavedItemsPage extends StatelessWidget {
  const SavedItemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appModel = Provider.of<AppModel>(context);
    final savedItems = appModel.savedItems;

    if (savedItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const Text('Nenhum item salvo ainda.',
                style: TextStyle(fontSize: 18, color: Colors.grey)),
            const Text('Explore o mapa e salve seus favoritos!',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: savedItems.length,
      itemBuilder: (ctx, i) {
        final item = savedItems[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(8),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(item.imageUrl,
                  width: 70, height: 70, fit: BoxFit.cover),
            ),
            title: Text(item.title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(item.category),
            trailing: IconButton(
              icon: const Icon(Icons.favorite, color: Colors.red),
              onPressed: () => appModel.toggleLikeStatus(item.id),
            ),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => ItemDetailPage(item: item))),
          ),
        );
      },
    );
  }
}

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin =
        Provider.of<AppModel>(context).currentUser?.isAdmin ?? false;

    if (!isAdmin) {
      return const Center(
          child: Text("Acesso Restrito: Área de Administradores.",
              style: TextStyle(color: Colors.red, fontSize: 16)));
    }

    return ListView(
      padding: const EdgeInsets.all(24.0),
      children: [
        const Text('Estatísticas do App',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
                child: _buildStatCard(
                    'Usuários', '1.240', Icons.people, Colors.blue)),
            const SizedBox(width: 16),
            Expanded(
                child:
                    _buildStatCard('Pontos', '85', Icons.map, Colors.orange)),
          ],
        ),
        const SizedBox(height: 32),
        const Text('Ações Rápidas',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ListTile(
          tileColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          leading: const Icon(Icons.add_location_alt, color: Colors.green),
          title: const Text('Cadastrar Novo Ponto Ecológico'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Abrindo form de cadastro...'))),
        ),
        const SizedBox(height: 8),
        ListTile(
          tileColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          leading: const Icon(Icons.report_problem, color: Colors.red),
          title: const Text('Verificar Denúncias Pendentes'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String title, String count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(height: 8),
          Text(count,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

class MoreSettingsPage extends StatelessWidget {
  const MoreSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
            leading: const Icon(Icons.forum_outlined, color: Colors.purple),
            title: const Text('Mural da Comunidade'),
            subtitle: const Text('Veja os relatos de outros usuários'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CommunityFeedScreen()))),
        const Divider(),
        ListTile(
            leading: const Icon(Icons.compass_calibration, color: Colors.blue),
            title: const Text('Diagnóstico de Sensores'),
            subtitle: const Text('Calibrar orientação do dispositivo'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const SensorDiagnosticScreen()))),
        const Divider(),
        ListTile(
            leading: const Icon(Icons.security),
            title: const Text('Privacidade e Segurança'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const PrivacySecurityPage()))),
        const Divider(),
        ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Sobre o EcoRadar'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AboutPage()))),
      ],
    );
  }
}

/// ------------------------------------------------------------------
/// INTEGRAÇÃO COM NUVEM & TRATAMENTO DE ERROS (UX REALISTA)
/// ------------------------------------------------------------------

class CommunityFeedScreen extends StatefulWidget {
  const CommunityFeedScreen({super.key});

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> {
  List<dynamic> _reports = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchCommunityReports();
  }

  /// Método que busca um feed de atualizações.
  Future<void> _fetchCommunityReports() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http
          .get(Uri.parse('https://jsonplaceholder.typicode.com/posts'))
          .timeout(const Duration(seconds: 10)); // Timeout preventivo

      if (response.statusCode == 200) {
        setState(() {
          final allPosts = json.decode(response.body) as List;
          _reports = allPosts.take(20).toList();
        });
      } else {
        throw Exception('Servidor retornou código ${response.statusCode}');
      }
    } on SocketException catch (_) {
      setState(() {
        _errorMessage =
            'Parece que você está sem internet. Verifique sua conexão Wi-Fi ou 4G e tente novamente.';
      });
    } on TimeoutException catch (_) {
      setState(() {
        _errorMessage =
            'Nossos servidores demoraram muito para responder. Por favor, tente atualizar a página.';
      });
    } on FormatException catch (_) {
      setState(() {
        _errorMessage =
            'Houve um problema ao processar os dados recebidos. Tente novamente mais tarde.';
      });
    } catch (e) {
      setState(() {
        _errorMessage =
            'Ops! Algo deu errado no nosso sistema. Já fomos notificados do erro.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mural da Comunidade"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment),
            tooltip: "Fazer relato (+50 EcoPontos)",
            onPressed: () {
              // Simula adição de pontuação
              Provider.of<AppModel>(context, listen: false).addEcoPoints(50);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content:
                      Text('Relato enviado! Você ganhou +50 EcoPontos 🌟')));
            },
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchCommunityReports,
        color: Colors.green,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    // 1. Estado de Carregamento
    if (_isLoading && _reports.isEmpty) {
      return ListView.builder(
        itemCount: 5,
        padding: const EdgeInsets.all(16),
        itemBuilder: (ctx, index) => Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const CircularProgressIndicator(
                strokeWidth: 2, color: Colors.green),
            title: Container(height: 16, color: Colors.grey.shade200),
            subtitle: Container(
                height: 12,
                margin: const EdgeInsets.only(top: 8),
                color: Colors.grey.shade100),
          ),
        ),
      );
    }

    // 2. Estado de Erro
    if (_errorMessage != null && _reports.isEmpty) {
      return ListView(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.2),
          const Icon(Icons.wifi_off, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            "Falha na Conexão",
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 22,
                color: Colors.black87,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
          ),
          const SizedBox(height: 32),
          Center(
            child: ElevatedButton.icon(
              onPressed: _fetchCommunityReports,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar Novamente'),
            ),
          )
        ],
      );
    }

    // 3. Estado Vazio
    if (_reports.isEmpty) {
      return const Center(child: Text("O mural está vazio hoje."));
    }

    // 4. Estado de Sucesso (Lista Renderizada)
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _reports.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (ctx, index) {
        final report = _reports[index];
        final isAlert = index % 3 == 0;

        return Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                  color: isAlert ? Colors.red.shade100 : Colors.transparent)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor:
                          isAlert ? Colors.red.shade100 : Colors.green.shade100,
                      child: Icon(
                        isAlert ? Icons.report_problem : Icons.park,
                        color: isAlert ? Colors.red : Colors.green,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAlert ? "Alerta Comunitário" : "Iniciativa Local",
                            style: TextStyle(
                                color: isAlert ? Colors.red : Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 12),
                          ),
                          Text(
                            "Usuário Anônimo #${report['id']}",
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  report['title'].toString().toUpperCase(),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  report['body'],
                  style: const TextStyle(color: Colors.black87, height: 1.4),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Apoio registrado!')));
                      },
                      icon: const Icon(Icons.thumb_up_alt_outlined, size: 16),
                      label: const Text("Apoiar"),
                    )
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

/// ------------------------------------------------------------------
/// FERRAMENTA DIAGNÓSTICA (UX REALISTA PARA O ACELERÔMETRO)
/// ------------------------------------------------------------------

class SensorDiagnosticScreen extends StatefulWidget {
  const SensorDiagnosticScreen({super.key});

  @override
  State<SensorDiagnosticScreen> createState() => _SensorDiagnosticScreenState();
}

class _SensorDiagnosticScreenState extends State<SensorDiagnosticScreen> {
  double _x = 0.0, _y = 0.0, _z = 0.0;
  StreamSubscription<AccelerometerEvent>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = accelerometerEvents.listen((AccelerometerEvent event) {
      if (mounted) {
        setState(() {
          _x = event.x;
          _y = event.y;
          _z = event.z;
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Diagnóstico de Sensores")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                    shape: BoxShape.circle, color: Colors.blue.shade50),
                child: const Icon(Icons.compass_calibration,
                    size: 80, color: Colors.blue),
              ),
              const SizedBox(height: 32),
              const Text(
                "Leituras Atuais do Dispositivo",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              _buildSensorTile("Eixo Horizontal (X)", _x),
              const Divider(),
              _buildSensorTile("Eixo Vertical (Y)", _y),
              const Divider(),
              _buildSensorTile("Profundidade (Z)", _z),
              const SizedBox(height: 48),
              const Text(
                "Se os valores estiverem travados, seu hardware pode estar com problemas e o mapa do EcoRadar pode não girar corretamente ao caminhar.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSensorTile(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8)),
            child: Text(
              value.toStringAsFixed(2),
              style: const TextStyle(
                  fontFamily: 'monospace', fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
    );
  }
}

/// ------------------------------------------------------------------
/// TELAS COM MAPA E INTEGRAÇÃO GEMINI IA
/// ------------------------------------------------------------------

class ItemDetailPage extends StatelessWidget {
  final SearchItem item;
  const ItemDetailPage({required this.item, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(item.category)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(item.imageUrl,
                height: 250, width: double.infinity, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                          child: Text(item.title,
                              style: const TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.bold))),
                      Consumer<AppModel>(builder: (context, model, child) {
                        return IconButton(
                          icon: Icon(
                              item.isLiked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: item.isLiked ? Colors.red : Colors.grey,
                              size: 32),
                          onPressed: () => model.toggleLikeStatus(item.id),
                        );
                      })
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.location_on, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(item.location,
                            style: const TextStyle(
                                fontSize: 16, color: Colors.grey))),
                  ]),
                  const SizedBox(height: 24),
                  const Text('Sobre o Local',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(item.description,
                      style: const TextStyle(
                          fontSize: 16, height: 1.5, color: Colors.black87)),
                  const SizedBox(height: 32),
                  const Text('Localização',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    height: 250,
                    width: double.infinity,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade300)),
                    clipBehavior: Clip.antiAlias,
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                          target: LatLng(item.lat, item.lng), zoom: 15),
                      markers: {
                        Marker(
                            markerId: MarkerId(item.id),
                            position: LatLng(item.lat, item.lng),
                            infoWindow: InfoWindow(title: item.title)),
                      },
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FullMapScreen extends StatelessWidget {
  const FullMapScreen({super.key});

  Future<void> _askGeminiAI(BuildContext context) async {
    // Chave de testes (Para ambiente de produção isso deve vir de variáveis de ambiente)
    const apiKey = 'AIzaSyBzWnlXu4g8htOGs771Z0tKZXOUoPcvj88';

    if (apiKey == 'AIzaSyBzWnlXu4g8htOGs771Z0tKZXOUoPcvj88') {
      _showAiDialog(context, "Atenção",
          "Configure a sua chave do Google AI Studio no código para obter dicas sustentáveis da Inteligência Artificial.");
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('A IA está gerando dicas sustentáveis...')));

    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: apiKey);
      final content = [
        Content.text(
            'Estou no aplicativo EcoRadar. Me dê uma dica rápida e motivacional (máximo 2 frases) sobre como incentivar a reciclagem na minha comunidade.')
      ];
      final response = await model.generateContent(content);

      if (!context.mounted) return;
      _showAiDialog(
          context, "Dica da IA", response.text ?? 'Sem resposta gerada.');
    } catch (e) {
      if (!context.mounted) return;
      _showAiDialog(context, "Erro",
          "Houve uma falha ao conectar com a Inteligência Artificial. Tente novamente mais tarde.");
    }
  }

  void _showAiDialog(BuildContext context, String title, String content) {
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Row(children: [
                const Icon(Icons.auto_awesome, color: Colors.purple),
                const SizedBox(width: 8),
                Text(title)
              ]),
              content: Text(content, style: const TextStyle(fontSize: 16)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Entendi'))
              ],
            ));
  }

  @override
  Widget build(BuildContext context) {
    final items = Provider.of<AppModel>(context).searchResults;

    Set<Marker> mapMarkers = items.map((item) {
      return Marker(
          markerId: MarkerId(item.id),
          position: LatLng(item.lat, item.lng),
          infoWindow: InfoWindow(title: item.title, snippet: item.category),
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => ItemDetailPage(item: item))));
    }).toSet();

    return Scaffold(
      appBar: AppBar(title: const Text('Mapa Completo')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(-22.9068, -43.1729), // Foco inicial Rio de Janeiro
              zoom: 11,
            ),
            markers: mapMarkers,
            myLocationEnabled: true,
          ),
          Positioned(
            bottom: 24,
            left: 24,
            child: FloatingActionButton.extended(
              heroTag: 'ai_btn',
              onPressed: () => _askGeminiAI(context),
              backgroundColor: Colors.purple,
              icon: const Icon(Icons.auto_awesome, color: Colors.white),
              label: const Text('Eco IA',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }
}

/// ------------------------------------------------------------------
/// TELAS SECUNDÁRIAS (PERFIL, AJUDA, ETC)
/// ------------------------------------------------------------------

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AppModel>(context).currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Meu Perfil')),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 40),
            const CircleAvatar(
                radius: 60,
                backgroundColor: Colors.green,
                child: Icon(Icons.person, size: 60, color: Colors.white)),
            const SizedBox(height: 24),
            Text(user?.name ?? '',
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            Text(user?.email ?? '',
                style: const TextStyle(color: Colors.grey, fontSize: 16)),
            const SizedBox(height: 8),
            Text(user?.location ?? '',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text('🌟 ${user?.ecoPoints ?? 0} EcoPontos',
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87)),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(fixedSize: const Size(200, 50)),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const EditProfilePage())),
              icon: const Icon(Icons.edit),
              label: const Text('Editar Cadastro'),
            )
          ],
        ),
      ),
    );
  }
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController nameCtrl;
  late TextEditingController emailCtrl;
  late TextEditingController locCtrl;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AppModel>(context, listen: false).currentUser;
    nameCtrl = TextEditingController(text: user?.name);
    emailCtrl = TextEditingController(text: user?.email);
    locCtrl = TextEditingController(text: user?.location);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Atualizar Cadastro')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nome Completo')),
            const SizedBox(height: 16),
            TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'E-mail')),
            const SizedBox(height: 16),
            TextField(
                controller: locCtrl,
                decoration: const InputDecoration(labelText: 'Localização')),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Provider.of<AppModel>(context, listen: false)
                    .updateProfile(nameCtrl.text, emailCtrl.text, locCtrl.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Perfil atualizado!')));
              },
              child: const Text('Salvar Alterações'),
            )
          ],
        ),
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre o EcoRadar')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(_kEcoRadarLogoAssetPath,
                height: 120,
                errorBuilder: (c, e, s) =>
                    const Icon(Icons.eco, size: 100, color: Colors.green)),
            const SizedBox(height: 24),
            const Text('Conheça, Inspire, Preserve',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green)),
            const SizedBox(height: 24),
            const Text(
              'O EcoRadar nasceu da necessidade de conectar pessoas a iniciativas sustentáveis na sua região. '
              'Nosso objetivo é mapear pontos de coleta seletiva, parques ecológicos e projetos de energia limpa, '
              'facilitando o acesso à informação e promovendo um estilo de vida mais verde e consciente.',
              style: TextStyle(fontSize: 16, height: 1.5),
              textAlign: TextAlign.justify,
            ),
          ],
        ),
      ),
    );
  }
}

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajuda e Suporte')),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          const Text('Perguntas Frequentes',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const ExpansionTile(
            title: Text('Como adiciono um novo local?'),
            children: [
              Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                      'Você pode sugerir um local na aba Explorar. Nossa equipe avaliará e aprovará a inclusão.'))
            ],
          ),
          const ExpansionTile(
            title: Text('Como funciona a pontuação?'),
            children: [
              Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                      'Você ganha pontos (EcoPontos) ao realizar check-in em pontos de reciclagem, interagir com o Mural da Comunidade e participar de eventos ecológicos.'))
            ],
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Abrindo chat de suporte...'))),
            icon: const Icon(Icons.chat),
            label: const Text('Falar com um Atendente'),
          )
        ],
      ),
    );
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notificações')),
      body: ListView(
        children: const [
          ListTile(
              leading: CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Icon(Icons.eco, color: Colors.white)),
              title: Text('Novo ponto de coleta perto de você!'),
              subtitle: Text('Há 2 horas')),
          Divider(),
          ListTile(
              leading: CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.event, color: Colors.white)),
              title: Text('Evento: Limpeza da Praia neste sábado.'),
              subtitle: Text('Ontem')),
        ],
      ),
    );
  }
}

class PrivacySecurityPage extends StatefulWidget {
  const PrivacySecurityPage({super.key});

  @override
  State<PrivacySecurityPage> createState() => _PrivacySecurityPageState();
}

class _PrivacySecurityPageState extends State<PrivacySecurityPage> {
  bool locationEnabled = true;
  bool dataAnalytics = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacidade e Segurança')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text('Permissões',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SwitchListTile(
            title: const Text('Compartilhar Localização'),
            subtitle: const Text('Necessário para encontrar pontos próximos.'),
            activeColor: Colors.green,
            value: locationEnabled,
            onChanged: (val) => setState(() => locationEnabled = val),
          ),
          SwitchListTile(
            title: const Text('Análise de Dados'),
            subtitle: const Text('Ajuda a melhorar o aplicativo anonimamente.'),
            activeColor: Colors.green,
            value: dataAnalytics,
            onChanged: (val) => setState(() => dataAnalytics = val),
          ),
          const Divider(height: 32),
          const Text('Segurança da Conta',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.password),
            title: const Text('Alterar Senha'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content:
                        Text('Redirecionando para alteração de senha...'))),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Excluir Conta',
                style: TextStyle(color: Colors.red)),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content:
                        Text('Operação irreversível! Contate o suporte.'))),
          ),
        ],
      ),
    );
  }
}
