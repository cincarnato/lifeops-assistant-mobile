import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/assistant_controller.dart';

class PressToTalkButton extends StatelessWidget {
  const PressToTalkButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AssistantController>();
    final isListening = controller.state == AssistantState.listening;
    final isProcessing = controller.state == AssistantState.processing;
    final isSpeaking = controller.state == AssistantState.speaking;
    final colorScheme = Theme.of(context).colorScheme;

    Color buttonColor;
    if (isListening) {
      buttonColor = const Color(0xFFFF0055); // Neon Pink/Red
    } else if (isProcessing || isSpeaking) {
      buttonColor = colorScheme.secondary.withOpacity(0.5);
    } else {
      buttonColor = colorScheme.primary;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: GestureDetector(
        onLongPressStart: (_) => controller.startListening(),
        onLongPressEnd: (_) => controller.stopListening(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: double.infinity,
          height: 70,
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border.all(
              color: buttonColor,
              width: 2,
            ),
            borderRadius: BorderRadius.zero, // Cyberpunk often uses sharp edges
            boxShadow: [
              BoxShadow(
                color: buttonColor.withOpacity(0.3),
                blurRadius: isListening ? 20 : 10,
                spreadRadius: isListening ? 4 : 1,
              ),
            ],
          ),
          child: Stack(
            children: [
              // Decorative corner elements
              Positioned(
                top: 0, left: 0,
                child: Container(width: 10, height: 10, color: buttonColor),
              ),
              Positioned(
                bottom: 0, right: 0,
                child: Container(width: 10, height: 10, color: buttonColor),
              ),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isListening ? Icons.settings_voice : Icons.mic_none,
                      size: 28,
                      color: buttonColor,
                    ),
                    const SizedBox(width: 16),
                    Text(
                      isListening ? 'ESCUCHANDO...' : 'MANTENER PARA HABLAR',
                      style: TextStyle(
                        color: buttonColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.0,
                        fontFamily: 'monospace',
                        shadows: [
                          Shadow(color: buttonColor, blurRadius: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
