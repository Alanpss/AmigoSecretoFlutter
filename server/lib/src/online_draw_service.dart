import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:draw_engine/draw_engine.dart';

typedef DrawTokenFactory = String Function();

class OnlineParticipant {
  const OnlineParticipant({
    required this.id,
    required this.name,
    required this.recipientName,
    required this.recipientPhoneE164,
  });

  final String id;
  final String name;
  final String recipientName;
  final String? recipientPhoneE164;
}

class OrganizerDrawLink {
  const OrganizerDrawLink({
    required this.participantId,
    required this.participantName,
    required this.recipientName,
    required this.recipientPhoneE164,
    required this.url,
  });

  final String participantId;
  final String participantName;
  final String recipientName;
  final String? recipientPhoneE164;
  final String url;
}

class RevealedDrawResult {
  const RevealedDrawResult({
    required this.participantName,
    required this.receiverName,
  });

  final String participantName;
  final String receiverName;
}

class StoredDrawResult {
  const StoredDrawResult({
    required this.eventId,
    required this.pairingRevision,
    required this.participantId,
    required this.participantName,
    this.receiverId,
    required this.receiverName,
  });

  final String eventId;
  final int pairingRevision;
  final String participantId;
  final String participantName;
  final String? receiverId;
  final String receiverName;
}

class OnlineAuditParticipant {
  const OnlineAuditParticipant({required this.id, required this.name});

  final String id;
  final String name;
}

class OnlineAuditLink {
  const OnlineAuditLink({required this.participantId, required this.token});

  final String participantId;
  final String token;
}

class StoredAuditLinkLookup {
  const StoredAuditLinkLookup({
    required this.tokenHash,
    required this.status,
    this.result,
  });

  final String tokenHash;
  final String status;
  final StoredDrawResult? result;
}

class OnlineDrawAuditSnapshot {
  const OnlineDrawAuditSnapshot({
    required this.pairingRevision,
    required this.linkHashes,
    required this.lookups,
  });

  final int pairingRevision;
  final Set<String> linkHashes;
  final List<StoredAuditLinkLookup> lookups;
}

abstract interface class OnlineDrawAuditStore {
  Future<OnlineDrawAuditSnapshot?> loadAuditSnapshot({
    required String eventId,
    required String ownerUid,
  });
}

class OnlineDrawAuditAssignment {
  const OnlineDrawAuditAssignment({
    required this.participantId,
    required this.receiverId,
  });

  final String participantId;
  final String? receiverId;
}

class OnlineDrawAuditLinkStatus {
  const OnlineDrawAuditLinkStatus({
    required this.participantId,
    required this.status,
  });

  final String participantId;
  final String status;
}

class OnlineDrawAudit {
  const OnlineDrawAudit({
    required this.pairingRevision,
    required this.assignments,
    required this.links,
    required this.serverLinkCount,
    required this.unmatchedServerLinkCount,
  });

  final int pairingRevision;
  final List<OnlineDrawAuditAssignment> assignments;
  final List<OnlineDrawAuditLinkStatus> links;
  final int serverLinkCount;
  final int unmatchedServerLinkCount;
}

abstract interface class OnlineDrawStore {
  /// Claims an event for the organizer, or confirms its existing owner.
  Future<bool> claimEvent({required String eventId, required String ownerUid});

  Future<bool> isEventOwnedBy({
    required String eventId,
    required String ownerUid,
  });

  Future<void> saveDraw({
    required String eventId,
    required int pairingRevision,
    required Map<String, StoredDrawResult> resultsByTokenHash,
  });

  Future<StoredDrawResult?> findResultByTokenHash(String tokenHash);

  Future<void> revokeToken(String tokenHash);

  Future<bool> deleteEvent({required String eventId, required String ownerUid});
}

/// Generates and persists a complete draw without returning pairings to the
/// organizer-facing layer. Only the raw bearer token is included in each URL;
/// storage receives its SHA-256 digest.
class OnlineDrawService {
  factory OnlineDrawService({
    required OnlineDrawStore store,
    required String publicBaseUrl,
    DrawEngine engine = const DrawEngine(),
    DrawTokenFactory? tokenFactory,
  }) => OnlineDrawService._(
    store,
    _validateBaseUrl(publicBaseUrl),
    engine,
    tokenFactory ?? _secureToken,
  );

  OnlineDrawService._(
    this._store,
    this._publicBaseUrl,
    this._engine,
    this._tokenFactory,
  );

  final OnlineDrawStore _store;
  final String _publicBaseUrl;
  final DrawEngine _engine;
  final DrawTokenFactory _tokenFactory;

