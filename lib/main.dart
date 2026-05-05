import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Placeholder image URL as per instructions.
const String _kPlaceholderImageUrl =
    'https://www.gstatic.com/flutter-onestack-prototype/genui/example_1.jpg';

/// Data model for a single search result or saved item.
class SearchItem {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String imageUrl;
  final String location;
  bool isLiked;

  SearchItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imageUrl,
    required this.location,
    this.isLiked = false,
  });

  SearchItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? description,
    String? imageUrl,
    String? location,
    bool? isLiked,
  }) {
    return SearchItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      location: location ?? this.location,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}

/// Data model for the user profile.
class UserProfile {
  final String name;
  final String email;
  final String location;

  UserProfile({
    required this.name,
    required this.email,
    required this.location,
  });
}

/// Data model for a news article.
class News {
  final String title;
  final String content;

  // FIX: Added 'const' to the constructor to allow News instances to be const.
  const News({required this.title, required this.content});
}

/// Main application state model using ChangeNotifier.
class AppModel extends ChangeNotifier {
  UserProfile? _currentUser;
  String _currentSearchQuery = '';
  List<SearchItem> _searchResults = <SearchItem>[];
  final List<SearchItem> _allAvailableItems;
  int _currentBottomNavBarIndex = 0;

  AppModel()
      : _allAvailableItems = <SearchItem>[
          SearchItem(
            id: '1',
            title: 'Título da Imagem 1',
            subtitle: 'Subtítulo',
            description:
                'Para editar este texto, selecione a caixa de texto e clique duas vezes. sed egestas dolor. Fusce et ex eu mauris egestas faucibus id non purus.',
            imageUrl: _kPlaceholderImageUrl,
            location: 'Localização 1',
            isLiked: true,
          ),
          SearchItem(
            id: '2',
            title: 'Título da Imagem 2',
            subtitle: 'Subtítulo',
            description:
                'Morbi rutrum aliquet tortor, vel rhoncus est porta a. Nulla facilisi. Proin vel ex eu mauris egestas faucibus id non purus.',
            imageUrl: _kPlaceholderImageUrl,
            location: 'Localização 2',
            isLiked: false,
          ),
          SearchItem(
            id: '3',
            title: 'Título da Imagem 3',
            subtitle: 'Subtítulo',
            description:
                'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.',
            imageUrl: _kPlaceholderImageUrl,
            location: 'Localização 3',
            isLiked: false,
          ),
          SearchItem(
            id: '4',
            title: 'Título da Imagem 4',
            subtitle: 'Subtítulo',
            description:
                'Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.',
            imageUrl: _kPlaceholderImageUrl,
            location: 'Localização 4',
            isLiked: true,
          ),
          SearchItem(
            id: '5',
            title: 'Título da Imagem 5',
            subtitle: 'Subtítulo',
            description:
                'Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.',
            imageUrl: _kPlaceholderImageUrl,
            location: 'Localização 5',
            isLiked: false,
          ),
          SearchItem(
            id: '6',
            title: 'Título da Imagem 6',
            subtitle: 'Subtítulo',
            description:
                'Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.',
            imageUrl: _kPlaceholderImageUrl,
            location: 'Localização 6',
            isLiked: false,
          ),
        ] {
    // Initially, all results are shown as if an empty search was performed.
    _searchResults = List<SearchItem>.from(_allAvailableItems);
  }

  UserProfile? get currentUser => _currentUser;
  String get currentSearchQuery => _currentSearchQuery;
  List<SearchItem> get searchResults => _searchResults;
  List<SearchItem> get savedItems =>
      _allAvailableItems.where((SearchItem item) => item.isLiked).toList();
  int get currentBottomNavBarIndex => _currentBottomNavBarIndex;

  void login(String email, String password) {
    // For this UI, we'll simulate a successful login with a dummy user.
    _currentUser = UserProfile(
      name: 'Usuário de Teste',
      email: email,
      location: 'Cidade Teste',
    );
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _currentSearchQuery = query;
    _performSearch();
    notifyListeners();
  }

  void _performSearch() {
    if (_currentSearchQuery.isEmpty) {
      _searchResults = List<SearchItem>.from(_allAvailableItems);
    } else {
      _searchResults = _allAvailableItems
          .where((SearchItem item) =>
              item.title
                  .toLowerCase()
                  .contains(_currentSearchQuery.toLowerCase()) ||
              item.description
                  .toLowerCase()
                  .contains(_currentSearchQuery.toLowerCase()) ||
              item.location
                  .toLowerCase()
                  .contains(_currentSearchQuery.toLowerCase()))
          .toList();
    }
  }

