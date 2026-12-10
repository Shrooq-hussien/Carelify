import 'package:flutter/material.dart';

import '../core/consent/consent_repository.dart';
import '../safety/risk_prompt.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [
    ChatMessage(
      text: "أهلاً بك! أنا مساعد Carelify الذكي 💙 لست أخصائياً نفسياً، لكن يمكنني أن أستمع وأقترح عليك بعض التمارين البسيطة. كيف تشعر اليوم؟",
      isUser: false,
      time: "الآن",
    ),
  ];

  bool _aiAllowed = false;

  @override
  void initState() {
    super.initState();
    // AI features only run with the user's explicit consent (FR-ONB-002).
    ConsentRepository.get(ConsentRepository.ai).then((v) {
      if (mounted) setState(() => _aiAllowed = v);
    });
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    if (!_aiAllowed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('فعّل ميزات الذكاء الاصطناعي من الملف الشخصي > الخصوصية لاستخدام المحادثة.'),
        ),
      );
      return;
    }

    String userText = _messageController.text;
    // Additive safety net: gently offer support if the message sounds heavy.
    RiskPrompt.maybeShow(context, userText, trigger: 'ai_chat');
    setState(() {
      _messages.add(ChatMessage(text: userText, isUser: true, time: "الآن"));
      _messageController.clear();
    });

    // محاكاة رد ذكي وداعم من الـ AI بعد ثانية
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() {
        _messages.add(
          ChatMessage(
            text: "أنا هنا للاستماع. تذكّر أن كل خطوة صغيرة تقوم بها من أجل نفسك تصنع فرقاً ✨ هل تحب أن نجرب تمرين تنفس سريع معاً؟",
            isUser: false,
            time: "الآن",
          ),
        );
      });
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Color(0xFFE2F1F1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.smart_toy, color: Color(0xFF139A9A), size: 22),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Carelify AI Buddy',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1B365D)),
                ),
                Text(
                  'مساعد ذكي، لا يغني عن الأخصائي النفسي',
                  style: TextStyle(fontSize: 11, color: Color(0xFF139A9A)),
                ),
              ],
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1B365D)),
      ),
      body: Column(
        children: [
          // قائمة رسائل الشات
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),

          // شريط إدخال الرسالة في الأسفل
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالتك هنا...',
                      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Color(0xFF139A9A), width: 1.5),
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF139A9A),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: message.isUser ? const Color(0xFF139A9A) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(message.isUser ? 16 : 4),
            bottomRight: Radius.circular(message.isUser ? 4 : 16),
          ),
          border: message.isUser ? null : Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: message.isUser ? Colors.white : const Color(0xFF1E293B),
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final String time;

  ChatMessage({required this.text, required this.isUser, required this.time});
}