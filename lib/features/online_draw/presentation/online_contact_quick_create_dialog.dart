import 'package:flutter/material.dart';

import '../../../shared/utils/phone_input_formatter.dart';
import '../../participants/domain/phone_number.dart';

class OnlineRecipientContact {
  const OnlineRecipientContact({required this.name, required this.phoneE164});

  final String name;
  final String? phoneE164;
}

/// Collects an alternate recipient for this online draft without adding it to
/// the shared local contact registry.
class OnlineContactQuickCreateDialog extends StatefulWidget {
  const OnlineContactQuickCreateDialog({super.key});

  @override
  State<OnlineContactQuickCreateDialog> createState() =>
      _OnlineContactQuickCreateDialogState();
}

class _OnlineContactQuickCreateDialogState
    extends State<OnlineContactQuickCreateDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String? _phoneError;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final parsed = parsePhoneNumber(_phone.text);
    if (!parsed.isValid) {
      setState(() => _phoneError = parsed.error);
      return;
    }
    Navigator.of(context).pop(
      OnlineRecipientContact(
        name: _name.text.trim(),
        phoneE164: parsed.e164 == null || parsed.e164!.isEmpty
            ? null
            : parsed.e164,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Novo destinatário'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Este contato ficará somente neste rascunho online. Ele não será adicionado ao cadastro local compartilhado.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Nome do contato'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Informe o nome do contato.'
                  : null,
            ),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: const [PhoneNumberInputFormatter()],
              decoration: InputDecoration(
                labelText: 'WhatsApp (opcional)',
                hintText: '(11) 99999-9999',
                errorText: _phoneError,
              ),
              onChanged: (_) {
                if (_phoneError != null) setState(() => _phoneError = null);
              },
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
      FilledButton(onPressed: _save, child: const Text('Usar contato')),
    ],
  );
}
