import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:online_draw_server/online_draw_server.dart';
import 'package:test/test.dart';

void main() {
  group('OnlineDrawService.auditDraw', () {
    late _AuditStore store;
    late OnlineDrawService service;

    setUp(() {
      store = _AuditStore();
      service = OnlineDrawService(
        store: store,
        publicBaseUrl: 'https://draw.example',
        tokenFactory: () => _token('generated'),
      );
    });

    test('confere IDs, resultados legados e status de cada link', () async {
      final tokens = [
        'token-p1',
        'token-p2',
        'token-p3',
      ].map(_token).toList(growable: false);
      store.seed(
        eventId: 'audit-event',
        ownerUid: 'owner-1',
        pairingRevision: 7,
        resultsByTokenHash: {
          _hash(tokens[0]): _result('audit-event', 'p1', 'p2', 'Pessoa B'),
          // Legacy documents have no receiverId and can be reconciled only
          // when exactly one roster member has this name.
          _hash(tokens[1]): _result('audit-event', 'p2', null, 'Pessoa C'),
          _hash(tokens[2]): _result('audit-event', 'p3', 'p1', 'Pessoa A'),
        },
      );
      store.unverifiedHashes.add(_hash(tokens[2]));

      final audit = await service.auditDraw(
        eventId: 'audit-event',
        ownerUid: 'owner-1',
        pairingRevision: 7,
        participants: const [
          OnlineAuditParticipant(id: 'p1', name: 'Pessoa A'),
          OnlineAuditParticipant(id: 'p2', name: 'Pessoa B'),
          OnlineAuditParticipant(id: 'p3', name: 'Pessoa C'),
        ],
        links: [
          OnlineAuditLink(participantId: 'p1', token: tokens[0]),
          OnlineAuditLink(participantId: 'p2', token: tokens[1]),
          OnlineAuditLink(participantId: 'p3', token: tokens[2]),
        ],
      );

      expect(audit.assignments, hasLength(2));
      expect(
        audit.assignments.map(
          (value) => (value.participantId, value.receiverId),
        ),
        containsAll([('p1', 'p2'), ('p2', 'p3')]),
      );
      expect(audit.links.map((value) => value.status), [
        'valid',
        'valid',
        'not_verified',
      ]);
      expect(audit.serverLinkCount, 3);
      expect(audit.unmatchedServerLinkCount, 0);
    });

    test(
      'não adivinha resultado legado quando o nome está duplicado',
      () async {
        final token = _token('legacy');
        store.seed(
          eventId: 'legacy-event',
          ownerUid: 'owner-1',
          pairingRevision: 2,
          resultsByTokenHash: {
            _hash(token): _result(
              'legacy-event',
              'giver',
              null,
              'Nome repetido',
              revision: 2,
            ),
          },
        );

        final audit = await service.auditDraw(
          eventId: 'legacy-event',
          ownerUid: 'owner-1',
          pairingRevision: 2,
          participants: const [
            OnlineAuditParticipant(id: 'giver', name: 'Pessoa que sorteou'),
            OnlineAuditParticipant(id: 'receiver-a', name: 'Nome repetido'),
            OnlineAuditParticipant(id: 'receiver-b', name: 'Nome repetido'),
          ],
          links: [OnlineAuditLink(participantId: 'giver', token: token)],
        );

        expect(audit.assignments.single.receiverId, isNull);
      },
    );

    test('falha para evento de outra conta ou revisão desatualizada', () async {
      store.seed(
        eventId: 'owned-event',
        ownerUid: 'owner-1',
        pairingRevision: 3,
        resultsByTokenHash: const {},
      );

      await expectLater(
        service.auditDraw(
          eventId: 'owned-event',
          ownerUid: 'owner-2',
          pairingRevision: 3,
          participants: const [OnlineAuditParticipant(id: 'p1', name: 'P1')],
          links: const [],
        ),
        throwsA(isA<OnlineDrawAccessException>()),
      );
      await expectLater(
        service.auditDraw(
          eventId: 'owned-event',
          ownerUid: 'owner-1',
          pairingRevision: 2,
          participants: const [OnlineAuditParticipant(id: 'p1', name: 'P1')],
          links: const [],
        ),
        throwsA(isA<OnlineDrawConflictException>()),
      );
    });

    test('audita 200 participantes sem perder links ou atribuições', () async {
      final participants = [
        for (var index = 0; index < 200; index++)
          OnlineAuditParticipant(id: 'p$index', name: 'Pessoa $index'),
      ];
      final tokens = [
        for (var index = 0; index < 200; index++) _token('token-$index'),
      ];
      store.seed(
        eventId: 'large-event',
        ownerUid: 'owner-1',
        pairingRevision: 9,
        resultsByTokenHash: {
          for (var index = 0; index < 200; index++)
            _hash(tokens[index]): _result(
              'large-event',
              'p$index',
              'p${(index + 1) % 200}',
              'Pessoa ${(index + 1) % 200}',
              revision: 9,
            ),
        },
      );

      final audit = await service.auditDraw(
        eventId: 'large-event',
        ownerUid: 'owner-1',
        pairingRevision: 9,
        participants: participants,
        links: [
          for (var index = 0; index < 200; index++)
            OnlineAuditLink(participantId: 'p$index', token: tokens[index]),
        ],
      );

      expect(audit.assignments, hasLength(200));
      expect(audit.links, hasLength(200));
      expect(audit.links.every((value) => value.status == 'valid'), isTrue);
      expect(audit.serverLinkCount, 200);
      expect(audit.unmatchedServerLinkCount, 0);
    });
  });

  group('endpoint de auditoria', () {
    late _AuditStore store;
    late OnlineDrawHttpServer server;
    late Uri baseUri;

    setUp(() async {
      store = _AuditStore();
      var tokenIndex = 0;
      final service = OnlineDrawService(
        store: store,
        publicBaseUrl: 'https://draw.example',
        tokenFactory: () => _token('api-link-${++tokenIndex}'),
      );
      server = OnlineDrawHttpServer(
        OnlineDrawApi(
          service: service,
          store: store,
          authenticator: _FakeAuthenticator(),
        ),
      );
      baseUri = await server.start(port: 0);
    });

    tearDown(() => server.close());

    test('exige login, posse e revisão atual do evento', () async {
      final client = HttpClient();
      final body = _auditBody(const [], const []);
      final unauthenticated = await _post(
        client,
        baseUri.resolve('/v1/events/event-a/audit'),
        body,
      );
      expect(unauthenticated.statusCode, HttpStatus.unauthorized);

      store.seed(
        eventId: 'event-a',
        ownerUid: 'owner-1',
        pairingRevision: 4,
        resultsByTokenHash: const {},
      );
      final forbidden = await _post(
        client,
        baseUri.resolve('/v1/events/event-a/audit'),
        body,
        token: 'other',
      );
      expect(forbidden.statusCode, HttpStatus.forbidden);

      final conflict = await _post(
        client,
        baseUri.resolve('/v1/events/event-a/audit'),
        _auditBody(
          const [
            {'id': 'p1', 'name': 'Pessoa Ficticia'},
          ],
          const [],
          revision: 3,
        ),
        token: 'valid',
      );
      expect(conflict.statusCode, HttpStatus.conflict);
      client.close(force: true);
    });

    test(
      'devolve apenas IDs e status, distingue link revogado e rede',
      () async {
        final client = HttpClient();
        final draw = await _post(
          client,
          baseUri.resolve('/v1/events/audit-draw/draw'),
          {
            'pairingRevision': 1,
            'participants': [
              {
                'id': 'p1',
                'name': 'Nome Privado A',
                'recipientName': 'Nome Privado A',
              },
              {
                'id': 'p2',
                'name': 'Nome Privado B',
                'recipientName': 'Contato Privado',
              },
            ],
            'groups': [],
          },
          token: 'valid',
        );
        expect(draw.statusCode, HttpStatus.created);
        final drawData = jsonDecode(draw.body) as Map<String, dynamic>;
        final drawLinks = drawData['links'] as List;
        final auditLinks = [
          for (final value in drawLinks)
            {
              'participantId': value['participantId'],
              'token': Uri.parse(value['url'] as String).fragment
                  .split('/')
                  .last,
            },
        ];
        final requestBody = _auditBody(
          const [
            {'id': 'p1', 'name': 'Nome Privado A'},
            {'id': 'p2', 'name': 'Nome Privado B'},
          ],
          auditLinks,
          revision: 1,
        );
        final response = await _post(
          client,
          baseUri.resolve('/v1/events/audit-draw/audit'),
          requestBody,
          token: 'valid',
        );
        expect(response.statusCode, HttpStatus.ok);
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        expect(data['assignments'], hasLength(2));
        expect(data['links'], everyElement(containsPair('status', 'valid')));
        expect(data.toString(), isNot(contains('Nome Privado')));
        expect(data.toString(), isNot(contains('receiverName')));
        expect(data.toString(), isNot(contains('token')));

        final firstLink = auditLinks.first;
        final firstToken = firstLink['token']! as String;
        await store.revokeToken(_hash(firstToken));
        store.unverifiedHashes.add(_hash(auditLinks.last['token']! as String));
        final afterRevoke = await _post(
          client,
          baseUri.resolve('/v1/events/audit-draw/audit'),
          requestBody,
          token: 'valid',
        );
        final statuses = (jsonDecode(afterRevoke.body) as Map)['links'] as List;
        expect(statuses.first['status'], 'missing_or_revoked');
        expect(statuses.last['status'], 'not_verified');
        client.close(force: true);
      },
    );

    test('pedido malformado retorna 400 sem expor detalhes', () async {
      store.seed(
        eventId: 'event-a',
        ownerUid: 'owner-1',
        pairingRevision: 1,
        resultsByTokenHash: const {},
      );
      final client = HttpClient();
      final response = await _post(
        client,
        baseUri.resolve('/v1/events/event-a/audit'),
        _auditBody(const [
          {'id': 'same', 'name': 'Pessoa A'},
          {'id': 'same', 'name': 'Pessoa B'},
        ], const []),
        token: 'valid',
      );
      expect(response.statusCode, HttpStatus.badRequest);
      expect(jsonDecode(response.body), {'error': 'invalid_request'});
      client.close(force: true);
    });
  });
}