  void toggleLikeStatus(String itemId) {
    final int index =
        _allAvailableItems.indexWhere((SearchItem item) => item.id == itemId);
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

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppModel>(
      create: (BuildContext context) => AppModel(),
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'EcoRadar',
          theme: ThemeData(
            primarySwatch: Colors.green, // Changed to green
            visualDensity: VisualDensity.adaptivePlatformDensity,
            scaffoldBackgroundColor: const Color(0xFFF0F0F0),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFF0F0F0),
              foregroundColor: Colors.black,
              elevation: 0,
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.0),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                backgroundColor:
                    Colors.green[700], // Changed to a shade of green
                foregroundColor: Colors.white,
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.green, // Changed to green
              ),
            ),
          ),
          home: Consumer<AppModel>(
            builder: (BuildContext context, AppModel appModel, Widget? child) {
              if (appModel.currentUser == null) {
                return const LoginPage();
              } else {
                return const MainScreen();
              }
            },
          ),
        );
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Replaced the green circle icon with the placeholder image
              // Exibindo a logo do EcoRadar
              Image.asset(
                'assets/images/ecoradar.PNG',
                height: 120,
                width: 120,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),
              const Text(
                'EcoRadar',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Text(
                'Conheça, Inspire, Preserve', // Added the tagline from the logo
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 48),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Email',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'nome@exemplo.com',
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Senha',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: !_isPasswordVisible,
                decoration: InputDecoration(
                  hintText: '*********',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  // Simulate login
                  Provider.of<AppModel>(context, listen: false).login(
                    _emailController.text,
                    _passwordController.text,
                  );
                },
                child: const Text('Entrar'),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Funcionalidade "Esqueceu sua senha?" ainda não implementada.'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: const Text('Esqueceu sua senha?'),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'ou entre com...',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.close), // Placeholder for X
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Login social via X ainda não implementado.'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    iconSize: 40,
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(Icons.g_mobiledata), // Placeholder for G+
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Login social via Google ainda não implementado.'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    iconSize: 40,
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    icon: const Icon(
                        Icons.facebook), // Placeholder for F (Facebook)
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Login social via Facebook ainda não implementado.'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    iconSize: 40,
                  ),
                ],
              ),
              const SizedBox(height: 48),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Text('Novo aqui?'),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'Funcionalidade "Cadastre-se" ainda não implementada.'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    child: const Text('Cadastre-se.'),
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

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
        initialPage: Provider.of<AppModel>(context, listen: false)
            .currentBottomNavBarIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AppModel>(
        builder: (BuildContext context, AppModel appModel, Widget? child) {
          return PageView(
            controller: _pageController,
            onPageChanged: (int index) {
              appModel.updateBottomNavBarIndex(index);
            },
            physics: const NeverScrollableScrollPhysics(), // Disable swipe
            children: <Widget>[
              const HomePage(), // The "Buscar" tab now displays news
              const SavedItemsPage(),
              const AdminPagePlaceholder(),
              const FiltersPagePlaceholder(),
              const MorePagePlaceholder(),
            ],
          );
        },
      ),
      bottomNavigationBar: const AppBottomNavigationBar(),
    );
  }
}

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? titleText;
  final Widget? leading;
  final List<Widget>? actions;

  const CustomAppBar({
    super.key,
    this.titleText,
    this.leading,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: leading ??
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: IconButton(
              icon: const Icon(Icons.person, size: 28),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          const UserProfilePage()),
                );
              },
            ),
          ),
      title: titleText != null
          ? Text(
              titleText!,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            )
          : null, // If no titleText, default to null or provide user name in specific cases
      actions: actions ??
          <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: IconButton(
                icon: const Icon(Icons.menu, size: 28),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Menu geral ainda não implementado.'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ),
          ],
      automaticallyImplyLeading: false, // Prevents default back button
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: IconButton(
            icon: const Icon(Icons.person, size: 28),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (BuildContext context) => const UserProfilePage()),
              );
            },
          ),
        ),
        titleText: 'EcoRadar', // Updated title for the news home page
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: const Icon(Icons.menu, size: 28),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Menu geral ainda não implementado.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Image.asset(
              'assets/images/ecoradar.PNG',
              height: 250,
              fit: BoxFit
                  .contain, // Mudei para contain para a logo não cortar nas bordas
            ),
          ),
          const Text(
            'Conheça, Inspire, Preserve',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          const Expanded(child: NewsListPage()), // Lista de notícias
        ],
      ),
    );
  }
}

class NewsListPage extends StatelessWidget {
  const NewsListPage({super.key});

