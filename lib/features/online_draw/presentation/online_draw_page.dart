import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/providers.dart';
import '../../../shared/utils/br_format.dart';
import '../../../shared/utils/phone_input_formatter.dart';
import '../../backup/data/backup_service.dart';
import '../../groups/domain/group.dart';
import '../../participants/domain/phone_number.dart';
import '../../participants/presentation/widgets/person_picker_dialog.dart';
import '../data/firebase_configuration.dart';
import '../data/online_draw_client.dart';
import '../data/online_draw_draft_repository.dart';
import '../data/online_draft_local_copy_repository.dart';
import '../domain/online_draw_audit_report.dart';
import 'online_contact_quick_create_dialog.dart';
import 'online_event_workspace.dart';
import 'online_group_quick_create_dialog.dart';
import 'online_recipient_picker_dialog.dart';

class OnlineDrawPage extends ConsumerStatefulWidget {
  const OnlineDrawPage({super.key, this.draftId, this.sourceLocalEventId});

  final String? draftId;
  final String? sourceLocalEventId;

  @override
  ConsumerState<OnlineDrawPage> createState() => _OnlineDrawPageState();
}

class _OnlineDrawPageState extends ConsumerState<OnlineDrawPage> {
  final _eventName = TextEditingController();
  final _participantSearch = TextEditingController();
  final _rows = <_ParticipantInput>[_ParticipantInput(), _ParticipantInput()];
  final _groups = <_OnlineGroupInput>[];
  final _selectedParticipantIds = <String>{};
  _ParticipantStatusFilter _participantFilter = _ParticipantStatusFilter.all;
  final _draftEventId = const Uuid().v4();
  List<OnlineLink> _links = [];
  Map<String, Object?>? _drawSnapshot;
  String? _drawSnapshotSource;
  final _revokedLinks = <String>{};
  String? _createdEventId;
  int _pairingRevision = 0;
  bool _busy = false;
  bool _draftReady = false;
  bool _draftSaved = false;
  bool _drawNeedsRefresh = false;
  bool _needsPersonalDataConfirmation = false;
  bool _remoteEventMayExist = false;
  String? _error;
  Timer? _saveTimer;
  StreamSubscription<User?>? _authSubscription;
  User? _user;
  final _draftSavedListenable = ValueNotifier(false);
  final _drawNeedsRefreshListenable = ValueNotifier(false);
  final _inputRevisionListenable = ValueNotifier(0);
  final _participantFilterRevisionListenable = ValueNotifier(0);

  OnlineDrawDraftRepository get _draftRepository =>
      OnlineDrawDraftRepository(ref.read(appDatabaseProvider).database);

  int get _registeredParticipants =>
      _rows.where((row) => row.name.text.trim().isNotEmpty).length;

  int get _activeParticipants => _rows
      .where((row) => row.isActive && row.name.text.trim().isNotEmpty)
      .length;

  @override
  void initState() {
    super.initState();
    if (FirebaseConfiguration.canInitialize) {
      final auth = FirebaseAuth.instance;
      _user = auth.currentUser;
      _authSubscription = auth.authStateChanges().listen((user) {
        if (mounted) setState(() => _user = user);
      });
    }
    unawaited(_restoreDraft());
  }

  Future<void> _restoreDraft() async {
    final draft = widget.draftId == null
        ? null
        : await _draftRepository.load(eventId: widget.draftId);
    if (!mounted) return;
    if (draft != null) {
      _eventName.text = draft['eventName'] as String? ?? '';
      final savedRows = draft['participants'];
      if (savedRows is List && savedRows.isNotEmpty) {
        for (final row in _rows) {
          _removeRowListeners(row);
          row.dispose();
        }
        _rows.clear();
        for (final value in savedRows) {
          if (value is! Map) continue;
          final name = value['name'] as String? ?? '';
          final legacyRecipient = value['recipientName'] as String? ?? '';
          final legacyPhone = value['recipientPhoneE164'] as String? ?? '';
          final hasNewRecipientFields = value.containsKey(
            'usesAlternateRecipient',
          );
          final usesAlternate = hasNewRecipientFields
              ? value['usesAlternateRecipient'] as bool? ?? false
              : legacyRecipient.trim().isNotEmpty &&
                    legacyRecipient.trim().toLowerCase() !=
                        name.trim().toLowerCase();
          final row = _ParticipantInput(id: value['id'] as String?)
            ..name.text = name
            ..participantPhone.text =
                PhoneNumberInputFormatter.formatPhoneForInput(
                  value['participantPhoneE164'] as String? ??
                      (usesAlternate ? '' : legacyPhone),
                )
            ..usesAlternateRecipient = usesAlternate
            ..alternateRecipientName.text =
                value['alternateRecipientName'] as String? ??
                (usesAlternate ? legacyRecipient : '')
            ..alternateRecipientPhone.text =
                PhoneNumberInputFormatter.formatPhoneForInput(
                  value['alternateRecipientPhoneE164'] as String? ??
                      (usesAlternate ? legacyPhone : ''),
                )
            ..alternateRecipientParticipantId =
                value['alternateRecipientParticipantId'] as String?
            ..isActive = value['isActive'] as bool? ?? true;
          _rows.add(row);
        }
        if (_rows.length < 2) _rows.add(_ParticipantInput());
      }
      final savedGroups = draft['groups'];
      if (savedGroups is List) {
        for (final value in savedGroups) {
          if (value is! Map) continue;
          final group = _OnlineGroupInput(
            id: value['id'] as String? ?? const Uuid().v4(),
            name: value['name'] as String? ?? '',
            type: GroupTypeLabel.fromStorage(value['type'] as String?),
            restrictionEnabled: value['restrictionEnabled'] as bool? ?? true,
            participantIds: (value['participantIds'] as List? ?? const [])
                .whereType<String>()
                .toSet(),
          );
          _groups.add(group);
        }
      } else {
        _restoreLegacyGroups(draft['groupsText'] as String? ?? '');
      }
      final savedLinks = draft['links'];
      if (savedLinks is List) {
        _links = [
          for (final value in savedLinks)
            if (value is Map)
              OnlineLink(
                participantId: value['participantId'] as String? ?? '',
                participantName: value['participantName'] as String? ?? '',
                recipientName: value['recipientName'] as String? ?? '',
                recipientPhoneE164: value['recipientPhoneE164'] as String?,
                url: value['url'] as String? ?? '',
              ),
        ];
      }
      final savedAuditSnapshot = draft['drawSnapshot'];
      if (savedAuditSnapshot is Map) {
        _drawSnapshot = Map<String, Object?>.from(savedAuditSnapshot);
        _drawSnapshotSource =
            draft['drawSnapshotSource'] as String? ?? 'captured_at_draw';
      }
      final revoked = draft['revokedUrls'];
      if (revoked is List) _revokedLinks.addAll(revoked.whereType<String>());
      _createdEventId = draft['eventId'] as String?;
      _pairingRevision =
          draft['pairingRevision'] as int? ?? (_links.isNotEmpty ? 1 : 0);
      _drawNeedsRefresh = draft['drawNeedsRefresh'] as bool? ?? false;
      _drawNeedsRefreshListenable.value = _drawNeedsRefresh;
      _needsPersonalDataConfirmation =
          draft['needsPersonalDataConfirmation'] as bool? ?? false;
      _remoteEventMayExist = draft['remoteEventMayExist'] as bool? ?? false;
    }
    _syncLinkedRecipientFields();
    _eventName.addListener(_scheduleDraftSave);
    _participantSearch.addListener(_refreshParticipantFilter);
    for (final row in _rows) {
      _addRowListeners(row);
    }
    for (final group in _groups) {
      _addGroupListeners(group);
    }
    setState(() {
      _draftReady = true;
      _draftSaved = draft != null;
      _draftSavedListenable.value = _draftSaved;
    });
    if (widget.sourceLocalEventId != null) {
      unawaited(_copyLocalEvent(widget.sourceLocalEventId!));
    }
  }

