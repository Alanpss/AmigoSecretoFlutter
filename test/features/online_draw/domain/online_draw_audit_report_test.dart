import 'dart:convert';

import 'package:amigo_secreto/features/online_draw/data/online_draw_client.dart';
import 'package:amigo_secreto/features/online_draw/domain/online_draw_audit_report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const builder = OnlineDrawAuditReportBuilder();

  test('pseudonimiza pessoas e contatos e valida pares, grupos e links', () {
    final fixture = _fixture();
    final report = builder.build(
      snapshot: fixture.snapshot,
      localLinks: fixture.links,
      serverAudit: fixture.audit,
      pairingRevision: 4,
      snapshotSource: 'captured_at_draw',
      currentDraftChangedSinceDraw: false,
      hostingStatus: 'reachable',
      generatedAt: DateTime.utc(2026, 12, 2),
    );
    final serialized = jsonEncode(report);
    final summary = report['summary']! as Map<String, Object?>;

    expect(summary['status'], 'pass');
    expect(summary['activeParticipants'], 3);
    expect(summary['inactiveParticipants'], 1);
    expect(summary['validLinks'], 3);
    expect(report['participants'], hasLength(4));
    expect(report['assignments'], hasLength(3));
    expect(report['linkOrigins'], ['https://draw.example']);
    expect(serialized, contains('P001'));
    expect(serialized, contains('C001'));
    for (final privateValue in [
      'id-private-1',
      'id-private-2',
      'id-private-3',
      'id-private-4',
      'Alex Example',
      'Bruno Example',
      'Responsavel Example',
      '+5511999990001',
      '+5511999990002',
      '+5511999990003',
      'BearerTokenForParticipant',
    ]) {
      expect(serialized, isNot(contains(privateValue)));
    }
  });

  test('nomes duplicados continuam sendo participantes distintos', () {
    final fixture = _fixture();
    final report = builder.build(
      snapshot: fixture.snapshot,
      localLinks: fixture.links,
      serverAudit: fixture.audit,
      pairingRevision: 4,
      snapshotSource: 'captured_at_draw',
      currentDraftChangedSinceDraw: false,
      hostingStatus: 'reachable',
    );
    final participants = report['participants']! as List;
    final assignments = report['assignments']! as List;

    expect(participants[0]['ref'], 'P001');
    expect(participants[2]['ref'], 'P003');
    expect(participants[0]['ref'], isNot(participants[2]['ref']));
    expect(
      assignments,
      contains(
        predicate<Map>(
          (value) =>
              value['participantRef'] == 'P001' && value['resultRef'] == 'P002',
        ),
      ),
    );
    expect(
      assignments,
      contains(
        predicate<Map>(
          (value) =>
              value['participantRef'] == 'P003' && value['resultRef'] == 'P001',
        ),
      ),
    );
  });

  test(
    'link revogado resulta em falha e falha parcial fica não verificada',
    () {
      final fixture = _fixture();
      final revokedAudit = _withLinkStatus(
        fixture.audit,
        'id-private-2',
        'missing_or_revoked',
      );
      final revoked = builder.build(
        snapshot: fixture.snapshot,
        localLinks: fixture.links,
        serverAudit: revokedAudit,
        pairingRevision: 4,
        snapshotSource: 'captured_at_draw',
        currentDraftChangedSinceDraw: false,
        hostingStatus: 'reachable',
      );
      final revokedSummary = revoked['summary']! as Map<String, Object?>;
      expect(revokedSummary['status'], 'fail');
      expect(revokedSummary['invalidLinks'], 1);

      final partial = builder.build(
        snapshot: fixture.snapshot,
        localLinks: fixture.links,
        serverAudit: _withLinkStatus(
          fixture.audit,
          'id-private-2',
          'not_verified',
        ),
        pairingRevision: 4,
        snapshotSource: 'reconstructed',
        currentDraftChangedSinceDraw: true,
        hostingStatus: 'not_verified',
      );
      final partialSummary = partial['summary']! as Map<String, Object?>;
      expect(partialSummary['status'], 'warning');
      expect(partialSummary['invalidLinks'], 0);
      expect(partialSummary['notVerifiedLinks'], 1);
    },
  );

  test('detecta par proibido em grupo ativo', () {
    final fixture = _fixture(
      assignments: const [
        ('id-private-1', 'id-private-3'),
        ('id-private-2', 'id-private-1'),
        ('id-private-3', 'id-private-2'),
      ],
      groupMembers: const ['id-private-1', 'id-private-3'],
    );
    final report = builder.build(
      snapshot: fixture.snapshot,
      localLinks: fixture.links,
      serverAudit: fixture.audit,
      pairingRevision: 4,
      snapshotSource: 'captured_at_draw',
      currentDraftChangedSinceDraw: false,
      hostingStatus: 'reachable',
    );
    final checks = report['checks']! as List;
    final groupCheck = checks.singleWhere(
      (value) => value['id'] == 'restricted_groups_respected',
    );

    expect(groupCheck['status'], 'fail');
    expect(report['summary'], containsPair('status', 'fail'));
  });

  test('processa 200 participantes sem expor nomes ou IDs', () {
    const count = 200;
    final participants = [
      for (var index = 0; index < count; index++)
        {
          'id': 'private-$index',
          'name': 'Pessoa Ficticia $index',
          'isActive': true,
          'usesAlternateRecipient': false,
          'recipientName': 'Pessoa Ficticia $index',
          'recipientPhoneE164': '',
          'alternateRecipientName': '',
        },
    ];
    final links = [
      for (var index = 0; index < count; index++)
        OnlineLink(
          participantId: 'private-$index',
          participantName: 'Pessoa Ficticia $index',
          recipientName: 'Pessoa Ficticia $index',
          recipientPhoneE164: null,
          url:
              'https://draw.example/#/reveal/${'FakeToken$index'.padRight(40, 'x')}',
        ),
    ];
    final audit = OnlineDrawAuditResult(
      pairingRevision: 9,
      serverLinkCount: count,
      unmatchedServerLinkCount: 0,
      assignments: [
        for (var index = 0; index < count; index++)
          OnlineAuditAssignment(
            participantId: 'private-$index',
            receiverId: 'private-${(index + 1) % count}',
          ),
      ],
      links: [
        for (var index = 0; index < count; index++)
          OnlineAuditLinkStatus(
            participantId: 'private-$index',
            status: 'valid',
          ),
      ],
    );
    final report = builder.build(
      snapshot: {'participants': participants, 'groups': const []},
      localLinks: links,
      serverAudit: audit,
      pairingRevision: 9,
      snapshotSource: 'captured_at_draw',
      currentDraftChangedSinceDraw: false,
      hostingStatus: 'reachable',
    );

    expect((report['participants']! as List), hasLength(count));
    expect((report['assignments']! as List), hasLength(count));
    expect((report['summary']! as Map)['status'], 'pass');
    expect(jsonEncode(report), isNot(contains('Pessoa Ficticia')));
    expect(jsonEncode(report), isNot(contains('private-0')));
  });
}