  // The 'const' keyword here is now valid because the News class has a const constructor.
  final List<News> news = const <News>[
    News(
      title: 'Plantas urbanas ajudam a reduzir a poluição do ar',
      content:
          'Estudos comprovam que as plantas urbanas podem ajudar na redução da poluição atmosférica, melhorando a qualidade do ar nas cidades. Plantas como árvores e jardins podem filtrar gases nocivos e proporcionar um ambiente mais saudável.',
    ),
    News(
      title: 'Iniciativas de reciclagem crescem nas cidades brasileiras',
      content:
          'Nos últimos anos, diversas cidades brasileiras têm se empenhado em aumentar a coleta seletiva e incentivar a reciclagem. Com isso, muitos materiais recicláveis como plásticos, vidros e papéis têm sido reciclados, contribuindo para a redução do impacto ambiental.',
    ),
    News(
      title: 'Comunidades adotam energia solar como alternativa sustentável',
      content:
          'Cada vez mais, as comunidades no Brasil estão adotando a energia solar como alternativa sustentável e econômica. O uso de painéis solares está se expandindo, ajudando a reduzir a dependência de fontes de energia não renováveis e a diminuir a pegada de carbono.',
    ),
    News(
      title: 'Estudo mostra impacto do desmatamento na biodiversidade',
      content:
          'Pesquisas recentes revelam que o desmatamento nas florestas tropicais está provocando sérios danos à biodiversidade global. A destruição dos habitats naturais está colocando muitas espécies de plantas e animais em risco de extinção.',
    ),
    News(
      title: 'A importância da preservação de áreas verdes em centros urbanos',
      content:
          'As áreas verdes em centros urbanos desempenham um papel vital na saúde e bem-estar da população. Elas ajudam a mitigar os efeitos das ilhas de calor, reduzem a poluição do air e oferecem espaços para atividades recreativas e sociais.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: news.length,
      itemBuilder: (BuildContext context, int index) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            leading: const Icon(Icons.eco, color: Colors.green, size: 32),
            title: Text(
              news[index].title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            trailing: const Icon(Icons.arrow_forward, color: Colors.green),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      NewsDetailPage(news: news[index]),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class NewsDetailPage extends StatelessWidget {
  final News news;

  const NewsDetailPage({required this.news, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da Notícia'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        elevation: Theme.of(context).appBarTheme.elevation,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              news.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              news.content,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.normal,
                height: 1.5, // Melhora o espaçamento entre linhas
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SearchResultsPage extends StatelessWidget {
  const SearchResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppModel appModel = Provider.of<AppModel>(context);
    final TextEditingController searchController = TextEditingController(
      text: appModel.currentSearchQuery,
    );

    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        titleText: 'Resultados da Busca',
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: const Icon(Icons.menu, size: 28),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Menu geral ainda não implementado.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: 'Buscar',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: (String value) {
                appModel.updateSearchQuery(value);
              },
            ),
          ),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              '${appModel.searchResults.length} resultados encontrados',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: appModel.searchResults.length,
              itemBuilder: (BuildContext context, int index) {
                final SearchItem item = appModel.searchResults[index];
                return SearchResultTile(item: item);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class SearchResultTile extends StatelessWidget {
  final SearchItem item;

  const SearchResultTile({required this.item, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      color: Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(12.0),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (BuildContext context) => ItemDetailPage(item: item),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.network(
                      item.imageUrl,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () {
                        Provider.of<AppModel>(context, listen: false)
                            .toggleLikeStatus(item.id);
                      },
                      child: Icon(
                        item.isLiked ? Icons.favorite : Icons.favorite_border,
                        color: item.isLiked ? Colors.red : Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  const Icon(Icons.location_on, size: 18, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    item.location,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                item.description,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ItemDetailPage extends StatelessWidget {
  final SearchItem item;

  const ItemDetailPage({required this.item, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        titleText: item.title,
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: const Icon(Icons.menu, size: 28),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Menu geral ainda não implementado.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Stack(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.0),
                  child: Image.network(
                    item.imageUrl,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: () {
                      Provider.of<AppModel>(context, listen: false)
                          .toggleLikeStatus(item.id);
                    },
                    child: Icon(
                      item.isLiked ? Icons.favorite : Icons.favorite_border,
                      color: item.isLiked ? Colors.red : Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              item.title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              item.description,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                Column(
                  children: <Widget>[
                    IconButton(
                      icon: const Icon(Icons.directions, size: 36),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Funcionalidade "Obter Rotas" ainda não implementada.'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                    const Text('Obter Rotas'),
                  ],
                ),
                Column(
                  children: <Widget>[
                    IconButton(
                      icon: const Icon(Icons.share, size: 36),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Funcionalidade "Compartilhar" ainda não implementada.'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                    const Text('Compartilhar'),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class UserProfilePage extends StatelessWidget {
  const UserProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppModel appModel = Provider.of<AppModel>(context);
    final UserProfile? currentUser = appModel.currentUser;

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(child: Text('Nenhum usuário logado.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: <Widget>[
          TextButton(
            onPressed: () {
              appModel.logout(); // Logout functionality
              Navigator.pop(context); // Close profile page after logout
            },
            child: const Text('Sair'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: <Widget>[
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person,
                color: Colors.black54,
                size: 80,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              currentUser.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(Icons.location_on, size: 20, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  currentUser.location,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 40),
            _buildProfileListItem(context, Icons.person, 'Usuário', () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Página de detalhes do usuário ainda não implementada.'),
                  duration: Duration(seconds: 2),
                ),
              );
            }),
            _buildProfileListItem(context, Icons.notifications, 'Notificações',
                () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Configurações de notificações ainda não implementadas.'),
                  duration: Duration(seconds: 2),
                ),
              );
            }),
            _buildProfileListItem(context, Icons.list_alt, 'Lista de Desejos',
                () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Página de lista de desejos ainda não implementada.'),
                  duration: Duration(seconds: 2),
                ),
              );
            }),
            _buildProfileListItem(context, Icons.favorite, 'Salvos', () {
              // Navigate to Saved items page
              Navigator.pop(context); // Close profile page
              appModel.updateBottomNavBarIndex(1); // Switch to Saved tab
            }),
            _buildProfileListItem(context, Icons.settings, 'Configurações', () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                      Text('Página de configurações ainda não implementada.'),
                  duration: Duration(seconds: 2),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileListItem(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Column(
      children: <Widget>[
        ListTile(
          leading: Icon(icon, color: Colors.black87),
          title: Text(
            title,
            style: const TextStyle(fontSize: 18, color: Colors.black87),
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: onTap,
          contentPadding: EdgeInsets.zero,
        ),
        const Divider(height: 1, thickness: 1, color: Colors.grey),
      ],
    );
  }
}

class SavedItemsPage extends StatelessWidget {
  const SavedItemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppModel appModel = Provider.of<AppModel>(context);
    final List<SearchItem> savedItems = appModel.savedItems;

    return Scaffold(
      appBar: CustomAppBar(
        titleText: 'Salvos',
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: const Icon(Icons.menu, size: 28),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Menu geral ainda não implementado.'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Você salvou ${savedItems.length} ${savedItems.length == 1 ? 'imagem' : 'imagens'}',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
          Expanded(
            child: savedItems.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhum item salvo ainda.',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16.0),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16.0,
                      mainAxisSpacing: 16.0,
                      childAspectRatio: 0.8, // Adjust as needed
                    ),
                    itemCount: savedItems.length,
                    itemBuilder: (BuildContext context, int index) {
                      final SearchItem item = savedItems[index];
                      return SavedItemGridTile(item: item);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class SavedItemGridTile extends StatelessWidget {
  final SearchItem item;

  const SavedItemGridTile({required this.item, super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (BuildContext context) => ItemDetailPage(item: item),
          ),
        );
      },
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  item.imageUrl,
                  height: 100,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black87,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                item.subtitle,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminPagePlaceholder extends StatelessWidget {
  const AdminPagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(titleText: 'Admin'),
      body: Center(
        child: Text(
          'Conteúdo da página de Administração',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}

class FiltersPagePlaceholder extends StatelessWidget {
  const FiltersPagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(titleText: 'Filtros'),
      body: Center(
        child: Text(
          'Conteúdo da página de Filtros',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}

class MorePagePlaceholder extends StatelessWidget {
  const MorePagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(titleText: 'Mais'),
      body: Center(
        child: Text(
          'Conteúdo da página Mais',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    final AppModel appModel = Provider.of<AppModel>(context);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withAlpha((255 * 0.1).round()),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, -5), // changes position of shadow
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          currentIndex: appModel.currentBottomNavBarIndex,
          onTap: (int index) {
            appModel.updateBottomNavBarIndex(index);
            // Access the MainScreen's PageController and animate to the page
            final _MainScreenState? mainScreenState =
                context.findAncestorStateOfType<_MainScreenState>();
            mainScreenState?._pageController.jumpToPage(index);
          },
          selectedItemColor: Colors.green, // Changed to green
          unselectedItemColor: Colors.grey,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed, // Ensure all items are visible
          backgroundColor: Colors.white, // Ensure it's not transparent
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              label: 'Buscar', // "Buscar" tab now displays news
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border),
              label: 'Salvos',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.admin_panel_settings),
              label: 'Admin',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.filter_list),
              label: 'Filtros',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.more_horiz),
              label: 'Mais',
            ),
          ],
        ),
      ),
    );
  }
}