  Future<void> _copyLocalEvent(String eventId) async {
    final event = await ref.read(eventProvider(eventId).future);
    final participants = await ref.read(participantsProvider(eventId).future);
    final groups = await ref.read(groupsProvider(eventId).future);
    if (!mounted) return;
    final activeCount = participants
        .where((p) => p.participant.isActive)
        .length;
    final contactCount = participants.where((p) => p.hasContact).length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Copiar para evento online?'),
        content: Text(
          'Será criada uma cópia de “${event.name}” com ${participants.length} '
          'participantes ($activeCount ativos), $contactCount com contato e '
          '${groups.length} grupos. A origem ficará intacta. Nomes e contatos serão enviados '
          'ao serviço quando você confirmar o sorteio. Nenhum resultado '
          'existente será copiado. Será criado um evento online separado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar cópia'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    for (final row in _rows) {
      _removeRowListeners(row);
      row.dispose();
    }
    _rows.clear();
    _selectedParticipantIds.clear();
    _participantSearch.clear();
    _participantFilter = _ParticipantStatusFilter.all;
    for (final view in participants) {
      final guardian = view.guardian;
      final row = _ParticipantInput(id: view.participant.id)
        ..name.text = view.person.displayName
        ..participantPhone.text = PhoneNumberInputFormatter.formatPhoneForInput(
          view.person.phoneE164 ?? '',
        )
        ..usesAlternateRecipient = guardian != null
        ..alternateRecipientName.text = guardian?.displayName ?? ''
        ..alternateRecipientPhone.text =
            PhoneNumberInputFormatter.formatPhoneForInput(
              guardian?.phoneE164 ?? '',
            )
        ..isActive = view.participant.isActive;
      _rows.add(row);
      _addRowListeners(row);
    }
    if (_rows.length < 2) _rows.add(_ParticipantInput());
    for (final group in _groups) {
      group.dispose();
    }
    _groups
      ..clear()
      ..addAll([
        for (final source in groups)
          _OnlineGroupInput(
            id: source.id,
            name: source.name,
            type: source.type,
            restrictionEnabled: source.restrictionEnabled,
            participantIds: source.memberParticipantIds.toSet(),
          ),
      ]);
    for (final group in _groups) {
      _addGroupListeners(group);
    }
    _eventName.text = event.name;
    _links = [];
    _drawSnapshot = null;
    _drawSnapshotSource = null;
    _createdEventId = null;
    _pairingRevision = 0;
    _revokedLinks.clear();
    _drawNeedsRefresh = false;
    _drawNeedsRefreshListenable.value = false;
    _needsPersonalDataConfirmation = true;
    _scheduleDraftSave();
    if (mounted) setState(() {});
  }

  Future<void> _copyOnlineDraftToLocal() async {
    final draft = await _draftRepository.load(
      eventId: _createdEventId ?? _draftEventId,
    );
    if (draft == null) {
      if (mounted) {
        setState(
          () => _error = 'Não há rascunho online salvo neste navegador.',
        );
      }
      return;
    }
    final participants = (draft['participants'] as List? ?? const [])
        .whereType<Map>()
        .toList(growable: false);
    final groups = (draft['groups'] as List? ?? const [])
        .whereType<Map>()
        .where((group) => (group['name'] as String? ?? '').trim().isNotEmpty)
        .toList(growable: false);
    final active = participants
        .where((row) => row['isActive'] as bool? ?? true)
        .length;
    final contacts = participants
        .where(
          (row) => (row['recipientName'] as String? ?? '').trim().isNotEmpty,
        )
        .length;
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Criar cópia local?'),
        content: Text(
          'Será criado um novo evento local “${draft['eventName'] ?? ''}” '
          'com ${participants.length} participantes ($active ativos), '
          '$contacts destinatários e ${groups.length} grupos. O sorteio, os resultados e os links '
          'online não serão copiados nem alterados. A cópia ficará como rascunho.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Criar cópia local'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final database = ref.read(appDatabaseProvider).database;
      final eventId = await OnlineDraftLocalCopyRepository(database)
          .createCopy(draft);
      if (mounted) {
        refreshEvents(ref);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cópia local criada como rascunho.')),
        );
        // Keep the online event and its links in place; open the copy separately.
        context.push('/events/$eventId');
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Não foi possível criar a cópia local. Confira os dados do rascunho e tente novamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _addRowListeners(_ParticipantInput row) {
    row.name.addListener(_syncLinkedRecipientFields);
    row.name.addListener(_scheduleDraftSave);
    row.participantPhone.addListener(_syncLinkedRecipientFields);
    row.participantPhone.addListener(_scheduleDraftSave);
    row.alternateRecipientName.addListener(_scheduleDraftSave);
    row.alternateRecipientPhone.addListener(_scheduleDraftSave);
  }

  void _removeRowListeners(_ParticipantInput row) {
    row.name.removeListener(_syncLinkedRecipientFields);
    row.name.removeListener(_scheduleDraftSave);
    row.participantPhone.removeListener(_syncLinkedRecipientFields);
    row.participantPhone.removeListener(_scheduleDraftSave);
    row.alternateRecipientName.removeListener(_scheduleDraftSave);
    row.alternateRecipientPhone.removeListener(_scheduleDraftSave);
  }

  void _syncLinkedRecipientFields() {
    for (final recipient in _rows) {
      final linkedId = recipient.alternateRecipientParticipantId;
      if (linkedId == null) continue;
      _ParticipantInput? source;
      for (final candidate in _rows) {
        if (candidate.id == linkedId && candidate != recipient) {
          source = candidate;
          break;
        }
      }
      if (source == null) {
        recipient.alternateRecipientParticipantId = null;
        continue;
      }
      if (recipient.alternateRecipientName.text != source.name.text) {
        recipient.alternateRecipientName.text = source.name.text;
      }
      if (recipient.alternateRecipientPhone.text !=
          source.participantPhone.text) {
        recipient.alternateRecipientPhone.text = source.participantPhone.text;
      }
    }
  }

  void _refreshParticipantFilter() {
    _participantFilterRevisionListenable.value++;
  }

  void _addGroupListeners(_OnlineGroupInput group) {
    group.name.addListener(_scheduleDraftSave);
  }

  void _restoreLegacyGroups(String text) {
    for (final line
        in text.split('\n').where((value) => value.trim().isNotEmpty)) {
      final parts = line.split(':');
      if (parts.length != 2 || parts.first.trim().isEmpty) continue;
      final names = parts.last
          .split(',')
          .map((value) => value.trim().toLowerCase());
      final members = _rows
          .where((row) => names.contains(row.name.text.trim().toLowerCase()))
          .map((row) => row.id)
          .toSet();
      _groups.add(
        _OnlineGroupInput(
          name: parts.first.trim(),
          type: GroupType.other,
          participantIds: members,
        ),
      );
    }
  }

  void _scheduleDraftSave() {
    if (!_draftReady) return;
    _saveTimer?.cancel();
    _draftSaved = false;
    _draftSavedListenable.value = false;
    if (_links.isNotEmpty && !_drawNeedsRefresh) {
      _drawNeedsRefresh = true;
      _drawNeedsRefreshListenable.value = true;
    }
    _inputRevisionListenable.value++;
    _saveTimer = Timer(const Duration(milliseconds: 250), () {
      unawaited(_saveDraft());
    });
  }

  Future<void> _saveDraft() async {
    if (!_draftReady) return;
    final hasContent =
        _eventName.text.trim().isNotEmpty ||
        _rows.any(
          (row) =>
              row.name.text.trim().isNotEmpty ||
              row.participantPhone.text.trim().isNotEmpty ||
              row.alternateRecipientName.text.trim().isNotEmpty ||
              row.alternateRecipientPhone.text.trim().isNotEmpty,
        ) ||
        _groups.any((group) => group.name.text.trim().isNotEmpty) ||
        _links.isNotEmpty;
    if (!hasContent) return;
    try {
      await _draftRepository.save({
        'eventId': _createdEventId ?? _draftEventId,
        'eventName': _eventName.text,
        'pairingRevision': _pairingRevision,
        'drawNeedsRefresh': _drawNeedsRefresh,
        if (_drawSnapshot != null) 'drawSnapshot': _drawSnapshot,
        if (_drawSnapshotSource != null)
          'drawSnapshotSource': _drawSnapshotSource,
        'needsPersonalDataConfirmation': _needsPersonalDataConfirmation,
        'groups': [
          for (final group in _groups)
            {
              'id': group.id,
              'name': group.name.text,
              'type': group.type.storageValue,
              'restrictionEnabled': group.restrictionEnabled,
              'participantIds': group.participantIds.toList(growable: false),
            },
        ],
        'participants': [
          for (final row in _rows)
            {
              'id': row.id,
              'name': row.name.text,
              'participantPhoneE164': row.participantPhone.text,
              'usesAlternateRecipient': row.usesAlternateRecipient,
              'alternateRecipientName': row.alternateRecipientName.text,
              'alternateRecipientPhoneE164': row.alternateRecipientPhone.text,
              if (row.alternateRecipientParticipantId != null)
                'alternateRecipientParticipantId':
                    row.alternateRecipientParticipantId,
              // Retain the old shape so previously shipped readers can still
              // understand drafts during rolling app updates.
              'recipientName': row.resolvedRecipientName,
              'recipientPhoneE164': row.resolvedRecipientPhone,
              'isActive': row.isActive,
            },
        ],
        // These are bearer links. Keep them on this device and exclude the
        // onlineDrafts store from BackupService.
        'links': [
          for (final link in _links)
            {
              'participantId': link.participantId,
              'participantName': link.participantName,
              'recipientName': link.recipientName,
              'recipientPhoneE164': link.recipientPhoneE164,
              'url': link.url,
            },
        ],
        'revokedUrls': _revokedLinks.toList(growable: false),
        'remoteEventMayExist': _remoteEventMayExist,
      });
      if (!mounted) return;
      _draftSaved = true;
      _draftSavedListenable.value = true;
      _inputRevisionListenable.value++;
    } catch (_) {
      if (!mounted) return;
      _draftSaved = false;
      _draftSavedListenable.value = false;
      _inputRevisionListenable.value++;
    }
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    unawaited(_authSubscription?.cancel());
    unawaited(_saveDraft());
    _eventName.removeListener(_scheduleDraftSave);
    _eventName.dispose();
    _participantSearch.removeListener(_refreshParticipantFilter);
    _participantSearch.dispose();
    _draftSavedListenable.dispose();
    _drawNeedsRefreshListenable.dispose();
    _inputRevisionListenable.dispose();
    _participantFilterRevisionListenable.dispose();
    for (final row in _rows) {
      _removeRowListeners(row);
      row.dispose();
    }
    for (final group in _groups) {
      group.name.removeListener(_scheduleDraftSave);
      group.dispose();
    }
    super.dispose();
  }

  String _googleSignInErrorMessage(FirebaseAuthException error) {
    final code = error.code.replaceFirst('auth/', '');
    return switch (code) {
      'unauthorized-domain' => 'Este endereço não está autorizado no Firebase Authentication. Cadastre o domínio publicado em Authentication > Settings > Authorized domains.',
      'operation-not-allowed' => 'O login Google está desativado neste projeto Firebase. Habilite Google em Authentication > Sign-in method.',
      'popup-blocked' => 'O navegador bloqueou a janela do Google. Permita pop-ups para este endereço e tente novamente.',
      'popup-closed-by-user' => 'A janela de login foi fechada antes de concluir. Abra o login novamente para continuar.',
      'cancelled-popup-request' => 'Já existe uma janela de login aberta. Conclua essa janela ou feche-a antes de tentar novamente.',
      'network-request-failed' => 'Não foi possível conectar ao Firebase ou ao Google. Confira a conexão e tente novamente.',
      'invalid-api-key' => 'A chave do app Web Firebase não foi aceita. Confira as opções FIREBASE_* usadas neste build.',
      'web-storage-unsupported' => 'O navegador não disponibilizou armazenamento para manter a sessão. Habilite armazenamento local e tente novamente.',
      _ =>
        'Não foi possível concluir o login Google (código: $code). Confira o provedor e as opções do app Web Firebase.',
    };
  }

  Future<void> _signIn() async {
    final configurationError = FirebaseConfiguration.configurationError;
    if (configurationError != null) {
      setState(() => _error = configurationError);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          _error = _googleSignInErrorMessage(error);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Não foi possível concluir o login Google. Confira a conexão e tente novamente.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _signOut() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.signOut();
      if (mounted) setState(() => _user = null);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível sair da conta. Tente novamente.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _createDraw() async {
    final apiBaseUrl = const String.fromEnvironment('ONLINE_DRAW_API_BASE_URL');
    if (apiBaseUrl.isEmpty) {
      setState(() {
        _error = 'O endereço do serviço online ainda não foi configurado.';
      });
      return;
    }
    final participants = <Map<String, Object?>>[];
    final names = <String>{};
    for (final row in _rows) {
      final name = row.name.text.trim();
      final recipient = row.resolvedRecipientName;
      final phone = row.resolvedRecipientPhone;
      if (name.isEmpty || recipient.isEmpty) {
        setState(() {
          _error = row.usesAlternateRecipient
              ? 'Preencha o nome do participante e o contato que receberá o link.'
              : 'Preencha o nome de cada participante.';
        });
        return;
      }
      if (!names.add(name.toLowerCase())) {
        setState(() {
          _error = 'Use nomes diferentes para identificar os participantes.';
        });
        return;
      }
      if (!row.isActive) continue;
      participants.add({
        'id': row.id,
        'name': name,
        'recipientName': recipient,
        if (phone.isNotEmpty) 'recipientPhoneE164': phone,
      });
    }
    if (_eventName.text.trim().isEmpty) {
      setState(() {
        _error = 'Informe o nome do evento.';
      });
      return;
    }
    final groups = <Map<String, Object?>>[];
    for (final group in _groups) {
      final activeMemberIds = group.participantIds
          .where((id) => _rows.any((row) => row.id == id && row.isActive))
          .toList(growable: false);
      if (group.name.text.trim().isEmpty) {
        setState(() {
          _error = 'Cada grupo precisa de um nome.';
        });
        return;
      }
      if (activeMemberIds.length < 2) continue;
      groups.add({
        'id': group.id,
        'name': group.name.text.trim(),
        'participantIds': activeMemberIds,
        'isEnabled': group.restrictionEnabled,
      });
    }
    final auditSnapshotForDraw = _captureDrawSnapshot();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final client = OnlineDrawClient(
        apiBaseUrl: apiBaseUrl.replaceFirst(RegExp(r'/$'), ''),
        auth: FirebaseAuth.instance,
      );
      final eventId = _createdEventId ?? _draftEventId;
      final nextRevision = _pairingRevision + 1;
      _remoteEventMayExist = true;
      await _saveDraft();
      final links = await client.createDraw(
        eventId: eventId,
        pairingRevision: nextRevision,
        participants: participants,
        groups: groups,
      );
      if (mounted) {
        setState(() {
          _links = links;
          _drawSnapshot = auditSnapshotForDraw;
          _drawSnapshotSource = 'captured_at_draw';
          _createdEventId = eventId;
          _pairingRevision = nextRevision;
          _revokedLinks.clear();
          _drawNeedsRefresh = false;
          _drawNeedsRefreshListenable.value = false;
          _needsPersonalDataConfirmation = false;
        });
        await _saveDraft();
      }
    } on OnlineDrawImpossibleClientException {
      if (mounted) {
        setState(() {
          _error = 'As restrições dos grupos não permitem completar o sorteio. Desative uma restrição, ajuste os grupos ou adicione participantes.';
        });
      }
    } on OnlineDrawServiceUnavailableException {
      if (mounted) {
        setState(() {
          _error =
              'Não foi possível conectar ao serviço do sorteio. '
              'Confira sua conexão e tente novamente. '
              'No Docker local, verifique se a API está ativa na porta 8090. '
              'No staging, atualize o app e tente novamente.';
        });
      }
    } on OnlineDrawAuthenticationException {
      if (mounted) {
        setState(() {
          _error =
              'Sua sessão não foi reconhecida pelo serviço. Saia e entre '
              'novamente com o Google pelo Auth Emulator.';
        });
      }
    } on OnlineDrawAccessException {
      if (mounted) {
        setState(() {
          _error =
              'Esta sessão não tem acesso a este evento online. Entre '
              'com a mesma conta usada para criá-lo.';
        });
      }
    } on OnlineDrawConflictException {
      if (mounted) {
        setState(() {
          _error =
              'O evento online mudou em outra sessão. Volte à lista, '
              'abra o evento novamente e tente mais uma vez.';
        });
      }
    } on OnlineDrawInvalidDataException {
      if (mounted) {
        setState(() {
          _error =
              'O serviço rejeitou os dados do sorteio. Confira se há '
              'pelo menos duas pessoas ativas e nomes e destinatários '
              'preenchidos. Telefones com DDD e código do país são aceitos '
              'com espaços ou hífens.';
        });
      }
    } on OnlineDrawServerException {
      if (mounted) {
        setState(() {
          _error =
              'A API recebeu o pedido, mas não conseguiu salvar o '
              'sorteio. Confira se o Firestore Emulator está ativo e tente novamente.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Não foi possível criar o sorteio. Confira os dados e tente novamente.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Map<String, Object?> _captureDrawSnapshot() => {
    'participants': [
      for (final row in _rows)
        {
          'id': row.id,
          'name': row.name.text.trim(),
          'isActive': row.isActive,
          'usesAlternateRecipient': row.usesAlternateRecipient,
          'recipientName': row.resolvedRecipientName,
          'recipientPhoneE164': _normalizeAuditPhone(
            row.resolvedRecipientPhone,
          ),
          'alternateRecipientName': row.alternateRecipientName.text.trim(),
        },
    ],
    'groups': [
      for (final group in _groups)
        {
          'id': group.id,
          'name': group.name.text.trim(),
          'type': group.type.storageValue,
          'restrictionEnabled': group.restrictionEnabled,
          'participantIds': group.participantIds.toList(growable: false),
        },
    ],
  };

  static String _normalizeAuditPhone(String value) {
    if (value.trim().isEmpty) return '';
    final parsed = parsePhoneNumber(value);
    return parsed.isValid ? parsed.e164 ?? '' : '';
  }

  static String? _tokenFromRevealUrl(String value) {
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
      return null;
    }
    final segments = uri.fragment
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .toList(growable: false);
    if (segments.length != 2 ||
        segments.first != 'reveal' ||
        segments.last.length < 32) {
      return null;
    }
    return segments.last;
  }

  Future<void> _exportAuditReport() async {
    if (_busy || _links.isEmpty || _createdEventId == null) return;
    if (_drawSnapshot == null && _drawNeedsRefresh) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Este sorteio antigo não tem um snapshot e os dados mudaram. '
            'Refaça o sorteio para auditar participantes e grupos corretamente.',
          ),
        ),
      );
      return;
    }
    final reconstructedSnapshot = _drawSnapshot == null;
    final snapshot = _drawSnapshot ?? _captureDrawSnapshot();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exportar auditoria do sorteio?'),
        content: Text(
          [
            'O JSON inclui os pares do sorteio e os representa por códigos, '
                'sem nomes, telefones, links individuais ou tokens. Ele inclui '
                'apenas o domínio público usado nos links.',
            if (_drawNeedsRefresh)
              'Os dados atuais mudaram após o sorteio. Este relatório '
                  'corresponde à revisão $_pairingRevision e marcará essa '
                  'diferença para análise.',
            'O arquivo continua sensível: compartilhe apenas com quem deve '
                'analisar os resultados.',
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.download_outlined),
            label: const Text('Exportar relatório'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final apiBaseUrl = const String.fromEnvironment(
        'ONLINE_DRAW_API_BASE_URL',
      ).replaceFirst(RegExp(r'/$'), '');
      if (apiBaseUrl.isEmpty) {
        throw const OnlineDrawServiceUnavailableException();
      }
      final participants = (snapshot['participants'] as List)
          .whereType<Map>()
          .map((value) => Map<String, Object?>.from(value))
          .where((value) => value['isActive'] == true)
          .map(
            (value) => <String, String>{
              'id': value['id']! as String,
              'name': value['name']! as String,
            },
          )
          .toList(growable: false);
      final reportLinks = <Map<String, String>>[];
      for (final link in _links) {
        final token = _tokenFromRevealUrl(link.url);
        if (token != null) {
          reportLinks.add({
            'participantId': link.participantId,
            'token': token,
          });
        }
      }
      final client = OnlineDrawClient(
        apiBaseUrl: apiBaseUrl,
        auth: FirebaseAuth.instance,
      );
      final serverAudit = await client.auditDraw(
        eventId: _createdEventId!,
        pairingRevision: _pairingRevision,
        participants: participants,
        links: reportLinks,
      );
      final hostingStatus = await client.checkHosting(
        _links.map((link) => link.url).toList(growable: false),
      );
      final report = const OnlineDrawAuditReportBuilder().build(
        snapshot: snapshot,
        localLinks: _links,
        serverAudit: serverAudit,
        pairingRevision: _pairingRevision,
        snapshotSource: reconstructedSnapshot
            ? 'reconstructed_from_legacy_draft'
            : _drawSnapshotSource ?? 'unknown',
        currentDraftChangedSinceDraw: _drawNeedsRefresh,
        hostingStatus: hostingStatus,
      );
      if (reconstructedSnapshot) {
        setState(() {
          _drawSnapshot = snapshot;
          _drawSnapshotSource = 'reconstructed_from_legacy_draft';
        });
        await _saveDraft();
      }
      final jsonBytes = Uint8List.fromList(
        utf8.encode('${const JsonEncoder.withIndent('  ').convert(report)}\n'),
      );
      final date = DateTime.now().toUtc().toIso8601String().substring(0, 10);
      final saveResult = await ref
          .read(backupFileServiceProvider)
          .save(
            fileName: 'amigo-secreto-auditoria-online-$date.json',
            bytes: jsonBytes,
          );
      if (!mounted) return;
      final message = switch (saveResult) {
        BackupSaveResult.cancelled =>
          'Exportação cancelada. Nenhum arquivo foi salvo.',
        BackupSaveResult.downloadStarted => 'Relatório iniciado. Confira os downloads; o arquivo contém pares do sorteio.',
        BackupSaveResult.saved =>
          'Relatório de auditoria exportado. Guarde-o em local seguro.',
      };
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } on OnlineDrawAuthenticationException {
      _showAuditError('Entre com Google para exportar este relatório.');
    } on OnlineDrawAccessException {
      _showAuditError('Esta conta não tem acesso ao evento auditado.');
    } on OnlineDrawConflictException {
      _showAuditError(
        'A revisão do sorteio mudou no servidor. Reabra o evento e tente novamente.',
      );
    } on OnlineDrawServiceUnavailableException {
      _showAuditError(
        'Não foi possível verificar o sorteio agora. Confira a conexão e tente novamente.',
      );
    } on OnlineDrawServerException {
      _showAuditError(
        'O serviço não conseguiu concluir a auditoria. Nenhum relatório foi aprovado.',
      );
    } catch (_) {
      _showAuditError(
        'Não foi possível gerar o relatório. Os dados e links do evento permanecem como estavam.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showAuditError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmAndCreateDraw() async {
    if (_links.isEmpty) {
      if (_needsPersonalDataConfirmation) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Enviar dados e sortear?'),
            content: const Text(
              'Os nomes e contatos desta cópia serão enviados ao serviço online '
              'para criar o sorteio e os links individuais. O evento local '
              'original permanecerá inalterado.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Voltar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Enviar e sortear'),
              ),
            ],
          ),
        );
        if (confirmed != true) return;
      }
      await _createDraw();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Refazer o sorteio?'),
        content: const Text(
          'Os links atuais deixarão de funcionar e todos os participantes receberão novos resultados. Você precisará encaminhar os novos links novamente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Manter sorteio atual'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Invalidar e sortear novamente'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _createDraw();
  }

  Future<void> _addGroup({String? initialParticipantId}) async {
    final definition = await showDialog<OnlineGroupDefinition>(
      context: context,
      builder: (context) => const OnlineGroupQuickCreateDialog(),
    );
    if (definition == null || !mounted) return;
    if (_groups.any(
      (group) =>
          group.name.text.trim().toLowerCase() ==
          definition.name.trim().toLowerCase(),
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Já existe um grupo com esse nome.')),
      );
      return;
    }
    final group = _OnlineGroupInput(
      name: definition.name,
      type: definition.type,
      restrictionEnabled: definition.restrictionEnabled,
      participantIds: {?initialParticipantId},
    );
    _addGroupListeners(group);
    setState(() => _groups.add(group));
    _scheduleDraftSave();
  }

  Future<void> _addParticipantFromContact() async {
    if (_rows.length >= 200) return;
    final person = await pickPerson(
      context,
      eventId: _draftEventId,
      mode: PersonPickerMode.reuse,
    );
    if (person == null || !mounted) return;
    if (_rows.any(
      (row) =>
          row.name.text.trim().toLowerCase() ==
          person.displayName.toLowerCase(),
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Essa pessoa já está na lista. Escolha outro contato.'),
        ),
      );
      return;
    }
    final row = _ParticipantInput()
      ..name.text = person.displayName
      ..participantPhone.text = PhoneNumberInputFormatter.formatPhoneForInput(
        person.phoneE164 ?? '',
      );
    _addRowListeners(row);
    setState(() => _rows.add(row));
    _scheduleDraftSave();
  }

  Future<void> _chooseAlternateRecipient(_ParticipantInput row) async {
    final candidates = <OnlineRecipientCandidate>[
      for (final participant in _rows)
        if (participant != row && participant.name.text.trim().isNotEmpty)
          OnlineRecipientCandidate(
            name: participant.name.text.trim(),
            phone: participant.participantPhone.text.trim(),
            source: OnlineRecipientSource.eventParticipant,
            participantId: participant.id,
          ),
    ];
    final seenContacts = <String>{};
    for (final participant in _rows) {
      if (participant == row ||
          !participant.usesAlternateRecipient ||
          participant.alternateRecipientParticipantId != null) {
        continue;
      }
      final name = participant.alternateRecipientName.text.trim();
      if (name.isEmpty) continue;
      final phone = participant.alternateRecipientPhone.text.trim();
      if (seenContacts.add('${name.toLowerCase()}|$phone')) {
        candidates.add(
          OnlineRecipientCandidate(
            name: name,
            phone: phone,
            source: OnlineRecipientSource.eventContact,
          ),
        );
      }
    }
    try {
      final people = await ref.read(personRepositoryProvider).getAll();
      for (final person in people) {
        if (person.displayName.trim().isEmpty) continue;
        candidates.add(
          OnlineRecipientCandidate(
            name: person.displayName,
            phone: person.phoneE164 ?? '',
            source: OnlineRecipientSource.localContact,
          ),
        );
      }
    } catch (_) {
      // Event participants remain selectable if the separate local registry fails.
    }
    if (!mounted) return;
    final choice = await showDialog<OnlineRecipientCandidate>(
      context: context,
      builder: (context) => OnlineRecipientPickerDialog(candidates: candidates),
    );
    if (choice == null || !mounted) return;
    if (choice.name.trim().toLowerCase() ==
        row.name.text.trim().toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escolha um contato diferente do participante.'),
        ),
      );
      return;
    }
    setState(() {
      row.usesAlternateRecipient = true;
      row.alternateRecipientParticipantId = choice.participantId;
      row.alternateRecipientName.text = choice.name;
      row.alternateRecipientPhone.text =
          PhoneNumberInputFormatter.formatPhoneForInput(choice.phone);
    });
    _scheduleDraftSave();
  }