Map<String, Object?> _auditBody(
  List<Map<String, Object?>> participants,
  List<Map<String, Object?>> links, {
  int revision = 4,
}) => {
  'pairingRevision': revision,
  'participants': participants,
  'links': links,
};

StoredDrawResult _result(
  String eventId,
  String participantId,
  String? receiverId,
  String receiverName, {
  int revision = 7,
}) => StoredDrawResult(
  eventId: eventId,
  pairingRevision: revision,
  participantId: participantId,
  participantName: 'Nome do participante',
  receiverId: receiverId,
  receiverName: receiverName,
);

String _token(String value) => value.padRight(40, 'x');
String _hash(String value) => sha256.convert(utf8.encode(value)).toString();

class _FakeAuthenticator implements OrganizerAuthenticator {
  @override
  Future<String?> authenticate(String? bearerToken) async =>
      switch (bearerToken) {
        'valid' => 'owner-1',
        'other' => 'owner-2',
        _ => null,
      };
}

class _AuditStore implements OnlineDrawStore, OnlineDrawAuditStore {
  final Map<String, String> owners = {};
  final Map<String, StoredDrawResult> results = {};
  final Map<String, Set<String>> hashesByEvent = {};
  final Map<String, int> revisions = {};
  final Set<String> unverifiedHashes = {};

