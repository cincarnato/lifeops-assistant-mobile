import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/assistant_controller.dart';
import '../models/agent_option.dart';

class AgentSelectorButton extends StatelessWidget {
  const AgentSelectorButton({super.key});

  @override
  Widget build(BuildContext context) {
    final agents = context.select((AssistantController c) => c.agents);
    final selectedId = context.select((AssistantController c) => c.selectedAgentIdentifier);
    final colorScheme = Theme.of(context).colorScheme;

    if (agents.isEmpty) return const SizedBox.shrink();

    final selectedAgent = agents.firstWhere(
      (a) => a.identifier == selectedId,
      orElse: () => agents.first,
    );

    return PopupMenuButton<AgentOption>(
      onSelected: (agent) {
        context.read<AssistantController>().selectAgent(agent.identifier);
      },
      offset: const Offset(0, 40),
      color: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: Color(0xFF00FFFF)),
      ),
      itemBuilder: (context) {
        return agents.map((agent) {
          return PopupMenuItem<AgentOption>(
            value: agent,
            child: Text(
              agent.identifier.toUpperCase(),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Color(0xFF00FFFF),
              ),
            ),
          );
        }).toList();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: colorScheme.primary.withOpacity(0.5)),
          borderRadius: BorderRadius.zero,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.terminal, size: 14, color: colorScheme.primary),
            const SizedBox(width: 6),
            Text(
              selectedAgent.identifier.toUpperCase(),
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: 12,
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
              ),
            ),
            Icon(Icons.arrow_drop_down, size: 18, color: colorScheme.primary),
          ],
        ),
      ),
    );
  }
}
