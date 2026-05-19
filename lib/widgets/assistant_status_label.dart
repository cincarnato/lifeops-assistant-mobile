import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/assistant_controller.dart';

class AssistantStatusLabel extends StatelessWidget {
  const AssistantStatusLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.select((AssistantController c) => c.state);
    final interimSpeech = context.select((AssistantController c) => c.interimSpeech);
    final colorScheme = Theme.of(context).colorScheme;

    if (state == AssistantState.listening && interimSpeech.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Text(
          interimSpeech.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            color: const Color(0xFFFF0055).withOpacity(0.8),
            letterSpacing: 1.5,
          ),
        ),
      );
    }

    final color = _getStatusColor(state, colorScheme);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildStatusIndicator(state, color),
        const SizedBox(width: 8),
        Text(
          _getStatusText(state).toUpperCase(),
          style: TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            fontSize: 13,
            color: color,
            shadows: [
              Shadow(color: color.withOpacity(0.5), blurRadius: 4),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusIndicator(AssistantState state, Color color) {
    if (state == AssistantState.idle) return const SizedBox.shrink();
    
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color, blurRadius: 6, spreadRadius: 1),
        ],
      ),
    );
  }

  String _getStatusText(AssistantState state) {
    switch (state) {
      case AssistantState.listening:
        return 'SISTEMA_ESCUCHANDO';
      case AssistantState.processing:
        return 'PROCESANDO_DATOS';
      case AssistantState.speaking:
        return 'EMITIENDO_VOZ';
      case AssistantState.error:
        return 'FALLO_SISTEMA';
      case AssistantState.idle:
      default:
        return 'SISTEMA_LISTO';
    }
  }

  Color _getStatusColor(AssistantState state, ColorScheme colorScheme) {
    switch (state) {
      case AssistantState.listening:
        return const Color(0xFFFF0055);
      case AssistantState.processing:
        return colorScheme.primary;
      case AssistantState.speaking:
        return const Color(0xFF00FF41);
      case AssistantState.error:
        return Colors.orangeAccent;
      case AssistantState.idle:
      default:
        return colorScheme.primary.withOpacity(0.5);
    }
  }
}
