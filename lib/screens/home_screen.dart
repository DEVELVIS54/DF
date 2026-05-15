// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../config/routes.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../widgets/fx_logo.dart';
import '../widgets/message_bubble.dart';
import '../widgets/typing_indicator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _inputCtrl.addListener(() {
      final t = _inputCtrl.text.trim().isNotEmpty;
      if (t != _hasText) setState(() => _hasText = t);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().loadConversations();
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _send() {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    _inputCtrl.clear();
    context.read<ChatProvider>().sendMessage(text).then((_) => _scrollToBottom());
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _newConversation() {
    context.read<ChatProvider>().newConversation();
    Navigator.pop(context); // ferme drawer si ouvert
  }

  void _openSettings() {
    _scaffoldKey.currentState?.closeDrawer();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      Navigator.pushNamed(context, AppRoutes.settings);
    });
  }

  void _openConv(int id, String titre) {
    Navigator.pop(context);
    Future.delayed(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      Navigator.pushNamed(context, AppRoutes.chat,
          arguments: {'conversationId': id, 'titre': titre}).then((_) {
        context.read<ChatProvider>().loadConversations();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(builder: (_, chat, __) {
      final hasConversation = chat.messages.isNotEmpty || chat.isTyping;
      if (hasConversation) _scrollToBottom();

      return Scaffold(
        key: _scaffoldKey,
        backgroundColor: const Color(0xFF1C1C1C),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1C1C1C),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.menu, color: Colors.white, size: 24),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          centerTitle: true,
          title: hasConversation
              ? Text(
            chat.currentTitre ?? 'Nouvelle conversation',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600),
          )
              : RichText(
            text: const TextSpan(children: [
              TextSpan(
                  text: 'Faso',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              TextSpan(
                  text: 'X IA',
                  style: TextStyle(
                      color: AppColors.or,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
            ]),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(0.5),
            child: Divider(
                height: 0.5,
                thickness: 0.5,
                color: Colors.white.withValues(alpha: 0.06)),
          ),
        ),
        drawer: _SideMenu(
          onNewConversation: _newConversation,
          onOpenConv: _openConv,
          onOpenSettings: _openSettings,
        ),
        body: Column(
          children: [
            Expanded(
              child: !hasConversation
                  ? _EmptyHome()
                  : ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                itemCount: chat.messages.length + (chat.isTyping ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i == chat.messages.length) {
                    return const TypingIndicator();
                  }
                  return MessageBubble(message: chat.messages[i]);
                },
              ),
            ),
            if (chat.error != null)
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: AppColors.rouge.withValues(alpha: 0.08),
                child: Text(
                  chat.error!.contains('429')
                      ? 'Limite atteinte. Réessayez dans quelques instants.'
                      : 'Erreur de connexion. Vérifiez votre réseau.',
                  style:
                  const TextStyle(color: AppColors.rouge, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            _BottomInput(
              controller: _inputCtrl,
              hasText: _hasText,
              enabled: !chat.isTyping,
              onSend: _send,
              onPlus: () => Navigator.pushNamed(context, AppRoutes.upload),
            ),
          ],
        ),
      );
    });
  }
}

// ─── État vide ────────────────────────────────────────────────────────────────

class _EmptyHome extends StatefulWidget {
  @override
  State<_EmptyHome> createState() => _EmptyHomeState();
}

class _EmptyHomeState extends State<_EmptyHome>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _scale = Tween<double>(begin: 0.7, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const FxLogo(size: 72, showBorder: false),
              const SizedBox(height: 24),
              const Text(
                'Comment puis-je\nvous aider ?',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    height: 1.2),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ─── Barre de saisie ─────────────────────────────────────────────────────────

class _BottomInput extends StatelessWidget {
  final TextEditingController controller;
  final bool hasText;
  final bool enabled;
  final VoidCallback onSend;
  final VoidCallback onPlus;

  const _BottomInput({
    required this.controller,
    required this.hasText,
    required this.enabled,
    required this.onSend,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: Colors.white.withValues(alpha: 0.08), width: 0.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: controller,
            enabled: enabled,
            maxLines: 4,
            minLines: 1,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: const InputDecoration(
              hintText: 'Discuter avec FasoX IA...',
              hintStyle: TextStyle(color: Colors.white38, fontSize: 16),
              border: InputBorder.none,
              contentPadding:
              EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Row(
              children: [
                _CircleBtn(icon: Icons.add, onTap: onPlus),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: (hasText && enabled)
                      ? GestureDetector(
                    key: const ValueKey('send'),
                    onTap: onSend,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                          color: AppColors.or, shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_upward,
                          color: AppColors.noir, size: 20),
                    ),
                  )
                      : const SizedBox(
                      key: ValueKey('empty'), width: 36, height: 36),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
              color: Colors.white.withValues(alpha: 0.15), width: 0.8),
        ),
        child: Icon(icon, color: Colors.white54, size: 20),
      ),
    );
  }
}

