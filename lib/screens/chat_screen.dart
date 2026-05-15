// lib/screens/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../providers/chat_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/chat_input.dart';
import '../widgets/fx_logo.dart';

class ChatScreen extends StatefulWidget {
  final int? conversationId;
  final String? titre;
  const ChatScreen({super.key, this.conversationId, this.titre});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.conversationId != null) {
        context.read<ChatProvider>().loadMessages(widget.conversationId!);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String text) async {
    await context.read<ChatProvider>().sendMessage(text);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1C1C1C) : AppColors.blanc;
    final fg = isDark ? AppColors.blanc : AppColors.noir;

    return Consumer<ChatProvider>(builder: (_, chat, __) {
      final titre = chat.currentTitre ?? widget.titre ?? 'Nouvelle conversation';
      if (chat.messages.isNotEmpty) _scrollToBottom();

      // Vrai si on attend la réponse à une question en cours
      final showingContent = chat.messages.isNotEmpty || chat.isTyping;

      return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: fg, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
          centerTitle: true,
          title: Text(
            titre,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(0.5),
            child: Divider(
              height: 0.5,
              thickness: 0.5,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : Colors.black.withValues(alpha: 0.06),
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: !showingContent
                  ? _EmptyChat()
                  : ListView.builder(
                controller: _scrollController,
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: AppColors.rouge.withValues(alpha: 0.08),
                child: Text(
                  chat.error!.contains('429')
                      ? 'Limite atteinte. Réessayez dans quelques instants.'
                      : 'Erreur de connexion. Vérifiez votre réseau.',
                  style: const TextStyle(color: AppColors.rouge, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            ChatInput(onSend: _send, enabled: !chat.isTyping),
          ],
        ),
      );
    });
  }
}

class _EmptyChat extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const FxLogo(size: 56),
        const SizedBox(height: 20),
        Text(
          'Posez votre question\njuridique',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.blanc : AppColors.noir,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Droit burkinabè · Contrats · Procédures',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
        ),
      ]),
    );
  }
}