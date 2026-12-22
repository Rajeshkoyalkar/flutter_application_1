import 'package:flutter/material.dart';

void main() {
  runApp(const MiniChatApp());
}

// 1. Data Model for a single chat message
class ChatMessage {
  final String sender;
  final String englishText;
  final String? teluguText;
  final String time;
  bool isTranslated;

  ChatMessage({
    required this.sender,
    required this.englishText,
    this.teluguText,
    required this.time,
    this.isTranslated = false,
  });

  bool get isMe => sender == 'Me';
  String get displayText =>
      (isTranslated && teluguText != null) ? teluguText! : englishText;
}

// 2. Root App Widget (Manages Dark/Light Theme state)
class MiniChatApp extends StatefulWidget {
  const MiniChatApp({super.key});

  @override
  State<MiniChatApp> createState() => _MiniChatAppState();
}

class _MiniChatAppState extends State<MiniChatApp> {
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Chat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: _isDarkMode ? Brightness.dark : Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: ChatScreen(
        isDarkMode: _isDarkMode,
        onToggleTheme: () => setState(() => _isDarkMode = !_isDarkMode),
      ),
    );
  }
}

// 3. Main Chat Screen (Manages messages list, text input, and scroll controller)
class ChatScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const ChatScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Offline lookup map for the sample data phrases
  final Map<String, String> _knownTranslations = {
    'good morning!': 'శుభోదయం!',
    'how are you?': 'మీరు ఎలా ఉన్నారు?',
    'i am fine, thank you.': 'నేను బాగున్నాను, ధన్యవాదాలు.',
    'are you coming to the meeting?': 'మీరు సమావేశానికి వస్తున్నారా?',
    'yes, i will be there at 10.': 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
  };

  // Initial 5 sample messages
  final List<ChatMessage> _messages = [
    ChatMessage(
      sender: 'Ravi',
      englishText: 'Good morning!',
      teluguText: 'శుభోదయం!',
      time: '09:30 AM',
    ),
    ChatMessage(
      sender: 'Me',
      englishText: 'How are you?',
      teluguText: 'మీరు ఎలా ఉన్నారు?',
      time: '09:31 AM',
    ),
    ChatMessage(
      sender: 'Ravi',
      englishText: 'I am fine, thank you.',
      teluguText: 'నేను బాగున్నాను, ధన్యవాదాలు.',
      time: '09:32 AM',
    ),
    ChatMessage(
      sender: 'Ravi',
      englishText: 'Are you coming to the meeting?',
      teluguText: 'మీరు సమావేశానికి వస్తున్నారా?',
      time: '09:33 AM',
    ),
    ChatMessage(
      sender: 'Me',
      englishText: 'Yes, I will be there at 10.',
      teluguText: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
      time: '09:34 AM',
    ),
  ];

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Helper to format current time as HH:MM AM/PM
  String _getCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  // Adds a new message and scrolls to the bottom
  void _handleSendMessage() {
    final trimmedText = _textController.text.trim();
    if (trimmedText.isEmpty) return;

    // Matches sample Telugu translation if typed, otherwise uses offline fallback
    final matchedTelugu = _knownTranslations[trimmedText.toLowerCase()] ??
        '[తెలుగు] $trimmedText';

    setState(() {
      _messages.add(
        ChatMessage(
          sender: 'Me',
          englishText: trimmedText,
          teluguText: matchedTelugu,
          time: _getCurrentTime(),
        ),
      );
    });

    _textController.clear();
    _scrollToBottom();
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

  void _toggleTranslation(int index) {
    setState(() {
      _messages[index].isTranslated = !_messages[index].isTranslated;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Chat — Ravi'),
        actions: [
          IconButton(
            tooltip: 'Toggle Theme',
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return MessageBubble(
                  message: _messages[index],
                  onToggleTranslate: () => _toggleTranslation(index),
                );
              },
            ),
          ),
          MessageInputBar(
            controller: _textController,
            onSend: _handleSendMessage,
          ),
        ],
      ),
    );
  }
}

// 4. Reusable Chat Bubble Widget
class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onToggleTranslate;

  const MessageBubble({
    super.key,
    required this.message,
    required this.onToggleTranslate,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isMe = message.isMe;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isMe
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message.displayText,
              style: TextStyle(
                fontSize: 16,
                color: isMe
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.time,
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                if (message.teluguText != null) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onToggleTranslate,
                    child: Text(
                      message.isTranslated ? 'Show English' : 'Translate',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// 5. Reusable Bottom Input Bar Widget
class MessageInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const MessageInputBar({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: onSend,
              icon: const Icon(Icons.send),
              tooltip: 'Send',
            ),
          ],
        ),
      ),
    );
  }
}
