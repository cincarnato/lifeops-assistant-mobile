import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/assistant_controller.dart';

class AssistantInputBar extends StatefulWidget {
  const AssistantInputBar({super.key});

  @override
  State<AssistantInputBar> createState() => _AssistantInputBarState();
}

class _AssistantInputBarState extends State<AssistantInputBar> {
  final _controller = TextEditingController();

  void _send() {
    if (_controller.text.trim().isNotEmpty) {
      context.read<AssistantController>().sendMessage(_controller.text.trim());
      _controller.clear();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.select((AssistantController c) => c.state);
    final isProcessing = state == AssistantState.processing;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: TextStyle(
                color: colorScheme.primary,
                fontFamily: 'monospace',
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'INGRESAR_COMANDO...',
                hintStyle: TextStyle(color: colorScheme.primary.withOpacity(0.3)),
                filled: true,
                fillColor: colorScheme.surface.withOpacity(0.1),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: colorScheme.primary.withOpacity(0.5)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: colorScheme.secondary),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onSubmitted: (_) => _send(),
              enabled: !isProcessing,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: colorScheme.primary.withOpacity(0.5)),
            ),
            child: IconButton(
              icon: Icon(Icons.chevron_right, color: colorScheme.primary),
              onPressed: isProcessing ? null : _send,
            ),
          ),
        ],
      ),
    );
  }
}
