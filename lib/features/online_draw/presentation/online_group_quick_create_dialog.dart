import 'package:flutter/material.dart';

import '../../groups/domain/group.dart';

class OnlineGroupDefinition {
  const OnlineGroupDefinition({
    required this.name,
    required this.type,
    required this.restrictionEnabled,
  });

  final String name;
  final GroupType type;
  final bool restrictionEnabled;
}

/// Returns group settings without writing to the local event database.
class OnlineGroupQuickCreateDialog extends StatefulWidget {
  const OnlineGroupQuickCreateDialog({super.key});

  @override
  State<OnlineGroupQuickCreateDialog> createState() =>
      _OnlineGroupQuickCreateDialogState();
}

class _OnlineGroupQuickCreateDialogState
    extends State<OnlineGroupQuickCreateDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  GroupType _type = GroupType.family;
  bool _restrictionEnabled = true;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      OnlineGroupDefinition(
        name: _nameController.text.trim(),
        type: _type,
        restrictionEnabled: _restrictionEnabled,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Criar grupo online'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'O formulário do participante continuará aberto. O grupo será '
              'salvo no rascunho deste evento online.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 80,
              decoration: const InputDecoration(labelText: 'Nome do grupo'),
              validator: (value) {
                final name = value?.trim() ?? '';
                if (name.isEmpty) return 'Informe o nome do grupo.';
                if (name.length > 80) return 'Use até 80 caracteres.';
                return null;
              },
            ),
            DropdownButtonFormField<GroupType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Tipo de grupo'),
              items: [
                for (final type in GroupType.values)
                  DropdownMenuItem(value: type, child: Text(type.label)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _type = value);
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Impedir sorteios dentro do grupo'),
              subtitle: const Text(
                'Ative para impedir que integrantes tirem uns aos outros.',
              ),
              value: _restrictionEnabled,
              onChanged: (value) => setState(() => _restrictionEnabled = value),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _save, child: const Text('Criar grupo')),
    ],
  );
}
