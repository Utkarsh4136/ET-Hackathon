import 'dart:convert';
import 'package:ai_et_concierge/core/app_theme.dart';
import 'package:ai_et_concierge/models/chat_message.dart';
import 'package:ai_et_concierge/services/api_service.dart';
import 'package:ai_et_concierge/services/storage_service.dart';
import 'package:ai_et_concierge/widgets/chat_bubble.dart';
import 'package:ai_et_concierge/widgets/history_drawer.dart';
import 'package:ai_et_concierge/widgets/services_drawer.dart';
import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<ChatMessage> messages = [];
  bool sending = false;
  String? sessionId;

  @override
  void initState() {
    super.initState();
    _loadWelcome();
  }

  void _loadWelcome() {
    messages = [
      ChatMessage(
        role: 'assistant',
        content:
            'Welcome to ET AI Concierge. Ask me about news, markets, ET Prime, masterclasses, events, or financial services.',
      ),
    ];
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || sending) return;

    setState(() {
      messages.add(ChatMessage(role: 'user', content: text));
      messages.add(ChatMessage(role: 'assistant', content: '', isTyping: true));
      sending = true;
      _controller.clear();
    });

    _scrollToBottom();

    try {
      final historyPayload = messages
          .where((m) => !m.isTyping)
          .map((m) => {'role': m.role, 'content': m.content})
          .toList();

      final response = await ApiService.sendChat(
        conversationHistory: historyPayload,
        currentMessage: text,
        sessionId: sessionId,
        stream: false,
      );

      final assistantText = response['response'] ?? 'Okay.';
      final newSessionId = response['session_id'];

      setState(() {
        messages.removeLast(); // remove typing
        messages.add(ChatMessage(role: 'assistant', content: assistantText));
        sessionId = newSessionId ?? sessionId;
        sending = false;
      });

      if (sessionId != null) {
        await StorageService.saveLastSessionId(sessionId!);
      }
    } catch (e) {
      setState(() {
        messages.removeLast();
        messages.add(
          ChatMessage(
            role: 'assistant',
            content: 'Sorry, I could not process that right now.',
          ),
        );
        sending = false;
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 140,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _openSession(String id, String title) async {
    try {
      final detail = await ApiService.getSessionDetail(id);
      final msgs = detail['messages'] as List<dynamic>;

      setState(() {
        sessionId = id;
        messages = [
          ChatMessage(
            role: 'assistant',
            content: title,
          ),
          ...msgs.map((m) => ChatMessage(
                role: m['role'],
                content: m['content'],
              )),
        ];
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: HistoryDrawer(onSessionSelected: _openSession),
      endDrawer: ServicesDrawer(
        onSelected: (service) {
          setState(() {
            messages.add(ChatMessage(
              role: 'assistant',
              content: 'Opening ET service: $service',
            ));
          });
          _scrollToBottom();
        },
      ),
      appBar: AppBar(
        title: const Text('ET AI Concierge'),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.grid_view_rounded),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final msg = messages[i];
                return ChatBubble(
                  text: msg.content,
                  isUser: msg.role == 'user',
                  isTyping: msg.isTyping,
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
            decoration: BoxDecoration(
              color: AppTheme.bg,
              border: Border(top: BorderSide(color: AppTheme.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Ask ET AI...',
                      filled: true,
                      fillColor: AppTheme.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: AppTheme.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: AppTheme.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: AppTheme.etRed.withOpacity(0.7)),
                      ),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: _send,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppTheme.etRed,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.etRed.withOpacity(0.25),
                          blurRadius: 18,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: const Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}