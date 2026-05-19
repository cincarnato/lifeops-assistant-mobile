import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/assistant_controller.dart';
import 'services/lifeops_config_storage.dart';
import 'services/lifeops_api_client.dart';
import 'services/agent_service.dart';
import 'services/speech_service.dart';
import 'services/text_to_speech_service.dart';
import 'screens/lifeops_setup_screen.dart';
import 'screens/assistant_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Services
  final configStorage = LifeOpsConfigStorage();
  final apiClient = LifeOpsApiClient(configStorage);
  final agentService = AgentService(apiClient);
  final speechService = SpeechService();
  final ttsService = TextToSpeechService();

  // Check if already configured
  final initialConfig = await configStorage.getConfig();
  final bool isConfigured = initialConfig != null && initialConfig.isValid;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AssistantController(
            configStorage,
            agentService,
            speechService,
            ttsService,
          ),
        ),
      ],
      child: MyApp(isConfigured: isConfigured),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isConfigured;

  const MyApp({super.key, required this.isConfigured});

  @override
  Widget build(BuildContext context) {
    // Escuchamos el themeMode del controlador
    final themeMode = context.select((AssistantController c) => c.themeMode);

    // Definición de colores Cyberpunk
    const neonCyan = Color(0xFF00FFFF);
    const neonMagenta = Color(0xFFFF00FF);
    const darkBg = Color(0xFF0B0E14);
    const surfaceColor = Color(0xFF1A1D23);
    
    // Colores para Modo Claro (Tech Light)
    const lightBg = Color(0xFFF0F2F5); // Gris platino suave, no blanco brillante
    const lightSurface = Colors.white;
    const lightPrimary = Color(0xFF008080); // Teal más oscuro para contraste
    const lightSecondary = Color(0xFF9C27B0); // Magenta oscuro

    return MaterialApp(
      title: 'LifeOps Assistant',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: lightBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: neonCyan,
          brightness: Brightness.light,
          primary: lightPrimary,
          secondary: lightSecondary,
          surface: lightSurface,
          background: lightBg,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: lightBg,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: lightPrimary),
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: lightSurface,
          border: OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.black12),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: lightPrimary, width: 2),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: Colors.black12,
          thickness: 1,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkBg,
        colorScheme: const ColorScheme.dark(
          primary: neonCyan,
          secondary: neonMagenta,
          surface: surfaceColor,
          background: darkBg,
          onPrimary: Colors.black,
          onSecondary: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: darkBg,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: neonCyan,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            shadows: [
              Shadow(color: neonCyan, blurRadius: 10),
            ],
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white70),
          bodyMedium: TextStyle(color: Colors.white60),
          titleLarge: TextStyle(color: neonCyan, fontWeight: FontWeight.bold),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: neonCyan,
            side: const BorderSide(color: neonCyan, width: 2),
            shadowColor: neonCyan.withOpacity(0.5),
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(0), // Bordes rectos para look tech
            ),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: neonCyan,
          thickness: 1,
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: neonCyan, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: neonMagenta, width: 2),
          ),
          labelStyle: TextStyle(color: neonCyan),
        ),
      ),
      initialRoute: isConfigured ? '/assistant' : '/setup',
      routes: {
        '/setup': (context) => const LifeOpsSetupScreen(),
        '/assistant': (context) => const AssistantScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
