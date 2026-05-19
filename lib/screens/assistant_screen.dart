import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/assistant_controller.dart';
import '../widgets/agent_visual.dart';
import '../widgets/agent_message_panel.dart';
import '../widgets/press_to_talk_button.dart';
import '../widgets/assistant_status_label.dart';
import '../widgets/assistant_input_bar.dart';
import '../widgets/chat_history_panel.dart';
import '../widgets/agent_selector_button.dart';

class AssistantScreen extends StatelessWidget {
  const AssistantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select((AssistantController c) => c.themeMode);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          'LIFEOPS',
          style: TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            fontSize: 18,
            color: colorScheme.primary,
            shadows: [
              Shadow(color: colorScheme.primary.withOpacity(0.7), blurRadius: 10),
            ],
          ),
        ),
        actions: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 4),
            child: AgentSelectorButton(),
          ),
          _buildCyberIconButton(
            context,
            icon: themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
            onPressed: () => context.read<AssistantController>().toggleTheme(),
            tooltip: 'MODO_VISUAL',
            color: colorScheme.primary,
          ),
          _buildCyberIconButton(
            context,
            icon: Icons.history,
            onPressed: () => _showHistory(context),
            tooltip: 'LOGS_SISTEMA',
            color: colorScheme.primary,
          ),
          _buildCyberIconButton(
            context,
            icon: Icons.settings,
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            tooltip: 'CONFIG_CORE',
            color: colorScheme.primary,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Panel Superior: Visual y Mensaje
            Expanded(
              flex: 3,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    const AgentVisual(),
                    const SizedBox(height: 10),
                    const AgentMessagePanel(),
                    const SizedBox(height: 10),
                    _buildQuickActions(context),
                  ],
                ),
              ),
            ),
            
            const Divider(height: 1),
            
            // Panel Inferior: Interacción
            Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const AssistantStatusLabel(),
                  const SizedBox(height: 10),
                  const PressToTalkButton(),
                  const SizedBox(height: 10),
                  const AssistantInputBar(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCyberIconButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onPressed,
    required Color color,
    String? tooltip,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.4), width: 1),
        color: color.withOpacity(0.05),
      ),
      child: IconButton(
        icon: Icon(icon, color: color, size: 18),
        onPressed: onPressed,
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final controller = context.watch<AssistantController>();
    final colorScheme = Theme.of(context).colorScheme;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildCyberIconButton(
          context,
          icon: controller.isTtsEnabled ? Icons.volume_up : Icons.volume_off,
          color: controller.isTtsEnabled ? colorScheme.primary : colorScheme.primary.withOpacity(0.3),
          onPressed: () => controller.toggleTts(),
          tooltip: 'VOZ_SISTEMA',
        ),
        if (controller.state == AssistantState.speaking) ...[
          const SizedBox(width: 10),
          _buildCyberIconButton(
            context,
            icon: Icons.stop_circle_outlined,
            color: colorScheme.secondary,
            onPressed: () => controller.stopSpeaking(),
            tooltip: 'SILENCIAR',
          ),
        ],
      ],
    );
  }

  void _showHistory(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      builder: (context) => const FractionallySizedBox(
        heightFactor: 0.8,
        child: ChatHistoryPanel(),
      ),
    );
  }
}
