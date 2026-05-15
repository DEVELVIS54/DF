// lib/widgets/chat_input.dart
import 'package:flutter/material.dart';
import '../config/constants.dart';

class ChatInput extends StatefulWidget {
  final void Function(String) onSend;
  final bool enabled;
  const ChatInput({super.key, required this.onSend, this.enabled = true});

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final t = _controller.text.trim().isNotEmpty;
      if (t != _hasText) setState(() => _hasText = t);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.enabled) return;
    _controller.clear();
    widget.onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.black.withValues(alpha: 0.1);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.noir : AppColors.blanc,
        border: Border(
            top: BorderSide(color: borderColor, width: 0.5)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor, width: 0.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: widget.enabled,
                maxLines: 5,
                minLines: 1,
                textInputAction: TextInputAction.newline,
                style: TextStyle(
                  fontSize: 15,
                  color: isDark ? AppColors.blanc : AppColors.noir,
                ),
                decoration: InputDecoration(
                  hintText: 'Posez votre question juridique...',
                  hintStyle: TextStyle(
                      color: Colors.grey.shade500, fontSize: 15),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
                  filled: false,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 6, bottom: 6),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 150),
                child: _hasText && widget.enabled
                    ? GestureDetector(
                  key: const ValueKey('send'),
                  onTap: _send,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.noir,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_upward,
                        color: AppColors.or, size: 18),
                  ),
                )
                    : SizedBox(
                  key: const ValueKey('empty'),
                  width: 34,
                  height: 34,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}