class _Fixture {
  const _Fixture(this.snapshot, this.links, this.audit);

  final Map<String, Object?> snapshot;
  final List<OnlineLink> links;
  final OnlineDrawAuditResult audit;
}

_Fixture _fixture({
  List<(String, String)> assignments = const [
    ('id-private-1', 'id-private-2'),
    ('id-private-2', 'id-private-3'),
    ('id-private-3', 'id-private-1'),
  ],
  List<String> groupMembers = const ['id-private-1', 'id-private-4'],
}) {
  final participants = [
    _participant(
      'id-private-1',
      'Alex Example',
      recipientPhone: '+5511999990001',
    ),
    _participant(
      'id-private-2',
      'Bruno Example',
      usesAlternateRecipient: true,
      recipientName: 'Responsavel Example',
      recipientPhone: '+5511999990003',
      alternateRecipientName: 'Responsavel Example',
    ),
    _participant(
      'id-private-3',
      'Alex Example',
      recipientPhone: '+5511999990002',
    ),
    _participant(
      'id-private-4',
      'Pessoa Inativa',
      isActive: false,
      recipientPhone: '',
    ),
  ];
  final links = [
    _link(1, 'Alex Example', 'Alex Example', '+5511999990001'),
    _link(2, 'Bruno Example', 'Responsavel Example', '+5511999990003'),
    _link(3, 'Alex Example', 'Alex Example', '+5511999990002'),
  ];
  final participantIds = participants.map((value) => value['id'] as String);
  final audit = OnlineDrawAuditResult(
    pairingRevision: 4,
    serverLinkCount: links.length,
    unmatchedServerLinkCount: 0,
    assignments: [
      for (final assignment in assignments)
        OnlineAuditAssignment(
          participantId: assignment.$1,
          receiverId: assignment.$2,
        ),
    ],
    links: [
      for (var index = 0; index < links.length; index++)
        OnlineAuditLinkStatus(
          participantId: 'id-private-${index + 1}',
          status: 'valid',
        ),
    ],
  );
  return _Fixture(
    {
      'participants': participants,
      'groups': [
        {
          'id': 'group-private-1',
          'name': 'Grupo Ficticio',
          'type': 'family',
          'participantIds': groupMembers
              .where(participantIds.contains)
              .toList(),
          'restrictionEnabled': true,
        },
      ],
    },
    links,
    audit,
  );
}

Map<String, Object?> _participant(
  String id,
  String name, {
  bool isActive = true,
  bool usesAlternateRecipient = false,
  String? recipientName,
  String recipientPhone = '',
  String alternateRecipientName = '',
}) => {
  'id': id,
  'name': name,
  'isActive': isActive,
  'usesAlternateRecipient': usesAlternateRecipient,
  'recipientName': recipientName ?? name,
  'recipientPhoneE164': recipientPhone,
  'alternateRecipientName': alternateRecipientName,
};

OnlineLink _link(
  int index,
  String participantName,
  String recipientName,
  String phone,
) => OnlineLink(
  participantId: 'id-private-$index',
  participantName: participantName,
  recipientName: recipientName,
  recipientPhoneE164: phone.isEmpty ? null : phone,
  url:
      'https://draw.example/#/reveal/${'BearerTokenForParticipant$index'.padRight(40, 'x')}',
);

OnlineDrawAuditResult _withLinkStatus(
  OnlineDrawAuditResult source,
  String participantId,
  String status,
) => OnlineDrawAuditResult(
  pairingRevision: source.pairingRevision,
  serverLinkCount: source.serverLinkCount,
  unmatchedServerLinkCount: source.unmatchedServerLinkCount,
  assignments: source.assignments,
  links: [
    for (final link in source.links)
      OnlineAuditLinkStatus(
        participantId: link.participantId,
        status: link.participantId == participantId ? status : link.status,
      ),
  ],
);
