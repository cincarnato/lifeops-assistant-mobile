import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:lifeops_assistant_mobile/main.dart';
import 'package:lifeops_assistant_mobile/controllers/assistant_controller.dart';
import 'package:lifeops_assistant_mobile/services/lifeops_config_storage.dart';
import 'package:lifeops_assistant_mobile/services/lifeops_api_client.dart';
import 'package:lifeops_assistant_mobile/services/agent_service.dart';
import 'package:lifeops_assistant_mobile/services/speech_service.dart';
import 'package:lifeops_assistant_mobile/services/text_to_speech_service.dart';

void main() {
  testWidgets('LifeOps Setup Screen Smoke Test', (WidgetTester tester) async {
    // Inicialización mínima para el test
    final configStorage = LifeOpsConfigStorage();
    final apiClient = LifeOpsApiClient(configStorage);
    final agentService = AgentService(apiClient);
    final speechService = SpeechService();
    final ttsService = TextToSpeechService();

    await tester.pumpWidget(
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
        child: const MyApp(isConfigured: false),
      ),
    );

    // Verificar que aparece el título de configuración inicial
    expect(find.text('Configurar LifeOps'), findsOneWidget);
  });
}
