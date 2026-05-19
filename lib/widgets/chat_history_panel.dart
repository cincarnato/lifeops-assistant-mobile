import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controllers/assistant_controller.dart';
import '../models/chat_message.dart';

class ChatHistoryPanel extends StatelessWidget {
  const ChatHistoryPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final messages = context.select((AssistantController c) => c.messages);
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      color: colorScheme.surface, // Fondo explícito para evitar transparencia
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Text(
              'REGISTRO_DE_DATOS',
              style: TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: colorScheme.primary,
                shadows: [Shadow(color: colorScheme.primary, blurRadius: 8)],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                final isUser = message.role == MessageRole.user;
                final messageColor = isUser ? colorScheme.secondary : colorScheme.primary;

                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: messageColor.withOpacity(0.1),
                      border: Border.all(color: messageColor.withOpacity(0.5)),
                      borderRadius: BorderRadius.zero, // Estilo Cyberpunk (bordes rectos)
                    ),
                    child: Column(
                      crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(
                          message.content,
                          style: TextStyle(
                            fontSize: 15, 
                            color: messageColor,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          DateFormat('HH:mm:ss').format(message.createdAt),
                          style: TextStyle(
                            fontSize: 10, 
                            color: messageColor.withOpacity(0.6),
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                '[ CERRAR_LOG ]',
                style: TextStyle(
                  color: colorScheme.secondary,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
