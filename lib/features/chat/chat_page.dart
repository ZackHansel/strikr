import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  int _selectedTab = 0;
  final TextEditingController _communityController = TextEditingController();
  final TextEditingController _privateController = TextEditingController();
  final ScrollController _communityScroll = ScrollController();
  final ScrollController _privateScroll = ScrollController();

  List<Map<String, dynamic>> _communityMessages = [];
  List<Map<String, dynamic>> _privateMessages = [];

  static const String _communityKey = 'chat_community';
  static const String _privateKey = 'chat_private';
  static const String _adminName = 'Admin';
  String _currentUser = 'Guest';
  bool _isAdmin = false;

  // ✨ CHANGE THIS TO YOUR OWN SECRET PASSWORD
  static const String _adminPassword = 'Zack123four';

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _communityController.dispose();
    _privateController.dispose();
    _communityScroll.dispose();
    _privateScroll.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      final savedCommunity = prefs.getStringList(_communityKey);
      if (savedCommunity != null) {
        _communityMessages = savedCommunity.map((msg) {
          final parts = msg.split('|||');
          return {'name': parts[0], 'text': parts[1], 'time': parts[2]};
        }).toList();
      }

      final savedPrivate = prefs.getStringList(_privateKey);
      if (savedPrivate != null) {
        _privateMessages = savedPrivate.map((msg) {
          final parts = msg.split('|||');
          return {'name': parts[0], 'text': parts[1], 'time': parts[2]};
        }).toList();
      }
    });
  }

  Future<void> _saveMessages() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      _communityKey,
      _communityMessages
          .map((m) => '${m['name']}|||${m['text']}|||${m['time']}')
          .toList(),
    );

    await prefs.setStringList(
      _privateKey,
      _privateMessages
          .map((m) => '${m['name']}|||${m['text']}|||${m['time']}')
          .toList(),
    );
  }

  void _sendCommunity() {
    final text = _communityController.text.trim();
    if (text.isEmpty) return;
    final now = DateTime.now();
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _communityMessages.add({
        'name': _currentUser,
        'text': text,
        'time': time,
      });
    });
    _communityController.clear();
    _saveMessages();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_communityScroll.hasClients) {
        _communityScroll.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendPrivate() {
    final text = _privateController.text.trim();
    if (text.isEmpty) return;
    final now = DateTime.now();
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _privateMessages.add({'name': _currentUser, 'text': text, 'time': time});
    });
    _privateController.clear();
    _saveMessages();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_privateScroll.hasClients) {
        _privateScroll.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _tryAdminLogin() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('🔐 Admin Login'),
          content: TextField(
            controller: controller,
            obscureText: true,
            decoration: const InputDecoration(hintText: 'Enter password...'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (controller.text == _adminPassword) {
                  setState(() {
                    _isAdmin = true;
                    _currentUser = _adminName;
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ Welcome, Admin!')),
                  );
                } else {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('❌ Wrong password')),
                  );
                }
              },
              child: const Text('Login'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> msg, bool isMe) {
    final isAdminMsg = msg['name'] == _adminName;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isMe
              ? Colors.deepPurple
              : (isAdminMsg ? Colors.deepPurple[100] : Colors.grey[200]),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    msg['name'],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: isAdminMsg ? Colors.deepPurple : Colors.black87,
                    ),
                  ),
                  if (isAdminMsg)
                    Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.deepPurple,
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      child: const Text(
                        'ADMIN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 4),
            Text(
              msg['text'],
              style: TextStyle(color: isMe ? Colors.white : Colors.black87),
            ),
            const SizedBox(height: 2),
            Text(
              msg['time'],
              style: TextStyle(
                fontSize: 10,
                color: isMe ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatInput(
    TextEditingController controller,
    VoidCallback onSend,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              decoration: const BoxDecoration(
                color: Colors.deepPurple,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white),
                onPressed: onSend,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('💬 Community Chat'),
        backgroundColor: Colors.deepPurple[50],
        elevation: 0,
        actions: [
          // ✨ ONLY YOU see this button when you long-press the title!
          if (_isAdmin)
            IconButton(
              icon: const Icon(
                Icons.admin_panel_settings,
                color: Colors.deepPurple,
              ),
              onPressed: () {},
              tooltip: 'Admin Mode Active',
            ),
          if (!_isAdmin)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onLongPress: _tryAdminLogin,
                child: const Icon(Icons.more_vert, color: Colors.transparent),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // === TABS ===
          Container(
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => setState(() => _selectedTab = 0),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: _selectedTab == 0
                          ? Colors.deepPurple[50]
                          : Colors.transparent,
                    ),
                    child: Text(
                      '🌍 Everyone',
                      style: TextStyle(
                        color: _selectedTab == 0
                            ? Colors.deepPurple
                            : Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => setState(() => _selectedTab = 1),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: _selectedTab == 1
                          ? Colors.deepPurple[50]
                          : Colors.transparent,
                    ),
                    child: Text(
                      '✉️ Message Admin',
                      style: TextStyle(
                        color: _selectedTab == 1
                            ? Colors.deepPurple
                            : Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // === CHAT AREA ===
          Expanded(
            child: _selectedTab == 0
                ? _communityMessages.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 64,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No messages yet. Be the first to say hello! 👋',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _communityScroll,
                          reverse: true,
                          padding: const EdgeInsets.all(16),
                          itemCount: _communityMessages.length,
                          itemBuilder: (context, i) {
                            final msg =
                                _communityMessages[_communityMessages.length -
                                    1 -
                                    i];
                            final isMe = msg['name'] == _currentUser;
                            return _buildMessageBubble(msg, isMe);
                          },
                        )
                : _privateMessages.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.email_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Send a private message to Admin ✉️',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _privateScroll,
                    reverse: true,
                    padding: const EdgeInsets.all(16),
                    itemCount: _privateMessages.length,
                    itemBuilder: (context, i) {
                      final msg =
                          _privateMessages[_privateMessages.length - 1 - i];
                      final isMe = msg['name'] == _currentUser;
                      return _buildMessageBubble(msg, isMe);
                    },
                  ),
          ),

          // === INPUT AREA ===
          _selectedTab == 0
              ? _buildChatInput(_communityController, _sendCommunity)
              : _buildChatInput(_privateController, _sendPrivate),
        ],
      ),
    );
  }
}
// ==== PROGRESS CHARTS PAGE ====
