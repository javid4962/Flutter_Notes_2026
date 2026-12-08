import 'dart:async';
// Keeps compatibility across both Flutter stable and 3.47+ pre-release channels.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class _AiChatMessage {
  _AiChatMessage({
    required this.isUser,
    required this.text,
    this.expenseAmount,
    this.expenseTitle,
  });

  final bool isUser;
  String text;
  final String? expenseTitle;
  final double? expenseAmount;
}

/// Offline simulated streaming AI chat + Structured Card + HITL bottom sheet (Modules 41–42).
class OfflineAiChatDemo extends StatefulWidget {
  const OfflineAiChatDemo({super.key});

  @override
  State<OfflineAiChatDemo> createState() => _OfflineAiChatDemoState();
}

class _OfflineAiChatDemoState extends State<OfflineAiChatDemo> {
  final _inputCtrl = TextEditingController(text: 'Log Uber airport ride \$24');
  final List<_AiChatMessage> _messages = [
    _AiChatMessage(
      isUser: false,
      text:
          'Hi! Try sending a prompt below to see token streaming, a structured expense tool card, and Human-in-the-Loop confirmation.',
    ),
  ];

  StreamSubscription<String>? _streamSub;
  bool _isStreaming = false;

  @override
  void dispose() {
    _streamSub?.cancel();
    _inputCtrl.dispose();
    super.dispose();
  }

  Stream<String> _simulateTokenStream(String prompt) async* {
    final reply =
        'Parsed your request "$prompt". Prepared structured expense entry ready for confirmation.';
    for (final word in reply.split(' ')) {
      await Future.delayed(const Duration(milliseconds: 25));
      yield '$word ';
    }
  }

  void _sendPrompt() {
    final prompt = _inputCtrl.text.trim();
    if (prompt.isEmpty || _isStreaming) return;
    _inputCtrl.clear();

    final aiMsg = _AiChatMessage(
      isUser: false,
      text: '',
      expenseTitle: 'Airport Ride',
      expenseAmount: 24.0,
    );

    setState(() {
      _messages.add(_AiChatMessage(isUser: true, text: prompt));
      _messages.add(aiMsg);
      _isStreaming = true;
    });

    _streamSub = _simulateTokenStream(prompt).listen(
      (token) {
        if (!mounted) return;
        setState(() => aiMsg.text += token);
      },
      onDone: () {
        if (!mounted) return;
        setState(() => _isStreaming = false);
      },
      onError: (_) {
        if (!mounted) return;
        setState(() => _isStreaming = false);
      },
    );
  }

  void _stopStreaming() {
    _streamSub?.cancel();
    setState(() => _isStreaming = false);
  }

  Future<void> _confirmAction(String title, double amount) async {
    final approved = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_user, size: 36),
            const SizedBox(height: 8),
            Text(
              'Confirm AI Tool Action',
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text('Save expense "$title" for \$${amount.toStringAsFixed(0)}?'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (approved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "$title" (\$${amount.toStringAsFixed(0)})')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final msg = _messages[index];
              return Align(
                alignment:
                    msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Card(
                  color: msg.isUser
                      ? colorScheme.primaryContainer
                      : colorScheme.surfaceContainerHigh,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(msg.text.isEmpty ? 'Thinking...' : msg.text),
                        if (msg.expenseTitle != null && !_isStreaming) ...[
                          const SizedBox(height: 8),
                          FilledButton.tonalIcon(
                            key: Key('approve_tool_btn_$index'),
                            onPressed: () => _confirmAction(
                              msg.expenseTitle!,
                              msg.expenseAmount ?? 0,
                            ),
                            icon: const Icon(Icons.receipt_long),
                            label: Text(
                              'Approve: ${msg.expenseTitle} (\$${msg.expenseAmount?.toStringAsFixed(0)})',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('ai_prompt_field'),
                    controller: _inputCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Ask the AI assistant...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _sendPrompt(),
                  ),
                ),
                const SizedBox(width: 8),
                _isStreaming
                    ? IconButton.filled(
                        key: const Key('ai_stop_btn'),
                        onPressed: _stopStreaming,
                        icon: const Icon(Icons.stop),
                        tooltip: 'Stop generating',
                      )
                    : IconButton.filled(
                        key: const Key('ai_send_btn'),
                        onPressed: _sendPrompt,
                        icon: const Icon(Icons.send),
                        tooltip: 'Send prompt',
                      ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