  Future<void> _createAlternateRecipient(_ParticipantInput row) async {
    final contact = await showDialog<OnlineRecipientContact>(
      context: context,
      builder: (context) => const OnlineContactQuickCreateDialog(),
    );
    if (contact == null || !mounted) return;
    if (contact.name.trim().toLowerCase() ==
        row.name.text.trim().toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('O destinatário alternativo deve ser outra pessoa.'),
        ),
      );
      return;
    }
    setState(() {
      row.usesAlternateRecipient = true;
      row.alternateRecipientParticipantId = null;
      row.alternateRecipientName.text = contact.name;
      row.alternateRecipientPhone.text =
          PhoneNumberInputFormatter.formatPhoneForInput(
            contact.phoneE164 ?? '',
          );
    });
    _scheduleDraftSave();
  }

  Future<void> _confirmBulkActive(bool isActive) async {
    final selected = _rows
        .where((row) => _selectedParticipantIds.contains(row.id))
        .toList(growable: false);
    if (selected.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isActive ? 'Ativar participantes?' : 'Desativar participantes?',
        ),
        content: Text(
          '${selected.length} participante(s) serão ${isActive ? 'incluídos no' : 'retirados do'} sorteio. Você poderá revisar os dados antes de sortear.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(isActive ? 'Ativar' : 'Desativar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      for (final row in selected) {
        row.isActive = isActive;
      }
    });
    _scheduleDraftSave();
  }

  Future<void> _applyBulkGroup() async {
    final selected = _rows
        .where((row) => _selectedParticipantIds.contains(row.id))
        .toList(growable: false);
    if (selected.isEmpty || _groups.isEmpty) return;
    final choice = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (context) {
        var group = _groups.first;
        var add = true;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Alterar grupo em lote'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${selected.length} participante(s) selecionados.'),
                const SizedBox(height: 12),
                DropdownButtonFormField<_OnlineGroupInput>(
                  initialValue: group,
                  decoration: const InputDecoration(labelText: 'Grupo'),
                  items: [
                    for (final item in _groups)
                      DropdownMenuItem(
                        value: item,
                        child: Text(
                          item.name.text.trim().isEmpty
                              ? 'Novo grupo'
                              : item.name.text.trim(),
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => group = value);
                  },
                ),
                const SizedBox(height: 12),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Adicionar')),
                    ButtonSegment(value: false, label: Text('Remover')),
                  ],
                  selected: {add},
                  onSelectionChanged: (value) =>
                      setDialogState(() => add = value.first),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.pop(context, {'groupId': group.id, 'add': add}),
                child: Text(add ? 'Adicionar ao grupo' : 'Remover do grupo'),
              ),
            ],
          ),
        );
      },
    );
    if (choice == null || !mounted) return;
    final groupId = choice['groupId'] as String?;
    _OnlineGroupInput? group;
    for (final value in _groups) {
      if (value.id == groupId) {
        group = value;
        break;
      }
    }
    if (group == null) return;
    final selectedGroup = group;
    final add = choice['add'] as bool? ?? true;
    setState(() {
      for (final row in selected) {
        if (add) {
          selectedGroup.participantIds.add(row.id);
        } else {
          selectedGroup.participantIds.remove(row.id);
        }
      }
    });
    _scheduleDraftSave();
  }

  void _removeParticipant(_ParticipantInput row) {
    _removeRowListeners(row);
    for (final group in _groups) {
      group.participantIds.remove(row.id);
    }
    var detachedRecipients = 0;
    for (final recipient in _rows) {
      if (recipient.alternateRecipientParticipantId == row.id) {
        recipient.alternateRecipientParticipantId = null;
        detachedRecipients++;
      }
    }
    _selectedParticipantIds.remove(row.id);
    _rows.remove(row);
    row.dispose();
    setState(() {});
    _scheduleDraftSave();
    if (detachedRecipients > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Um contato vinculado saiu do evento. Revise quem receberá o link.',
          ),
        ),
      );
    }
  }

  void _removeGroup(_OnlineGroupInput group) {
    group.name.removeListener(_scheduleDraftSave);
    _groups.remove(group);
    group.dispose();
    setState(() {});
    _scheduleDraftSave();
  }

  Future<void> _openWhatsApp(OnlineLink link) async {
    final digits = link.recipientPhoneE164?.replaceAll(RegExp(r'[^0-9]'), '');
    final message =
        'Olá! Este é o seu link individual do amigo secreto: ${link.url}';
    final uri = Uri.https('wa.me', digits == null ? '/' : '/$digits', {
      'text': message,
    });
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível abrir o WhatsApp. Copie o link e tente novamente.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _revokeLink(OnlineLink link) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Revogar link?'),
        content: Text(
          'O link de ${link.participantName} deixará de mostrar o resultado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Revogar'),
          ),
        ],
      ),
    );
    if (confirmed != true || _createdEventId == null) return;
    try {
      final apiBaseUrl = const String.fromEnvironment(
        'ONLINE_DRAW_API_BASE_URL',
      );
      final token = Uri.parse(link.url).fragment.split('/').last;
      await OnlineDrawClient(
        apiBaseUrl: apiBaseUrl.replaceFirst(RegExp(r'/$'), ''),
        auth: FirebaseAuth.instance,
      ).revoke(eventId: _createdEventId!, token: token);
      if (mounted) {
        setState(() {
          _revokedLinks.add(link.url);
        });
        await _saveDraft();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível revogar o link. Tente novamente.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!FirebaseConfiguration.isConfigured) {
      return const _OnlineSetupNotice();
    }
    final user = _user;
    return DefaultTabController(
      length: 5,
      child: Builder(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: ListenableBuilder(
              listenable: Listenable.merge([_eventName, _draftSavedListenable]),
              builder: (context, _) => _OnlineWorkspaceAppBarTitle(
                eventName: _eventName.text.trim(),
                user: user,
                draftReady: _draftReady,
                draftSaved: _draftSaved,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Voltar à lista de eventos online',
                onPressed: () => context.go('/online'),
                icon: const Icon(Icons.list_alt),
              ),
              if (user != null) ...[
                if (_draftReady)
                  PopupMenuButton<String>(
                    tooltip: 'Ações do evento',
                    onSelected: (action) {
                      if (action == 'copy') {
                        _copyOnlineDraftToLocal();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'copy',
                        child: ListTile(
                          leading: Icon(Icons.copy_all_outlined),
                          title: Text('Copiar como evento local'),
                        ),
                      ),
                    ],
                  ),
                IconButton(
                  tooltip: 'Sair da conta',
                  onPressed: _busy ? null : _signOut,
                  icon: const Icon(Icons.logout),
                ),
              ],
            ],
          ),
          body: Column(
            children: [
              if (_busy) const LinearProgressIndicator(minHeight: 3),
              if (_error != null)
                _OnlineErrorBanner(
                  message: _error!,
                  onDismiss: () {
                    setState(() => _error = null);
                  },
                ),
              ValueListenableBuilder<bool>(
                valueListenable: _drawNeedsRefreshListenable,
                builder: (context, needsRefresh, _) =>
                    _links.isNotEmpty && needsRefresh
                    ? const _OnlineNotice(
                        icon: Icons.info_outline,
                        message: 'Os dados mudaram. Os links atuais ainda mostram o sorteio anterior; revise e refaça o sorteio para atualizá-los.',
                        isWarning: true,
                      )
                    : const SizedBox.shrink(),
              ),
              Expanded(
                child: user == null
                    ? _buildSignInPanel(context)
                    : OnlineEventWorkspace(
                        overviewTab: ListenableBuilder(
                          listenable: Listenable.merge([
                            _inputRevisionListenable,
                            _draftSavedListenable,
                            _drawNeedsRefreshListenable,
                          ]),
                          builder: (context, _) => _buildOverviewTab(context),
                        ),
                        eventTab: _buildEventTab(context),
                        participantsTab: ListenableBuilder(
                          listenable: _participantFilterRevisionListenable,
                          builder: (context, _) =>
                              _buildParticipantsTab(context),
                        ),
                        groupsTab: _buildGroupsTab(context),
                        reviewTab: _buildReviewTab(context),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignInPanel(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    child: Icon(
                      Icons.lock_person_outlined,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Entre para organizar seu evento',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sua conta protege a área de organização. Participantes não precisam entrar: cada um abre somente o próprio link.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  if (FirebaseConfiguration.configurationError
                      case final error?) ...[
                    _OnlineNotice(
                      icon: Icons.settings_outlined,
                      message: error,
                      isWarning: true,
                    ),
                    const SizedBox(height: 16),
                  ] else if (FirebaseConfiguration.useEmulators) ...[
                    const _OnlineNotice(
                      icon: Icons.science_outlined,
                      message: 'Modo de teste local: o login Google é simulado. Na janela aberta, use “Add new account” e crie uma conta fictícia; não informe a senha da sua conta Google real.',
                    ),
                    const SizedBox(height: 16),
                  ],
                  FilledButton.icon(
                    onPressed: _busy || !FirebaseConfiguration.canInitialize
                        ? null
                        : _signIn,
                    icon: const Icon(Icons.login),
                    label: const Text('Entrar com Google'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _buildEventTab(BuildContext context) => _stepList(
    context,
    step: 'ETAPA 1 DE 4',
    title: 'Dados do evento',
    subtitle: 'Dê um nome para encontrar e retomar este sorteio depois.',
    children: [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _eventName,
                enabled: _draftReady,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nome do evento',
                  hintText: 'Ex.: Amigo secreto da família',
                  prefixIcon: Icon(Icons.celebration_outlined),
                ),
              ),
              const SizedBox(height: 16),
              const _OnlineNotice(
                icon: Icons.visibility_off_outlined,
                message: 'O resultado é calculado no servidor. Nesta área você verá os links individuais, sem os pares do sorteio.',
              ),
              const SizedBox(height: 8),
              const _OnlineNotice(
                icon: Icons.save_outlined,
                message: 'O rascunho e os links ficam salvos neste navegador. Use o mesmo perfil e endereço para retomá-los.',
              ),
            ],
          ),
        ),
      ),
      _OnlineStepFooter(label: 'Continuar para participantes', nextIndex: 2),
    ],
  );

  Widget _buildOverviewTab(BuildContext context) {
    final active = _activeParticipants;
    final inactive = _registeredParticipants - active;
    final alternate = _rows
        .where(
          (row) =>
              row.usesAlternateRecipient && row.name.text.trim().isNotEmpty,
        )
        .length;
    final ownPhone = _rows
        .where(
          (row) =>
              row.name.text.trim().isNotEmpty &&
              row.participantPhone.text.trim().isNotEmpty,
        )
        .length;
    final pendingNames = _rows
        .where((row) => row.name.text.trim().isEmpty)
        .length;
    final pendingRecipients = _rows
        .where(
          (row) =>
              row.usesAlternateRecipient &&
              row.alternateRecipientName.text.trim().isEmpty,
        )
        .length;
    final pendingMessages = <String>[
      if (_eventName.text.trim().isEmpty) 'Informe o nome do evento.',
      if (pendingNames > 0) 'Preencha o nome de $pendingNames participante(s).',
      if (pendingRecipients > 0)
        'Preencha o nome de $pendingRecipients destinatário(s) alternativo(s).',
      if (active < 2) 'Ative pelo menos duas pessoas para sortear.',
    ];
    final validForDraw = pendingMessages.isEmpty;
    final status = _links.isNotEmpty
        ? 'Sorteado'
        : _draftReady && _draftSaved
        ? 'Rascunho salvo'
        : 'Em edição';
    return _stepList(
      context,
      step: 'PAINEL DO EVENTO',
      title: _eventName.text.trim().isEmpty
          ? 'Visão geral'
          : _eventName.text.trim(),
      subtitle: 'Acompanhe o cadastro e vá direto para a próxima tarefa. Os pares ficam ocultos nesta área.',
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _SummaryTile(
              icon: Icons.people_alt_outlined,
              label: 'Ativos',
              value: '$active',
            ),
            _SummaryTile(
              icon: Icons.person_off_outlined,
              label: 'Inativos',
              value: '$inactive',
            ),
            _SummaryTile(
              icon: Icons.phone_outlined,
              label: 'Com telefone próprio',
              value: '$ownPhone',
            ),
            _SummaryTile(
              icon: Icons.forward_to_inbox_outlined,
              label: 'Com outro destinatário',
              value: '$alternate',
            ),
            _SummaryTile(
              icon: Icons.groups_outlined,
              label: 'Grupos',
              value: '${_groups.length}',
            ),
            _SummaryTile(
              icon: Icons.fact_check_outlined,
              label: 'Situação',
              value: status,
            ),
          ],
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Próximas ações',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  !validForDraw
                      ? 'Antes do sorteio, confira estas pendências:'
                      : _links.isEmpty
                      ? 'Revise participantes e grupos antes de gerar os links individuais.'
                      : 'Links criados. Encaminhe cada um ao destinatário correto e confirme manualmente o envio.',
                ),
                if (pendingMessages.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final message in pendingMessages)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• $message',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () =>
                          DefaultTabController.of(context).animateTo(1),
                      icon: const Icon(Icons.event_outlined),
                      label: const Text('Dados do evento'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          DefaultTabController.of(context).animateTo(2),
                      icon: const Icon(Icons.people_outline),
                      label: const Text('Participantes'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          DefaultTabController.of(context).animateTo(3),
                      icon: const Icon(Icons.groups_outlined),
                      label: const Text('Grupos'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          DefaultTabController.of(context).animateTo(4),
                      icon: Icon(_links.isEmpty ? Icons.shuffle : Icons.link),
                      label: Text(
                        _links.isEmpty ? 'Revisar e sortear' : 'Ver links',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const _OnlineNotice(
          icon: Icons.visibility_off_outlined,
          message: 'A visão geral nunca mostra quem tirou quem. Os resultados são acessados apenas pelo link individual.',
        ),
      ],
    );
  }

  Widget _buildParticipantsTab(BuildContext context) {
    final activeCount = _activeParticipants;
    final query = _participantSearch.text.trim().toLowerCase();
    final visibleRows = _rows
        .where((row) {
          if (_participantFilter == _ParticipantStatusFilter.active &&
              !row.isActive) {
            return false;
          }
          if (_participantFilter == _ParticipantStatusFilter.inactive &&
              row.isActive) {
            return false;
          }
          return query.isEmpty ||
              [
                row.name.text,
                row.participantPhone.text,
                row.alternateRecipientName.text,
                row.alternateRecipientPhone.text,
              ].any((value) => value.trim().toLowerCase().contains(query));
        })
        .toList(growable: false);
    final selectedVisibleCount = visibleRows
        .where((row) => _selectedParticipantIds.contains(row.id))
        .length;
    final allVisibleSelected =
        visibleRows.isNotEmpty && selectedVisibleCount == visibleRows.length;
    return _stepList(
      context,
      step: 'ETAPA 2 DE 4',
      title: 'Participantes',
      subtitle: 'Pesquise, filtre e edite os detalhes somente quando precisar. O telefone próprio é o destinatário padrão.',
      trailing: _CountBadge(
        label: '$activeCount ativos',
        icon: Icons.people_alt_outlined,
      ),
      children: [
        _OnlineNotice(
          icon: Icons.info_outline,
          message: 'Por padrão, o link vai para o próprio participante. Adicione um contato alternativo somente quando necessário; o resultado continua pertencendo ao participante.',
        ),
        TextField(
          controller: _participantSearch,
          enabled: _draftReady,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: 'Buscar participante',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _participantSearch.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar busca',
                    onPressed: _participantSearch.clear,
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final filter in _ParticipantStatusFilter.values)
              ChoiceChip(
                label: Text(filter.label),
                selected: _participantFilter == filter,
                onSelected: !_draftReady
                    ? null
                    : (_) => setState(() => _participantFilter = filter),
              ),
          ],
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Checkbox(
                  tristate: true,
                  value: selectedVisibleCount == 0
                      ? false
                      : allVisibleSelected
                      ? true
                      : null,
                  onChanged: !_draftReady || visibleRows.isEmpty
                      ? null
                      : (value) => setState(() {
                          if (value == true) {
                            _selectedParticipantIds.addAll(
                              visibleRows.map((row) => row.id),
                            );
                          } else {
                            _selectedParticipantIds.removeAll(
                              visibleRows.map((row) => row.id),
                            );
                          }
                        }),
                ),
                Expanded(
                  child: Text(
                    '${visibleRows.length} exibido(s) · ${_selectedParticipantIds.length} selecionado(s)',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                if (_selectedParticipantIds.isNotEmpty)
                  IconButton(
                    tooltip: 'Limpar seleção',
                    onPressed: () => setState(_selectedParticipantIds.clear),
                    icon: const Icon(Icons.deselect_outlined),
                  ),
              ],
            ),
          ),
        ),
        if (_selectedParticipantIds.isNotEmpty)
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: !_draftReady
                        ? null
                        : () => _confirmBulkActive(true),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Ativar'),
                  ),
                  TextButton.icon(
                    onPressed: !_draftReady
                        ? null
                        : () => _confirmBulkActive(false),
                    icon: const Icon(Icons.pause_circle_outline),
                    label: const Text('Desativar'),
                  ),
                  TextButton.icon(
                    onPressed: !_draftReady || _groups.isEmpty
                        ? null
                        : _applyBulkGroup,
                    icon: const Icon(Icons.groups_outlined),
                    label: const Text('Alterar grupo'),
                  ),
                ],
              ),
            ),
          ),
        if (visibleRows.isEmpty)
          _OnlineEmptyCard(
            icon: Icons.person_search_outlined,
            title: _rows.isEmpty ? 'Nenhum participante' : 'Nada encontrado',
            message: _rows.isEmpty
                ? 'Adicione alguém digitando os dados ou reutilizando um contato cadastrado.'
                : 'Ajuste a busca ou o filtro para encontrar participantes.',
          ),
        for (final row in visibleRows)
          _OnlineParticipantCard(
            key: ValueKey(row.id),
            row: row,
            index: _rows.indexOf(row),
            enabled: _draftReady,
            canRemove: _rows.length > 1,
            selected: _selectedParticipantIds.contains(row.id),
            groups: _groups,
            onSelectedChanged: (value) => setState(() {
              if (value) {
                _selectedParticipantIds.add(row.id);
              } else {
                _selectedParticipantIds.remove(row.id);
              }
            }),
            onActiveChanged: (value) {
              setState(() => row.isActive = value);
              _scheduleDraftSave();
            },
            onAlternateRecipientChanged: (value) {
              setState(() => row.usesAlternateRecipient = value);
              _scheduleDraftSave();
            },
            onRemove: () => _removeParticipant(row),
            onGroupChanged: (group, value) {
              setState(() {
                if (value) {
                  group.participantIds.add(row.id);
                } else {
                  group.participantIds.remove(row.id);
                }
              });
              _scheduleDraftSave();
            },
            onCreateGroup: () => _addGroup(initialParticipantId: row.id),
            onChooseRecipient: () => _chooseAlternateRecipient(row),
            onCreateRecipient: () => _createAlternateRecipient(row),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: !_draftReady || _rows.length >= 200
                  ? null
                  : () {
                      final row = _ParticipantInput();
                      _addRowListeners(row);
                      setState(() => _rows.add(row));
                      _scheduleDraftSave();
                    },
              icon: const Icon(Icons.person_add_alt_1),
              label: Text(
                _rows.length >= 200
                    ? 'Limite de 200 atingido'
                    : 'Adicionar participante',
              ),
            ),
            OutlinedButton.icon(
              onPressed: !_draftReady || _rows.length >= 200
                  ? null
                  : _addParticipantFromContact,
              icon: const Icon(Icons.person_search_outlined),
              label: const Text('Reutilizar cadastro'),
            ),
          ],
        ),
        _OnlineStepFooter(label: 'Continuar para grupos', nextIndex: 3),
      ],
    );
  }

  Widget _buildGroupsTab(BuildContext context) => _stepList(
    context,
    step: 'ETAPA 3 DE 4',
    title: 'Grupos e restrições',
    subtitle: 'Escolha quais pessoas não podem tirar umas às outras.',
    children: [
      const _OnlineNotice(
        icon: Icons.groups_2_outlined,
        message: 'A restrição vale para cada grupo em que estiver ativada. Ela não é herdada do responsável. Grupos online são independentes dos grupos locais.',
      ),
      if (_groups.isEmpty)
        const _OnlineEmptyCard(
          icon: Icons.group_add_outlined,
          title: 'Nenhum grupo criado',
          message: 'Se houver famílias ou casais que não devem se sortear entre si, crie os grupos aqui.',
        ),
      for (final group in _groups)
        Card(
          key: ValueKey('group-card-${group.id}'),
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            key: ValueKey(group.id),
            initiallyExpanded: false,
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              child: Icon(
                group.type == GroupType.family
                    ? Icons.home_outlined
                    : group.type == GroupType.couple
                    ? Icons.favorite_outline
                    : Icons.groups_outlined,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
            title: ListenableBuilder(
              listenable: group.name,
              builder: (context, _) => Text(
                group.name.text.trim().isEmpty
                    ? 'Novo grupo'
                    : group.name.text.trim(),
              ),
            ),
            subtitle: Text(
              '${group.type.label} · ${group.participantIds.length} pessoas · '
              '${group.restrictionEnabled ? 'restrição ativa' : 'sem restrição'}',
            ),
            childrenPadding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: TextField(
                    controller: group.name,
                    enabled: _draftReady,
                    maxLines: 1,
                    expands: false,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Nome do grupo',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<GroupType>(
                initialValue: group.type,
                decoration: const InputDecoration(labelText: 'Tipo de grupo'),
                items: [
                  for (final type in GroupType.values)
                    DropdownMenuItem(value: type, child: Text(type.label)),
                ],
                onChanged: !_draftReady
                    ? null
                    : (value) {
                        if (value == null) return;
                        setState(() => group.type = value);
                        _scheduleDraftSave();
                      },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Impedir sorteios dentro do grupo'),
                subtitle: const Text(
                  'Os integrantes ainda podem tirar uns aos outros se desligada.',
                ),
                value: group.restrictionEnabled,
                onChanged: !_draftReady
                    ? null
                    : (value) {
                        setState(() => group.restrictionEnabled = value);
                        _scheduleDraftSave();
                      },
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Participantes do grupo',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              for (final row in _rows)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: group.participantIds.contains(row.id),
                  title: Text(
                    row.name.text.trim().isEmpty
                        ? 'Participante ${_rows.indexOf(row) + 1}'
                        : row.name.text.trim(),
                  ),
                  onChanged: !_draftReady
                      ? null
                      : (selected) {
                          setState(() {
                            if (selected == true) {
                              group.participantIds.add(row.id);
                            } else {
                              group.participantIds.remove(row.id);
                            }
                          });
                          _scheduleDraftSave();
                        },
                ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: !_draftReady ? null : () => _removeGroup(group),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remover grupo'),
                ),
              ),
            ],
          ),
        ),
      OutlinedButton.icon(
        onPressed: !_draftReady ? null : _addGroup,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar grupo'),
      ),
      _OnlineStepFooter(label: 'Continuar para revisão', nextIndex: 4),
    ],
  );

  Widget _buildReviewTab(BuildContext context) {
    final activeCount = _activeParticipants;
    final restrictedGroupCount = _groups
        .where((group) => group.restrictionEnabled)
        .length;
    return _stepList(
      context,
      step: 'ETAPA 4 DE 4',
      title: _links.isEmpty ? 'Revisar e sortear' : 'Revisão e links',
      subtitle: _links.isEmpty
          ? 'Confira os dados antes de confirmar o sorteio.'
          : 'Envie cada link para o destinatário correto. Os pares continuam ocultos.',
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _SummaryTile(
              icon: Icons.people_alt_outlined,
              label: 'Participantes ativos',
              value: '$activeCount',
            ),
            _SummaryTile(
              icon: Icons.groups_outlined,
              label: 'Grupos restritos',
              value: '$restrictedGroupCount',
            ),
            _SummaryTile(
              icon: _links.isEmpty
                  ? Icons.pending_actions_outlined
                  : Icons.link_outlined,
              label: 'Estado',
              value: _links.isEmpty ? 'Rascunho' : '${_links.length} links',
            ),
          ],
        ),
        const SizedBox(height: 8),
        const _OnlineNotice(
          icon: Icons.shield_outlined,
          message: 'O servidor guarda o sorteio, mas não devolve os pares para esta tela. Quem receber um link poderá abrir aquele resultado.',
        ),
        if (_links.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pronto para sortear?',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'O sorteio será salvo antes de gerar os links. Nenhuma mensagem é enviada automaticamente.',
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: !_draftReady || _busy
                        ? null
                        : _confirmAndCreateDraw,
                    icon: const Icon(Icons.shuffle),
                    label: const Text('Sortear e gerar links'),
                  ),
                ],
              ),
            ),
          )
        else ...[
          if (_drawNeedsRefresh)
            const _OnlineNotice(
              icon: Icons.warning_amber_outlined,
              message: 'Há alterações desde o sorteio. Refazer o sorteio invalida os links anteriores.',
              isWarning: true,
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.link,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Links individuais',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              'Confira o participante e o destinatário. Encaminhe manualmente pelo WhatsApp.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _exportAuditReport,
                        icon: const Icon(Icons.fact_check_outlined),
                        label: const Text('Exportar auditoria'),
                      ),
                      OutlinedButton.icon(
                        onPressed: !_draftReady || _busy
                            ? null
                            : _confirmAndCreateDraw,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refazer sorteio'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          for (final link in _links)
            _OnlineLinkCard(
              link: link,
              revoked: _revokedLinks.contains(link.url),
              onWhatsApp: () => _openWhatsApp(link),
              onRevoke: () => _revokeLink(link),
            ),
        ],
      ],
    );
  }

  Widget _stepList(
    BuildContext context, {
    required String step,
    required String title,
    required String subtitle,
    Widget? trailing,
    required List<Widget> children,
  }) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
    children: [
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 940),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _OnlineSectionHeading(
                step: step,
                title: title,
                subtitle: subtitle,
                trailing: trailing,
              ),
              const SizedBox(height: 20),
              ...children.map(
                (child) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _ParticipantInput {
  _ParticipantInput({String? id}) : id = id ?? const Uuid().v4();

  final String id;
  final name = TextEditingController();
  final participantPhone = TextEditingController();
  final alternateRecipientName = TextEditingController();
  final alternateRecipientPhone = TextEditingController();
  String? alternateRecipientParticipantId;
  final nameScrollController = ScrollController(keepScrollOffset: false);
  final participantPhoneScrollController = ScrollController(
    keepScrollOffset: false,
  );
  final alternateNameScrollController = ScrollController(
    keepScrollOffset: false,
  );
  final alternatePhoneScrollController = ScrollController(
    keepScrollOffset: false,
  );
  bool usesAlternateRecipient = false;
  bool isActive = true;

  String get resolvedRecipientName => usesAlternateRecipient
      ? alternateRecipientName.text.trim()
      : name.text.trim();

  String get resolvedRecipientPhone => usesAlternateRecipient
      ? alternateRecipientPhone.text.trim()
      : participantPhone.text.trim();

  void dispose() {
    name.dispose();
    participantPhone.dispose();
    alternateRecipientName.dispose();
    alternateRecipientPhone.dispose();
    nameScrollController.dispose();
    participantPhoneScrollController.dispose();
    alternateNameScrollController.dispose();
    alternatePhoneScrollController.dispose();
  }
}

enum _ParticipantStatusFilter {
  all('Todos'),
  active('Ativos'),
  inactive('Inativos');

  const _ParticipantStatusFilter(this.label);
  final String label;
}

class _OnlineGroupInput {
  _OnlineGroupInput({
    String? id,
    String name = '',
    this.type = GroupType.family,
    this.restrictionEnabled = true,
    Set<String>? participantIds,
  }) : id = id ?? const Uuid().v4(),
       name = TextEditingController(text: name),
       participantIds = participantIds ?? <String>{};

  final String id;
  final TextEditingController name;
  GroupType type;
  bool restrictionEnabled;
  final Set<String> participantIds;

  void dispose() => name.dispose();
}

class _OnlineWorkspaceAppBarTitle extends StatelessWidget {
  const _OnlineWorkspaceAppBarTitle({
    required this.eventName,
    required this.user,
    required this.draftReady,
    required this.draftSaved,
  });

  final String eventName;
  final User? user;
  final bool draftReady;
  final bool draftSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = !draftReady
        ? 'Carregando rascunho'
        : eventName.isEmpty
        ? 'Pronto para começar'
        : draftSaved
        ? 'Salvo neste dispositivo'
        : 'Salvando alterações';
    final eventTitle = eventName.isEmpty ? 'Evento online' : eventName;
    final accountStatus = user == null
        ? 'Entre com Google para continuar'
        : 'Conectado como ${user!.displayName ?? user!.email ?? 'organizador'}';
    final isSaved = draftReady && (draftSaved || eventName.isEmpty);
    final compactStatus = !draftReady
        ? 'Carregando'
        : isSaved
        ? 'Salvo'
        : 'Salvando';

    return Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eventTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                accountStatus,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: status,
          child: Semantics(
            label: status,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSaved ? Icons.save_outlined : Icons.sync,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  compactStatus,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OnlineErrorBanner extends StatelessWidget {
  const _OnlineErrorBanner({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040),
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          decoration: BoxDecoration(
            color: colors.errorContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(Icons.error_outline, color: colors.onErrorContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onErrorContainer),
                ),
              ),
              IconButton(
                tooltip: 'Ver detalhes do erro',
                onPressed: () => _showDetails(context),
                icon: Icon(Icons.info_outline, color: colors.onErrorContainer),
              ),
              IconButton(
                tooltip: 'Dispensar aviso',
                onPressed: onDismiss,
                icon: Icon(Icons.close, color: colors.onErrorContainer),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showDetails(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Detalhes do erro'),
      content: SingleChildScrollView(child: Text(message)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Fechar'),
        ),
      ],
    ),
  );
}

class _OnlineNotice extends StatelessWidget {
  const _OnlineNotice({
    required this.icon,
    required this.message,
    this.isWarning = false,
  });

  final IconData icon;
  final String message;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = isWarning
        ? colors.tertiaryContainer
        : colors.secondaryContainer;
    final foreground = isWarning
        ? colors.onTertiaryContainer
        : colors.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnlineSectionHeading extends StatelessWidget {
  const _OnlineSectionHeading({
    required this.step,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String step;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          step,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
      ),
      const SizedBox(height: 10),
      Text(title, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 4),
      Text(
        subtitle,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      if (trailing != null) ...[const SizedBox(height: 10), trailing!],
    ],
  );
}

class _OnlineParticipantCard extends StatelessWidget {
  const _OnlineParticipantCard({
    super.key,
    required this.row,
    required this.index,
    required this.enabled,
    required this.canRemove,
    required this.selected,
    required this.groups,
    required this.onSelectedChanged,
    required this.onActiveChanged,
    required this.onAlternateRecipientChanged,
    required this.onRemove,
    required this.onGroupChanged,
    required this.onCreateGroup,
    required this.onChooseRecipient,
    required this.onCreateRecipient,
  });

  final _ParticipantInput row;
  final int index;
  final bool enabled;
  final bool canRemove;
  final bool selected;
  final List<_OnlineGroupInput> groups;
  final ValueChanged<bool> onSelectedChanged;
  final ValueChanged<bool> onActiveChanged;
  final ValueChanged<bool> onAlternateRecipientChanged;
  final VoidCallback onRemove;
  final void Function(_OnlineGroupInput group, bool selected) onGroupChanged;
  final VoidCallback onCreateGroup;
  final VoidCallback onChooseRecipient;
  final VoidCallback onCreateRecipient;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final inputTextStyle = theme.textTheme.bodyLarge?.copyWith(
      color: colorScheme.onSurface,
      backgroundColor: Colors.transparent,
    );
    final inputLabelStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final linkedRecipient = row.alternateRecipientParticipantId != null;
    final summaryListenable = Listenable.merge([
      row.name,
      row.participantPhone,
      row.alternateRecipientName,
      row.alternateRecipientPhone,
    ]);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: PageStorageKey<String>('online-participant-${row.id}'),
        initiallyExpanded: false,
        tilePadding: const EdgeInsets.symmetric(horizontal: 8),
        leading: Checkbox(
          value: selected,
          onChanged: enabled
              ? (value) => onSelectedChanged(value ?? false)
              : null,
        ),
        title: ListenableBuilder(
          listenable: summaryListenable,
          builder: (context, _) => Text(
            row.name.text.trim().isEmpty
                ? 'Participante ${index + 1}'
                : row.name.text.trim(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        subtitle: ListenableBuilder(
          listenable: summaryListenable,
          builder: (context, _) => Text(
            '${row.isActive ? 'Ativo' : 'Inativo'} · Link para ${row.resolvedRecipientName.isEmpty ? 'definir destinatário' : row.resolvedRecipientName} · ${row.resolvedRecipientPhone.trim().isEmpty ? 'encaminhamento manual' : formatPhoneForDisplay(row.resolvedRecipientPhone.trim())}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Switch(
          value: row.isActive,
          onChanged: enabled ? onActiveChanged : null,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: TextField(
                controller: row.name,
                scrollController: row.nameScrollController,
                enabled: enabled,
                style: inputTextStyle,
                cursorColor: colorScheme.primary,
                maxLines: 1,
                expands: false,
                textCapitalization: TextCapitalization.words,
                maxLength: 120,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: colorScheme.surfaceContainerLow,
                  labelStyle: inputLabelStyle,
                  hintStyle: inputLabelStyle,
                  labelText: 'Nome do participante',
                  prefixIcon: Icon(Icons.person_outline),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  counterText: '',
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: row.participantPhone,
                    scrollController: row.participantPhoneScrollController,
                    enabled: enabled,
                    style: inputTextStyle,
                    cursorColor: colorScheme.primary,
                    maxLines: 1,
                    expands: false,
                    keyboardType: TextInputType.phone,
                    inputFormatters: const [PhoneNumberInputFormatter()],
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: colorScheme.surfaceContainerLow,
                      labelStyle: inputLabelStyle,
                      hintStyle: inputLabelStyle,
                      labelText: 'Telefone do participante (opcional)',
                      hintText: '(11) 99999-9999',
                      prefixIcon: const Icon(Icons.call_outlined),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'DDD e número; para outro país, comece com +.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Outra pessoa receberá o link'),
            subtitle: const Text(
              'O resultado continuará sendo deste participante.',
            ),
            value: row.usesAlternateRecipient,
            onChanged: enabled ? onAlternateRecipientChanged : null,
          ),
          if (row.usesAlternateRecipient) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: enabled ? onChooseRecipient : null,
                    icon: const Icon(Icons.person_search_outlined),
                    label: const Text('Escolher contato'),
                  ),
                  TextButton.icon(
                    onPressed: enabled ? onCreateRecipient : null,
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Novo contato'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (linkedRecipient) ...[
              Text(
                'Vinculado a um participante deste evento. Nome e telefone acompanham as alterações no cadastro dele.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: TextField(
                  controller: row.alternateRecipientName,
                  scrollController: row.alternateNameScrollController,
                  enabled: enabled,
                  readOnly: linkedRecipient,
                  style: inputTextStyle,
                  cursorColor: colorScheme.primary,
                  maxLines: 1,
                  expands: false,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 120,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: colorScheme.surfaceContainerLow,
                    labelStyle: inputLabelStyle,
                    hintStyle: inputLabelStyle,
                    labelText: 'Nome de quem receberá o link',
                    prefixIcon: Icon(Icons.forward_to_inbox_outlined),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    counterText: '',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: row.alternateRecipientPhone,
                      scrollController: row.alternatePhoneScrollController,
                      enabled: enabled,
                      readOnly: linkedRecipient,
                      style: inputTextStyle,
                      cursorColor: colorScheme.primary,
                      maxLines: 1,
                      expands: false,
                      keyboardType: TextInputType.phone,
                      inputFormatters: const [PhoneNumberInputFormatter()],
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: colorScheme.surfaceContainerLow,
                        labelStyle: inputLabelStyle,
                        hintStyle: inputLabelStyle,
                        labelText: 'WhatsApp do contato (opcional)',
                        hintText: '(11) 99999-9999',
                        prefixIcon: const Icon(Icons.call_outlined),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sem telefone, encaminhe o link manualmente.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Grupos',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          if (groups.isEmpty)
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Crie um grupo se houver pessoas que não devem se sortear.',
                ),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final group in groups)
                  FilterChip(
                    label: Text(
                      group.name.text.trim().isEmpty
                          ? 'Novo grupo'
                          : group.name.text.trim(),
                    ),
                    selected: group.participantIds.contains(row.id),
                    onSelected: !enabled
                        ? null
                        : (value) => onGroupChanged(group, value),
                  ),
              ],
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: enabled ? onCreateGroup : null,
              icon: const Icon(Icons.group_add_outlined),
              label: const Text('Criar grupo e incluir aqui'),
            ),
          ),
          const Divider(),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: 8,
              children: [
                if (canRemove)
                  TextButton.icon(
                    onPressed: enabled ? onRemove : null,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remover participante'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnlineStepFooter extends StatelessWidget {
  const _OnlineStepFooter({required this.label, required this.nextIndex});

  final String label;
  final int nextIndex;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: FilledButton.tonalIcon(
      onPressed: () => DefaultTabController.of(context).animateTo(nextIndex),
      icon: const Icon(Icons.arrow_forward),
      label: Text(label),
    ),
  );
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      Chip(avatar: Icon(icon, size: 18), label: Text(label));
}

class _OnlineEmptyCard extends StatelessWidget {
  const _OnlineEmptyCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 30, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(message),
        ],
      ),
    ),
  );
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: MediaQuery.sizeOf(context).width < 600
        ? MediaQuery.sizeOf(context).width - 64
        : 190,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 3),
            Text(value, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    ),
  );
}

