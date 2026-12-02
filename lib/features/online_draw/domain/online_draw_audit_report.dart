import '../data/online_draw_client.dart';

/// Builds a shareable, pseudonymized audit document. Names, phone numbers,
/// bearer URLs and tokens are used only in memory and never serialized.
class OnlineDrawAuditReportBuilder {
  const OnlineDrawAuditReportBuilder();

  Map<String, Object?> build({
    required Map<String, Object?> snapshot,
    required List<OnlineLink> localLinks,
    required OnlineDrawAuditResult serverAudit,
    required int pairingRevision,
    required String snapshotSource,
    required bool currentDraftChangedSinceDraw,
    required String hostingStatus,
    DateTime? generatedAt,
  }) {
    final rawParticipants = snapshot['participants'];
    final rawGroups = snapshot['groups'];
    if (rawParticipants is! List || rawGroups is! List) {
      throw const FormatException('Snapshot de auditoria inválido.');
    }
    final participantSnapshots = rawParticipants
        .whereType<Map>()
        .map((value) => Map<String, Object?>.from(value))
        .toList(growable: false);
    final groups = rawGroups
        .whereType<Map>()
        .map((value) => Map<String, Object?>.from(value))
        .toList(growable: false);

    final participantRefs = <String, String>{};
    for (var index = 0; index < participantSnapshots.length; index++) {
      final participant = participantSnapshots[index];
      final id = participant['id'];
      if (id is! String || id.isEmpty || participantRefs.containsKey(id)) {
        throw const FormatException('Participantes inconsistentes.');
      }
      participantRefs[id] = 'P${(index + 1).toString().padLeft(3, '0')}';
    }

    final linksByParticipant = <String, List<OnlineLink>>{};
    for (final link in localLinks) {
      linksByParticipant.putIfAbsent(link.participantId, () => []).add(link);
    }
    final linkOrigins =
        localLinks
            .where((link) => _linkUrlIsWellFormed(link.url))
            .map((link) => Uri.parse(link.url).origin)
            .toSet()
            .toList(growable: false)
          ..sort();
    final contactRefs = <String, String>{};
    final contactMembers = <String, List<String>>{};
    var nextContactRef = 0;
    for (final participant in participantSnapshots) {
      if (participant['usesAlternateRecipient'] != true) continue;
      final id = participant['id']! as String;
      final participantLinks = linksByParticipant[id] ?? const <OnlineLink>[];
      final link = participantLinks.length == 1
          ? participantLinks.single
          : null;
      final phoneKey = _phoneDigits(link?.recipientPhoneE164 ?? '');
      // A shared phone means the same delivery destination even when display
      // names differ. Without a phone, keep separate references rather than
      // treating equal names as proof that two contacts are the same person.
      final identityKey = phoneKey.isEmpty
          ? 'participant:$id'
          : 'phone:$phoneKey';
      final ref = contactRefs.putIfAbsent(identityKey, () {
        final index = ++nextContactRef;
        return 'C${index.toString().padLeft(3, '0')}';
      });
      contactMembers.putIfAbsent(ref, () => []).add(id);
    }

    final assignmentsByParticipant = <String, List<String?>>{};
    for (final assignment in serverAudit.assignments) {
      assignmentsByParticipant
          .putIfAbsent(assignment.participantId, () => [])
          .add(assignment.receiverId);
    }
    final linkStatusesByParticipant = <String, List<String>>{};
    for (final status in serverAudit.links) {
      linkStatusesByParticipant
          .putIfAbsent(status.participantId, () => [])
          .add(status.status);
    }

    final activeIds = participantSnapshots
        .where((value) => value['isActive'] == true)
        .map((value) => value['id']! as String)
        .toSet();
    final localLinksByParticipant = <String, int>{};
    var linksForUnknownOrInactiveParticipants = 0;
    for (final link in localLinks) {
      localLinksByParticipant.update(
        link.participantId,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
      if (!activeIds.contains(link.participantId)) {
        linksForUnknownOrInactiveParticipants++;
      }
    }
    final receiversPerParticipant = <String, int>{};
    final selfAssignments = <Map<String, String>>[];
    final unresolvedAssignments = <String>[];
    final invalidReceiverAssignments = <Map<String, String>>[];
    final assignments = <Map<String, Object?>>[];
    for (final participant in participantSnapshots) {
      final giverId = participant['id']! as String;
      for (final receiverId in assignmentsByParticipant[giverId] ?? const []) {
        final giverRef = participantRefs[giverId]!;
        final receiverRef = receiverId == null
            ? null
            : participantRefs[receiverId];
        assignments.add({
          'participantRef': giverRef,
          if (receiverRef != null) 'resultRef': receiverRef,
        });
        if (receiverId == null ||
            receiverRef == null ||
            !activeIds.contains(receiverId)) {
          unresolvedAssignments.add(giverRef);
          if (receiverId != null &&
              (receiverRef == null || !activeIds.contains(receiverId))) {
            invalidReceiverAssignments.add({'participantRef': giverRef});
          }
          continue;
        }
        receiversPerParticipant.update(
          receiverId,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
        if (giverId == receiverId) {
          selfAssignments.add({'participantRef': giverRef});
        }
      }
    }

    final restrictedGroups = <Map<String, Object?>>[];
    final groupRefs = <String, String>{};
    for (var index = 0; index < groups.length; index++) {
      final groupId = groups[index]['id'];
      if (groupId is! String || groupId.isEmpty) continue;
      final ref = 'G${(index + 1).toString().padLeft(3, '0')}';
      groupRefs[groupId] = ref;
      final members = (groups[index]['participantIds'] as List? ?? const [])
          .whereType<String>()
          .where(activeIds.contains)
          .toList(growable: false);
      restrictedGroups.add({
        'ref': ref,
        'type': groups[index]['type'] as String? ?? 'other',
        'restrictionEnabled': groups[index]['restrictionEnabled'] == true,
        'memberRefs': members
            .map((id) => participantRefs[id])
            .whereType<String>()
            .toList(growable: false),
      });
    }

    final groupViolations = <Map<String, String>>[];
    for (final assignment in serverAudit.assignments) {
      final receiverId = assignment.receiverId;
      if (receiverId == null) continue;
      for (final group in groups) {
        if (group['restrictionEnabled'] != true) continue;
        final members = (group['participantIds'] as List? ?? const [])
            .whereType<String>()
            .toSet();
        if (members.contains(assignment.participantId) &&
            members.contains(receiverId)) {
          final groupId = group['id'];
          final groupRef = groupId is String ? groupRefs[groupId] : null;
          final giverRef = participantRefs[assignment.participantId];
          final receiverRef = participantRefs[receiverId];
          if (groupRef != null && giverRef != null && receiverRef != null) {
            groupViolations.add({
              'groupRef': groupRef,
              'participantRef': giverRef,
              'resultRef': receiverRef,
            });
          }
        }
      }
    }

    final reportParticipants = <Map<String, Object?>>[];
    final recipientMismatches = <String>{};
    var validLinks = 0;
    var invalidLinks = 0;
    var unverifiedLinks = 0;
    for (final participant in participantSnapshots) {
      final id = participant['id']! as String;
      final participantRef = participantRefs[id]!;
      final active = participant['isActive'] == true;
      final usesAlternate = participant['usesAlternateRecipient'] == true;
      final participantLinks = linksByParticipant[id] ?? const <OnlineLink>[];
      final link = participantLinks.length == 1
          ? participantLinks.single
          : null;
      final snapshotRecipient = (participant['recipientName'] as String? ?? '')
          .trim();
      final expectedRecipient = usesAlternate
          ? (participant['alternateRecipientName'] as String? ?? '').trim()
          : (participant['name'] as String? ?? '').trim();
      if (active &&
          link != null &&
          _normalizedName(link.recipientName) !=
              _normalizedName(
                snapshotRecipient.isEmpty
                    ? expectedRecipient
                    : snapshotRecipient,
              )) {
        recipientMismatches.add(participantRef);
      }
      final expectedPhone = participant['recipientPhoneE164'] as String? ?? '';
      if (active &&
          link != null &&
          _phoneDigits(link.recipientPhoneE164 ?? '') !=
              _phoneDigits(expectedPhone)) {
        recipientMismatches.add(participantRef);
      }
      final statuses = linkStatusesByParticipant[id] ?? const <String>[];
      final status = !active
          ? 'not_applicable'
          : link == null || participantLinks.length != 1
          ? 'missing_or_duplicate'
          : !_linkUrlIsWellFormed(link.url)
          ? 'malformed_url'
          : statuses.length != 1
          ? 'not_verified'
          : statuses.single;
      if (active) {
        if (status == 'valid' && _linkUrlIsWellFormed(link!.url)) {
          validLinks++;
        } else if (status == 'missing_or_revoked' ||
            status == 'not_in_event' ||
            status == 'wrong_event_revision_or_participant' ||
            status == 'malformed_url' ||
            status == 'missing_or_duplicate') {
          invalidLinks++;
        } else {
          unverifiedLinks++;
        }
      }
      final receivers = assignmentsByParticipant[id] ?? const <String?>[];
      final receiverId = receivers.length == 1 ? receivers.single : null;
      final matchingContactRefs = contactRefs.entries
          .where((entry) => contactMembers[entry.value]?.contains(id) == true)
          .map((entry) => entry.value)
          .toList(growable: false);
      final recipientRef = usesAlternate
          ? matchingContactRefs.isEmpty
                ? null
                : matchingContactRefs.first
          : participantRef;
      reportParticipants.add({
        'ref': participantRef,
        'active': active,
        'linkRecipientType': usesAlternate ? 'alternate' : 'self',
        if (recipientRef != null) 'linkRecipientRef': recipientRef,
        if (active) 'linkStatus': status,
        if (active && receivers.length == 1 && receiverId != null)
          'resultRef': participantRefs[receiverId],
      });
    }

    final missingAssignments = activeIds
        .where((id) => (assignmentsByParticipant[id]?.length ?? 0) != 1)
        .map((id) => participantRefs[id]!)
        .toList(growable: false);
    final duplicateReceivers = activeIds
        .where((id) => (receiversPerParticipant[id] ?? 0) > 1)
        .map((id) => participantRefs[id]!)
        .toList(growable: false);
    final missingReceivers = activeIds
        .where((id) => (receiversPerParticipant[id] ?? 0) != 1)
        .map((id) => participantRefs[id]!)
        .toList(growable: false);
    final extraAssignments = assignmentsByParticipant.keys
        .where((id) => !activeIds.contains(id))
        .map((id) => participantRefs[id] ?? 'desconhecido')
        .toList(growable: false);
    final assignmentsAreVerifiable = unresolvedAssignments.isEmpty;
    final checks = <Map<String, Object?>>[
      _check(
        'active_participants_have_one_result',
        missingAssignments.isEmpty && extraAssignments.isEmpty
            ? 'pass'
            : 'fail',
        {
          'missingOrDuplicate': missingAssignments,
          'unexpected': extraAssignments,
        },
      ),
      _check(
        'every_active_participant_is_drawn_once',
        invalidReceiverAssignments.isNotEmpty ||
                duplicateReceivers.isNotEmpty ||
                (assignmentsAreVerifiable && missingReceivers.isNotEmpty)
            ? 'fail'
            : assignmentsAreVerifiable
            ? 'pass'
            : 'unverified',
        {
          'missingOrDuplicate': missingReceivers,
          'invalidResults': invalidReceiverAssignments,
        },
      ),
      _check(
        'no_self_assignments',
        selfAssignments.isNotEmpty
            ? 'fail'
            : assignmentsAreVerifiable
            ? 'pass'
            : 'unverified',
        {'violations': selfAssignments},
      ),
      _check(
        'restricted_groups_respected',
        groupViolations.isEmpty && assignmentsAreVerifiable
            ? 'pass'
            : groupViolations.isNotEmpty
            ? 'fail'
            : 'unverified',
        {'violations': groupViolations},
      ),
      _check(
        'links_match_expected_recipients',
        recipientMismatches.isEmpty &&
                localLinks.length == activeIds.length &&
                serverAudit.unmatchedServerLinkCount == 0 &&
                linksForUnknownOrInactiveParticipants == 0 &&
                activeIds.every((id) => localLinksByParticipant[id] == 1) &&
                !serverAudit.links.any(
                  (link) =>
                      link.status == 'wrong_event_revision_or_participant' ||
                      link.status == 'not_in_event',
                )
            ? 'pass'
            : 'fail',
        {
          'participantsWithMismatch': recipientMismatches.toList(),
          'localLinkCount': localLinks.length,
          'serverLinkCount': serverAudit.serverLinkCount,
          'unmatchedServerLinks': serverAudit.unmatchedServerLinkCount,
          'linksForUnknownOrInactiveParticipants':
              linksForUnknownOrInactiveParticipants,
          'participantsWithMissingOrDuplicateLinks': activeIds
              .where((id) => localLinksByParticipant[id] != 1)
              .map((id) => participantRefs[id]!)
              .toList(growable: false),
        },
      ),
      _check(
        'all_links_verified_active',
        invalidLinks > 0
            ? 'fail'
            : unverifiedLinks > 0
            ? 'unverified'
            : 'pass',
        {
          'valid': validLinks,
          'invalid': invalidLinks,
          'notVerified': unverifiedLinks,
        },
      ),
      _check(
        'hosting_origin_reachable',
        hostingStatus == 'reachable'
            ? 'pass'
            : hostingStatus == 'unavailable' ||
                  hostingStatus == 'invalid_url' ||
                  hostingStatus == 'multiple_origins'
            ? 'fail'
            : 'unverified',
        {'status': hostingStatus},
      ),
      _check(
        'draw_configuration_snapshot',
        snapshotSource == 'captured_at_draw' ? 'pass' : 'unverified',
        {
          'source': snapshotSource,
          'currentDraftChangedSinceDraw': currentDraftChangedSinceDraw,
        },
      ),
    ];
    final checkStates = checks.map((check) => check['status'] as String);
    final overall = checkStates.contains('fail')
        ? 'fail'
        : checkStates.contains('unverified') || currentDraftChangedSinceDraw
        ? 'warning'
        : 'pass';

    return {
      'format': 'amigo-secreto-online-audit',
      'schemaVersion': 1,
      'generatedAt': (generatedAt ?? DateTime.now()).toUtc().toIso8601String(),
      'pairingRevision': pairingRevision,
      'snapshotSource': snapshotSource,
      'currentDraftChangedSinceDraw': currentDraftChangedSinceDraw,
      'linkOrigins': linkOrigins,
      'summary': {
        'status': overall,
        'activeParticipants': activeIds.length,
        'inactiveParticipants': participantSnapshots.length - activeIds.length,
        'assignments': assignments.length,
        'uniqueRecipients': receiversPerParticipant.length,
        'localLinks': localLinks.length,
        'serverLinks': serverAudit.serverLinkCount,
        'validLinks': validLinks,
        'invalidLinks': invalidLinks,
        'notVerifiedLinks': unverifiedLinks,
        'unmatchedServerLinks': serverAudit.unmatchedServerLinkCount,
        'hostingStatus': hostingStatus,
      },
      'participants': reportParticipants,
      'contacts': [
        for (final entry in contactMembers.entries)
          {
            'ref': entry.key,
            'kind': 'alternate_recipient',
            'usedBy': entry.value
                .map((id) => participantRefs[id])
                .whereType<String>()
                .toList(growable: false),
          },
      ],
      'groups': restrictedGroups,
      'assignments': assignments,
      'checks': checks,
    };
  }

  static Map<String, Object?> _check(
    String id,
    String status,
    Map<String, Object?> details,
  ) => {'id': id, 'status': status, 'details': details};

  static bool _linkUrlIsWellFormed(String value) {
    final uri = Uri.tryParse(value);
    final isLocalHttp =
        uri != null &&
        uri.scheme == 'http' &&
        const {'localhost', '127.0.0.1', '::1'}.contains(uri.host);
    if (uri == null ||
        (uri.scheme != 'https' && !isLocalHttp) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.query.isNotEmpty ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      return false;
    }
    final segments = uri.fragment
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .toList(growable: false);
    return segments.length == 2 &&
        segments.first == 'reveal' &&
        segments.last.length >= 32;
  }

  static String _normalizedName(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  static String _phoneDigits(String value) =>
      value.replaceAll(RegExp(r'\D'), '');
}
