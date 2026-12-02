import 'dart:async';

import 'package:amigo_secreto/features/online_draw/data/online_draw_client.dart';
import 'package:amigo_secreto/features/online_draw/presentation/online_reveal_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('mostra carregamento e depois somente o resultado individual', (
    tester,
  ) async {
    final result = Completer<OnlineResult?>();
    await tester.pumpWidget(
      MaterialApp(
        home: OnlineRevealPage(
          token: 'token-ficticio',
          loadResult: (_) => result.future,
        ),
      ),
    );

    expect(find.text('Abrindo seu resultado'), findsOneWidget);
    expect(
      find.text('Estamos verificando seu link individual. Só um instante.'),
      findsOneWidget,
    );

    result.complete(
      const OnlineResult(
        participantName: 'Participante Fictício',
        receiverName: 'Destinatário Fictício',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Você tirou'), findsOneWidget);
    expect(find.text('Destinatário Fictício'), findsOneWidget);
    expect(find.text('Participante Fictício'), findsNothing);
    expect(find.textContaining('Guarde este link'), findsOneWidget);
    expect(find.textContaining('Evite compartilhar o link'), findsOneWidget);
  });

  testWidgets('link inválido ou revogado não mostra qualquer resultado', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: OnlineRevealPage(
          token: 'token-invalido-ficticio',
          loadResult: (_) async => null,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Este link não está disponível'), findsOneWidget);
    expect(
      find.textContaining('incorreto ou ter sido revogado'),
      findsOneWidget,
    );
    expect(find.text('Você tirou'), findsNothing);
  });

  testWidgets('falha temporária permite tentar novamente', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: OnlineRevealPage(
          token: 'token-temporario-ficticio',
          loadResult: (_) async {
            attempts++;
            if (attempts == 1) {
              throw const OnlineDrawServiceUnavailableException();
            }
            return const OnlineResult(
              participantName: 'Participante Fictício',
              receiverName: 'Resultado Fictício',
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível carregar agora'), findsOneWidget);
    expect(find.text('Este link não está disponível'), findsNothing);
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('Resultado Fictício'), findsOneWidget);
  });
}