  Future<List<OrganizerDrawLink>> createDraw({
    required String eventId,
    required int pairingRevision,
    required DrawRequest request,
    required List<OnlineParticipant> participants,
  }) async {
    final participantsById = {
      for (final person in participants) person.id: person,
    };
    if (participantsById.length != participants.length ||
        participantsById.length != request.participantIds.length ||
        !participantsById.keys.toSet().containsAll(request.participantIds)) {
      throw const FormatException(
        'Os participantes do sorteio são inconsistentes.',
      );
    }

    final draw = _engine.draw(request);
    if (!draw.isPossible) {
      throw const OnlineDrawImpossibleException();
    }

    final links = <OrganizerDrawLink>[];
    final resultsByTokenHash = <String, StoredDrawResult>{};
    final usedTokenHashes = <String>{};
    for (final participant in participants) {
      final token = _tokenFactory();
      if (token.length < 32) {
        throw StateError('O gerador de links produziu um token inseguro.');
      }
      final tokenHash = sha256.convert(utf8.encode(token)).toString();
      if (!usedTokenHashes.add(tokenHash)) {
        throw StateError('O gerador de links produziu tokens repetidos.');
      }

      final receiver = participantsById[draw.assignments[participant.id]]!;
      resultsByTokenHash[tokenHash] = StoredDrawResult(
        eventId: eventId,
        pairingRevision: pairingRevision,
        participantId: participant.id,
        participantName: participant.name,
        receiverId: receiver.id,
        receiverName: receiver.name,
      );
      links.add(
        OrganizerDrawLink(
          participantId: participant.id,
          participantName: participant.name,
          recipientName: participant.recipientName,
          recipientPhoneE164: participant.recipientPhoneE164,
          url: '$_publicBaseUrl/#/reveal/${Uri.encodeComponent(token)}',
        ),
      );
    }

    await _store.saveDraw(
      eventId: eventId,
      pairingRevision: pairingRevision,
      resultsByTokenHash: resultsByTokenHash,
    );
    return List.unmodifiable(links);
  }

  Future<OnlineDrawAudit> auditDraw({
    required String eventId,
    required String ownerUid,
    required int pairingRevision,
    required List<OnlineAuditParticipant> participants,
    required List<OnlineAuditLink> links,
  }) async {
    if (_store is! OnlineDrawAuditStore) {
      throw const OnlineDrawAuditUnavailableException();
    }
    final snapshot = await (_store as OnlineDrawAuditStore).loadAuditSnapshot(
      eventId: eventId,
      ownerUid: ownerUid,
    );
    if (snapshot == null) throw const OnlineDrawAccessException();
    if (snapshot.pairingRevision != pairingRevision) {
      throw const OnlineDrawConflictException();
    }

    final namesToIds = <String, List<String>>{};
    for (final participant in participants) {
      namesToIds.putIfAbsent(participant.name, () => []).add(participant.id);
    }

    final lookupsByHash = {
      for (final lookup in snapshot.lookups) lookup.tokenHash: lookup,
    };
    final assignments = <OnlineDrawAuditAssignment>[];
    for (final lookup in snapshot.lookups) {
      final result = lookup.result;
      if (lookup.status != 'found' ||
          result == null ||
          result.pairingRevision != pairingRevision) {
        continue;
      }
      String? receiverId = result.receiverId;
      if (receiverId == null) {
        final matches = namesToIds[result.receiverName];
        if (matches?.length == 1) receiverId = matches!.single;
      }
      assignments.add(
        OnlineDrawAuditAssignment(
          participantId: result.participantId,
          receiverId: receiverId,
        ),
      );
    }

    final linkStatuses = <OnlineDrawAuditLinkStatus>[];
    for (final link in links) {
      final hash = _tokenHash(link.token);
      final lookup = lookupsByHash[hash];
      final result = lookup?.result;
      final status = switch (lookup?.status) {
        null => 'not_in_event',
        'unverified' => 'not_verified',
        'missing' => 'missing_or_revoked',
        'found'
            when result != null &&
                result.eventId == eventId &&
                result.pairingRevision == pairingRevision &&
                result.participantId == link.participantId =>
          'valid',
        'found' => 'wrong_event_revision_or_participant',
        _ => 'not_verified',
      };
      linkStatuses.add(
        OnlineDrawAuditLinkStatus(
          participantId: link.participantId,
          status: status,
        ),
      );
    }

    final requestedHashes = links.map((link) => _tokenHash(link.token)).toSet();
    return OnlineDrawAudit(
      pairingRevision: snapshot.pairingRevision,
      assignments: List.unmodifiable(assignments),
      links: List.unmodifiable(linkStatuses),
      serverLinkCount: snapshot.linkHashes.length,
      unmatchedServerLinkCount: snapshot.linkHashes
          .difference(requestedHashes)
          .length,
    );
  }

  Future<RevealedDrawResult?> reveal(String token) async {
    if (token.length < 32) return null;
    final stored = await _store.findResultByTokenHash(
      sha256.convert(utf8.encode(token)).toString(),
    );
    if (stored == null) return null;
    return RevealedDrawResult(
      participantName: stored.participantName,
      receiverName: stored.receiverName,
    );
  }

  Future<void> revoke(String token) async {
    if (token.length < 32) return;
    await _store.revokeToken(sha256.convert(utf8.encode(token)).toString());
  }

  Future<bool> deleteEvent({
    required String eventId,
    required String ownerUid,
  }) => _store.deleteEvent(eventId: eventId, ownerUid: ownerUid);

  static String _secureToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  static String _validateBaseUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasScheme ||
        !uri.hasAuthority ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw ArgumentError.value(
        value,
        'publicBaseUrl',
        'Informe uma URL base válida.',
      );
    }
    return value.replaceFirst(RegExp(r'/$'), '');
  }
}

class OnlineDrawImpossibleException implements Exception {
  const OnlineDrawImpossibleException();
}

class OnlineDrawConflictException implements Exception {
  const OnlineDrawConflictException();
}

class OnlineDrawAuditUnavailableException implements Exception {
  const OnlineDrawAuditUnavailableException();
}

class OnlineDrawAccessException implements Exception {
  const OnlineDrawAccessException();
}

String _tokenHash(String token) =>
    sha256.convert(utf8.encode(token)).toString();
