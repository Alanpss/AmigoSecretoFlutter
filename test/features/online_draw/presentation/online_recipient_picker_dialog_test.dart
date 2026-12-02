import 'package:amigo_secreto/features/online_draw/presentation/online_recipient_picker_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('mostra participantes do evento e permite escolher um vínculo', (
    tester,
  ) async {
    OnlineRecipientCandidate? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                selected = await showDialog<OnlineRecipientCandidate>(
                  context: context,
                  builder: (_) => const OnlineRecipientPickerDialog(
                    candidates: [
                      OnlineRecipientCandidate(
                        name: 'Ana Teste',
                        phone: '(11) 99999-0001',
                        source: OnlineRecipientSource.eventParticipant,
                        participantId: 'participant-1',
                      ),
                      OnlineRecipientCandidate(
                        name: 'Bruno Teste',
                        phone: '',
                        source: OnlineRecipientSource.eventContact,
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Teste'), findsOneWidget);
    expect(
      find.text('Participante deste evento · (11) 99999-0001'),
      findsOneWidget,
    );
    expect(find.text('Bruno Teste'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Ana');
    await tester.pumpAndSettle();
    expect(find.text('Ana Teste'), findsOneWidget);
    expect(find.text('Bruno Teste'), findsNothing);

    await tester.tap(find.text('Ana Teste'));
    await tester.pumpAndSettle();
    expect(selected?.participantId, 'participant-1');
  });

  testWidgets('explica o estado vazio em tela estreita', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: OnlineRecipientPickerDialog(candidates: [])),
      ),
    );
    expect(find.textContaining('Nenhum contato encontrado'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