class _OnlineLinkCard extends StatelessWidget {
  const _OnlineLinkCard({
    required this.link,
    required this.revoked,
    required this.onWhatsApp,
    required this.onRevoke,
  });

  final OnlineLink link;
  final bool revoked;
  final VoidCallback onWhatsApp;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.person_outline,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      link.participantName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      link.recipientPhoneE164?.isEmpty ?? true
                          ? 'Enviar para ${link.recipientName} · sem telefone, encaminhe manualmente'
                          : 'Enviar para ${link.recipientName} · ${formatPhoneForDisplay(link.recipientPhoneE164)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (revoked)
                const Chip(
                  avatar: Icon(Icons.link_off, size: 18),
                  label: Text('Revogado'),
                ),
            ],
          ),
          if (!revoked) ...[
            const SizedBox(height: 14),
            SelectableText(
              link.url,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: onWhatsApp,
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('Preparar WhatsApp'),
                ),
                OutlinedButton.icon(
                  onPressed: onRevoke,
                  icon: const Icon(Icons.link_off_outlined),
                  label: const Text('Revogar link'),
                ),
              ],
            ),
          ],
        ],
      ),
    ),
  );
}

class _OnlineSetupNotice extends StatelessWidget {
  const _OnlineSetupNotice();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sorteio online')),
    body: const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'O modo online precisa da configuração do Firebase e do endereço do servidor. Siga a seção “Configurar modo online” no README.',
        ),
      ),
    ),
  );
}