// ─── Menu latéral ─────────────────────────────────────────────────────────────

class _SideMenu extends StatelessWidget {
  final VoidCallback onNewConversation;
  final void Function(int, String) onOpenConv;
  final VoidCallback onOpenSettings;
  const _SideMenu(
      {required this.onNewConversation, required this.onOpenConv, required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF1C1C1C),
      child: SafeArea(
        child:
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('FasoX IA',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700)),
                IconButton(
                  icon: const Icon(Icons.settings_outlined,
                      color: Colors.white54, size: 22),
                  onPressed: onOpenSettings,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _MenuRow(
            icon: Icons.add_circle_outline,
            label: 'Nouvelle conversation',
            color: AppColors.or,
            onTap: onNewConversation,
          ),
          _MenuRow(
            icon: Icons.upload_file_outlined,
            label: 'Documents',
            color: Colors.white70,
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.upload);
            },
          ),
          const SizedBox(height: 8),
          Divider(
              color: Colors.white.withValues(alpha: 0.07),
              thickness: 0.5,
              height: 1),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Récents',
                style: TextStyle(
                    color: Colors.white38,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Consumer<ChatProvider>(builder: (_, chat, __) {
              if (chat.conversations.isEmpty) {
                return const Padding(
                  padding:
                  EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Text('Aucune conversation',
                      style: TextStyle(
                          color: Colors.white24, fontSize: 13)),
                );
              }
              return ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: chat.conversations.length,
                itemBuilder: (_, i) {
                  final c = chat.conversations[i];
                  return Dismissible(
                    key: ValueKey(c.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      color: AppColors.rouge.withValues(alpha: 0.15),
                      child: const Icon(Icons.delete_outline,
                          color: AppColors.rouge, size: 18),
                    ),
                    onDismissed: (_) => chat.deleteConversation(c.id),
                    child: InkWell(
                      onTap: () => onOpenConv(c.id, c.titre),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 11),
                        child: Text(c.titre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 14)),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          Divider(
              color: Colors.white.withValues(alpha: 0.07),
              thickness: 0.5,
              height: 1),
          Consumer<AuthProvider>(builder: (_, auth, __) {
            final email = auth.user?.email ?? '';
            final initials =
            email.length >= 2 ? email.substring(0, 2).toUpperCase() : 'FX';
            return Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                      color: AppColors.or, shape: BoxShape.circle),
                  child: Center(
                      child: Text(initials,
                          style: const TextStyle(
                              color: AppColors.noir,
                              fontWeight: FontWeight.bold,
                              fontSize: 13))),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(email,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13))),
                IconButton(
                  icon: const Icon(Icons.logout,
                      color: AppColors.rouge, size: 18),
                  onPressed: () async {
                    await auth.deconnexion();
                    if (!context.mounted) return;
                    Navigator.pushReplacementNamed(
                        context, AppRoutes.login);
                  },
                ),
              ]),
            );
          }),
        ]),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _MenuRow(
      {required this.icon,
        required this.label,
        required this.color,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 14),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.w500)),
        ]),
      ),
    );
  }
}