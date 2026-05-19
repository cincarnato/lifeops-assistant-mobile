import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/assistant_controller.dart';
import '../models/lifeops_config.dart';

class LifeOpsSetupScreen extends StatefulWidget {
  const LifeOpsSetupScreen({super.key});

  @override
  State<LifeOpsSetupScreen> createState() => _LifeOpsSetupScreenState();
}

class _LifeOpsSetupScreenState extends State<LifeOpsSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  final _apiKeyController = TextEditingController();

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
        Navigator.of(context).pushReplacementNamed('/assistant');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurar LifeOps')),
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
            ],
          ),
        ),
      ),
    );
  }
}
