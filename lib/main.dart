import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_settings_screen.dart';
import 'screens/player_hub_screen.dart';
import 'services/storage_service.dart';
import 'services/tmdb_service.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0A0C10),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final controller = AppController(StorageService(), TmdbService());
  await controller.init();

  runApp(CineLinkBdApp(controller: controller));
}

class CineLinkBdApp extends StatelessWidget {
  const CineLinkBdApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: controller.s.appName,
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.dark,
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0A0C10),
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFE11D48),
              secondary: Color(0xFFF59E0B),
              surface: Color(0xFF141821),
              onPrimary: Colors.white,
              onSurface: Color(0xFFF8FAFC),
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: const Color(0xFF0D1017),
              indicatorColor: const Color(0x33E11D48),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const IconThemeData(color: Color(0xFFE11D48));
                }
                return const IconThemeData(color: Color(0xFF94A3B8));
              }),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  );
                }
                return const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                );
              }),
            ),
          ),
          home: MainShell(controller: controller),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.controller.s;
    final screens = [
      HomeScreen(
        controller: widget.controller,
        onJumpToPlayer: () => setState(() => _tabIndex = 2),
        onJumpToExplore: () => setState(() => _tabIndex = 1),
      ),
      ExploreScreen(controller: widget.controller),
      PlayerHubScreen(controller: widget.controller),
      LibrarySettingsScreen(controller: widget.controller),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Color(0xFF1E2533), width: 1),
          ),
        ),
        child: NavigationBar(
          height: 68,
          selectedIndex: _tabIndex,
          onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: s.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.explore_outlined),
              selectedIcon: const Icon(Icons.explore_rounded),
              label: s.navExplore,
            ),
            NavigationDestination(
              icon: const Icon(Icons.play_circle_outline_rounded),
              selectedIcon: const Icon(Icons.play_circle_rounded),
              label: s.navPlayer,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bookmarks_outlined),
              selectedIcon: const Icon(Icons.bookmarks_rounded),
              label: s.navLibrary,
            ),
          ],
        ),
      ),
    );
  }
}
