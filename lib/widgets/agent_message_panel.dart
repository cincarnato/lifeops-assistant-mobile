import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/assistant_controller.dart';
import '../models/chat_message.dart';

class AgentMessagePanel extends StatelessWidget {
  const AgentMessagePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AssistantController>();
    final messages = controller.messages;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final assistantMessage = messages.reversed.firstWhere(
      (m) => m.role == MessageRole.assistant,
      orElse: () => ChatMessage(role: MessageRole.assistant, content: ''),
    );

    final String content = assistantMessage.content;
    
    if (content.isEmpty) {
      return const SizedBox.shrink();
    }

    double fontSize;
    if (content.length < 30) {
      fontSize = 26; 
    } else if (content.length < 70) {
      fontSize = 20;
    } else if (content.length < 150) {
      fontSize = 17;
    } else {
      fontSize = 14;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        // En modo claro usamos un poco más de opacidad para que no se pierda el efecto
        color: isDark ? colorScheme.surface.withOpacity(0.4) : colorScheme.surface.withOpacity(0.8),
        border: Border.all(color: colorScheme.primary.withOpacity(0.6), width: 1.5),
        borderRadius: BorderRadius.zero,
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withOpacity(isDark ? 0.1 : 0.05),
            blurRadius: 10,
            spreadRadius: 2,
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            content,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w400,
              fontFamily: 'monospace',
              color: colorScheme.primary,
              letterSpacing: 1.1,
              height: 1.4,
              shadows: [
                Shadow(
                  color: colorScheme.primary.withOpacity(isDark ? 0.8 : 0.3),
                  blurRadius: isDark ? 6 : 2,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 30, height: 1, color: colorScheme.secondary.withOpacity(0.5)),
              const SizedBox(width: 10),
              Container(width: 4, height: 4, color: colorScheme.primary),
              const SizedBox(width: 10),
              Container(width: 30, height: 1, color: colorScheme.secondary.withOpacity(0.5)),
            ],
          )
        ],
      ),
    );
  }
}
