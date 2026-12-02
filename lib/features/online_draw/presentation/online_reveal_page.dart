import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/firebase_configuration.dart';
import '../data/online_draw_client.dart';

class OnlineRevealPage extends StatefulWidget {
  const OnlineRevealPage({super.key, required this.token, this.loadResult});

  final String token;
  final Future<OnlineResult?> Function(String token)? loadResult;

  @override
  State<OnlineRevealPage> createState() => _OnlineRevealPageState();
}

class _OnlineRevealPageState extends State<OnlineRevealPage> {
  late Future<OnlineResult?> _result;

  @override
  void initState() {
    super.initState();
    _result = _load();
  }

  Future<OnlineResult?> _load() {
    final testLoader = widget.loadResult;
    if (testLoader != null) return testLoader(widget.token);
    final api = const String.fromEnvironment('ONLINE_DRAW_API_BASE_URL');
    if (api.isEmpty || !FirebaseConfiguration.canInitialize) {
      return Future.error(const OnlineDrawClientException());
    }
    return OnlineDrawClient(
      apiBaseUrl: api,
      auth: FirebaseAuth.instance,
    ).reveal(widget.token);
  }

  void _retry() {
    final nextResult = _load();
    setState(() {
      _result = nextResult;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Seu amigo secreto'), centerTitle: true),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.primaryContainer.withValues(alpha: 0.58),
              colors.surface,
            ],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: FutureBuilder<OnlineResult?>(
              future: _result,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const _RevealStatusCard(
                    icon: Icons.card_giftcard_outlined,
                    title: 'Abrindo seu resultado',
                    message: 'Estamos verificando seu link individual. Só um instante.',
                    isLoading: true,
                  );
                }
                if (snapshot.hasError) {
                  return _RevealStatusCard(
                    icon: Icons.wifi_off_outlined,
                    title: 'Não foi possível carregar agora',
                    message: 'Confira sua conexão e tente novamente. Se o problema continuar, peça ajuda ao organizador.',
                    action: FilledButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tentar novamente'),
                    ),
                  );
                }
                final result = snapshot.data;
                if (result == null) {
                  return const _RevealStatusCard(
                    icon: Icons.link_off_outlined,
                    title: 'Este link não está disponível',
                    message: 'Ele pode estar incorreto ou ter sido revogado. Peça ao organizador um novo link individual.',
                  );
                }
                return _RevealResult(result: result);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RevealResult extends StatelessWidget {
  const _RevealResult({required this.result});

  final OnlineResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          elevation: 0,
          color: colors.surface,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    Icons.celebration_outlined,
                    size: 36,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Seu resultado está pronto',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Olá, ${result.participantName}. Este resultado é pessoal e só aparece neste link individual.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.card_giftcard,
                        color: colors.primary,
                        size: 30,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Você tirou',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        result.receiverName,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const _RevealPrivacyNote(
                  icon: Icons.bookmark_border,
                  message: 'Guarde este link para consultar seu resultado novamente.',
                ),
                const SizedBox(height: 10),
                const _RevealPrivacyNote(
                  icon: Icons.visibility_off_outlined,
                  message: 'Evite compartilhar o link: qualquer pessoa que o tenha poderá abrir este mesmo resultado.',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RevealStatusCard extends StatelessWidget {
  const _RevealStatusCard({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.isLoading = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: colors.secondaryContainer,
                  child: Icon(
                    icon,
                    color: colors.onSecondaryContainer,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
                if (isLoading) ...[
                  const SizedBox(height: 24),
                  const CircularProgressIndicator(),
                ],
                if (action != null) ...[const SizedBox(height: 20), action!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RevealPrivacyNote extends StatelessWidget {
  const _RevealPrivacyNote({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 10),
      Expanded(child: Text(message)),
    ],
  );
}