  void seed({
    required String eventId,
    required String ownerUid,
    required int pairingRevision,
    required Map<String, StoredDrawResult> resultsByTokenHash,
  }) {
    owners[eventId] = ownerUid;
    revisions[eventId] = pairingRevision;
    hashesByEvent[eventId] = resultsByTokenHash.keys.toSet();
    results.addAll(resultsByTokenHash);
  }

  @override
  Future<bool> claimEvent({
    required String eventId,
    required String ownerUid,
  }) async {
    final owner = owners.putIfAbsent(eventId, () => ownerUid);
    return owner == ownerUid;
  }

  @override
  Future<bool> isEventOwnedBy({
    required String eventId,
    required String ownerUid,
  }) async => owners[eventId] == ownerUid;

  @override
  Future<void> saveDraw({
    required String eventId,
    required int pairingRevision,
    required Map<String, StoredDrawResult> resultsByTokenHash,
  }) async {
    results.removeWhere((_, result) => result.eventId == eventId);
    results.addAll(resultsByTokenHash);
    hashesByEvent[eventId] = resultsByTokenHash.keys.toSet();
    revisions[eventId] = pairingRevision;
  }

  @override
  Future<OnlineDrawAuditSnapshot?> loadAuditSnapshot({
    required String eventId,
    required String ownerUid,
  }) async {
    if (owners[eventId] != ownerUid) return null;
    final hashes = hashesByEvent[eventId] ?? const <String>{};
    return OnlineDrawAuditSnapshot(
      pairingRevision: revisions[eventId] ?? 0,
      linkHashes: hashes,
      lookups: [
        for (final hash in hashes)
          if (unverifiedHashes.contains(hash))
            StoredAuditLinkLookup(tokenHash: hash, status: 'unverified')
          else if (results[hash] case final result?)
            StoredAuditLinkLookup(
              tokenHash: hash,
              status: 'found',
              result: result,
            )
          else
            StoredAuditLinkLookup(tokenHash: hash, status: 'missing'),
      ],
    );
  }

  @override
  Future<StoredDrawResult?> findResultByTokenHash(String tokenHash) async =>
      results[tokenHash];

  @override
  Future<void> revokeToken(String tokenHash) async => results.remove(tokenHash);

  @override
  Future<bool> deleteEvent({
    required String eventId,
    required String ownerUid,
  }) async {
    if (owners[eventId] != ownerUid) return false;
    owners.remove(eventId);
    hashesByEvent.remove(eventId);
    revisions.remove(eventId);
    results.removeWhere((_, result) => result.eventId == eventId);
    return true;
  }
}

Future<_Response> _post(
  HttpClient client,
  Uri uri,
  Object body, {
  String? token,
}) async {
  final request = await client.postUrl(uri);
  request.headers.contentType = ContentType.json;
  if (token != null) {
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
  }
  request.write(jsonEncode(body));
  final response = await request.close();
  return _Response(
    response.statusCode,
    await response.transform(utf8.decoder).join(),
  );
}

class _Response {
  const _Response(this.statusCode, this.body);
  final int statusCode;
  final String body;
}
