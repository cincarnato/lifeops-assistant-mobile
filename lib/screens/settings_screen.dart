import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/assistant_controller.dart';
import '../models/lifeops_config.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _urlController;
  late TextEditingController _apiKeyController;

  @override
  void initState() {
    super.initState();
    final config = context.read<AssistantController>().config;
    _urlController = TextEditingController(text: config?.baseUrl ?? '');
    _apiKeyController = TextEditingController(text: config?.apiKey ?? '');
  }

  @override
  void dispose() {
    _urlController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  void _save(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      final config = LifeOpsConfig(
        baseUrl: _urlController.text.trim(),
        apiKey: _apiKeyController.text.trim(),
      );
      await context.read<AssistantController>().setConfig(config);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Configuración guardada')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _urlController,
                decoration: const InputDecoration(
                  labelText: 'URL Base',
                  hintText: 'https://lifeops.midominio.com',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Requerido';
                  if (!Uri.parse(value).isAbsolute) return 'URL inválida';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _apiKeyController,
                decoration: const InputDecoration(
                  labelText: 'API Key',
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Requerido';
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => _save(context),
                child: const Text('Guardar'),
              ),
              const Divider(height: 64),
              ListTile(
                title: const Text('Reiniciar sesión'),
                subtitle: const Text('Llama al endpoint de sesión y limpia el historial'),
                trailing: const Icon(Icons.refresh),
                onTap: () async {
                  await context.read<AssistantController>().startNewSession();
                  if (mounted) Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
