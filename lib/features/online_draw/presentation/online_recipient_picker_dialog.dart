import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../shared/utils/br_format.dart';

enum OnlineRecipientSource {
  eventParticipant('Participante deste evento'),
  eventContact('Contato deste evento'),
  localContact('Cadastro local');

  const OnlineRecipientSource(this.label);
  final String label;
}

class OnlineRecipientCandidate {
  const OnlineRecipientCandidate({
    required this.name,
    required this.phone,
    required this.source,
    this.participantId,
  });

  final String name;
  final String phone;
  final OnlineRecipientSource source;
  final String? participantId;
}

/// Shows people from this online draft as well as previously saved contacts.
class OnlineRecipientPickerDialog extends StatefulWidget {
  const OnlineRecipientPickerDialog({super.key, required this.candidates});

  final List<OnlineRecipientCandidate> candidates;

  @override
  State<OnlineRecipientPickerDialog> createState() =>
      _OnlineRecipientPickerDialogState();
}

class _OnlineRecipientPickerDialogState
    extends State<OnlineRecipientPickerDialog> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final visible = widget.candidates
        .where(
          (candidate) =>
              candidate.name.toLowerCase().contains(query) ||
              candidate.phone.contains(query),
        )
        .toList(growable: false);
    return AlertDialog(
      title: const Text('Escolher quem receberá o link'),
      content: SizedBox(
        width: 520,
        height: math.min(420, MediaQuery.sizeOf(context).height * 0.55),
        child: Column(
          children: [
            TextField(
              controller: _search,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Buscar neste evento ou no cadastro local',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: visible.isEmpty
                  ? const Center(
                      child: Text(
                        'Nenhum contato encontrado. Você pode criar um novo contato no cartão do participante.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      itemCount: visible.length,
                      itemBuilder: (context, index) {
                        final candidate = visible[index];
                        final phone = candidate.phone.trim().isEmpty
                            ? 'Sem telefone · encaminhamento manual'
                            : formatPhoneForDisplay(candidate.phone);
                        return ListTile(
                          leading: Icon(
                            candidate.source ==
                                    OnlineRecipientSource.eventParticipant
                                ? Icons.person_outline
                                : Icons.contact_phone_outlined,
                          ),
                          title: Text(
                            candidate.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text('${candidate.source.label} · $phone'),
                          onTap: () => Navigator.of(context).pop(candidate),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }
}
