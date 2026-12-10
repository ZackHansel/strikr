import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/strikr_theme.dart';
import 'chat_repository.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ChatRepository _repository = ChatRepository();
  final ImagePicker _imagePicker = ImagePicker();
  final List<String> _sectionTitles = const ['Public', 'Ask admin', 'Members'];
  Timer? _adminHoldTimer;
  int _selectedSection = 0;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    unawaited(_repository.ensureCurrentMemberProfile().catchError((_) {}));
    unawaited(_loadAdminClaim());
  }

  @override
  void dispose() {
    _adminHoldTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadAdminClaim() async {
    try {
      final result = await _repository.currentUser.getIdTokenResult();
      if (mounted) setState(() => _isAdmin = result.claims?['admin'] == true);
    } catch (_) {
      // Chat remains available to signed-in members if claims are temporarily unavailable.
    }
  }

  void _startAdminHold(LongPressStartDetails _) {
    _adminHoldTimer?.cancel();
    _adminHoldTimer = Timer(const Duration(seconds: 3), _showAdminAccessPanel);
  }

  void _cancelAdminHold(LongPressEndDetails _) => _adminHoldTimer?.cancel();

  Future<void> _showAdminAccessPanel() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) return;
    final controller = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Admin access'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Verify ${user.email} to check its admin access.'),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Account password'),
              onSubmitted: (value) => Navigator.pop(dialogContext, value),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text), child: const Text('Verify')),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || password == null || password.isEmpty) return;

    try {
      final credential = EmailAuthProvider.credential(email: user.email!, password: password);
      await user.reauthenticateWithCredential(credential);
      final hasAdminClaim = await _repository.refreshAdminClaim();
      if (!mounted) return;
      setState(() => _isAdmin = hasAdminClaim);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(hasAdminClaim
              ? 'Admin access verified.'
              : 'This account does not have the server-assigned admin role.'),
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final message = error.code == 'wrong-password' || error.code == 'invalid-credential'
          ? 'The account password was not accepted.'
          : 'Could not verify the account. ${error.message ?? error.code}';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not check admin access: $error')));
    }
  }

  void _openThread({required String channel, required String id, required String title}) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ChatThreadScreen(
          repository: _repository,
          channel: channel,
          conversationId: id,
          title: title,
          imagePicker: _imagePicker,
        ),
      ),
    );
  }

  Future<void> _openSupportThread() async {
    try {
      final id = await _repository.ensureSupportThread();
      if (mounted) _openThread(channel: 'support', id: id, title: 'Message admin');
    } catch (error) {
      _showError('Could not open your private chat: $error');
    }
  }

  Future<void> _openDirectThread(String otherUid, String otherName) async {
    try {
      final id = await _repository.getOrCreateDirectChat(otherUid);
      if (mounted) _openThread(channel: 'direct', id: id, title: otherName);
    } catch (error) {
      _showError('Could not open the member chat: $error');
    }
  }

  void _showError(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        actions: [
          Semantics(
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPressStart: _startAdminHold,
              onLongPressEnd: _cancelAdminHold,
              child: const SizedBox(width: 48, height: 56),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: StrikrColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: StrikrColors.border),
              ),
              child: Row(
                children: List.generate(_sectionTitles.length, (index) {
                  final selected = _selectedSection == index;
                  return Expanded(
                    child: TextButton(
                      onPressed: () => setState(() => _selectedSection = index),
                      style: TextButton.styleFrom(
                        backgroundColor: selected ? StrikrColors.surfaceRaised : Colors.transparent,
                        foregroundColor: selected ? StrikrColors.accent : StrikrColors.textSecondary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(_sectionTitles[index], maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  );
                }),
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedSection,
              children: [
                ChatMessagesPane(
                  repository: _repository,
                  channel: 'global',
                  conversationId: 'global',
                  imagePicker: _imagePicker,
                ),
                _isAdmin ? _supportInbox() : _supportEntry(),
                _isAdmin ? _directInbox() : _memberDirectory(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _supportEntry() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.support_agent_rounded, size: 48, color: StrikrColors.accent),
                  const SizedBox(height: 12),
                  const Text('Private chat with the Strikr admin', textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text('Only you and the admin can read this conversation.',
                      textAlign: TextAlign.center, style: TextStyle(color: StrikrColors.textSecondary)),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _openSupportThread,
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: const Text('Open private chat'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _supportInbox() => _conversationList(
        stream: _repository.watchSupportThreads(admin: true),
        emptyText: 'No member conversations yet.',
        titleFor: (doc) => 'Member ${doc.id.substring(0, doc.id.length > 8 ? 8 : doc.id.length)}',
        subtitleFor: (doc) => _lastMessage(doc.data()),
        onTap: (doc) => _openThread(channel: 'support', id: doc.id, title: 'Member chat'),
      );

  Widget _directInbox() => _conversationList(
        stream: _repository.watchDirectChats(admin: true),
        emptyText: 'No one-to-one conversations yet.',
        titleFor: (doc) {
          final participants = List<String>.from(doc.data()['participants'] as List? ?? const []);
          return 'Member conversation (${participants.map((id) => id.substring(0, id.length > 6 ? 6 : id.length)).join(' · ')})';
        },
        subtitleFor: (doc) => _lastMessage(doc.data()),
        onTap: (doc) => _openThread(channel: 'direct', id: doc.id, title: 'Member conversation'),
      );

  Widget _conversationList({
    required Stream<QuerySnapshot<Map<String, dynamic>>> stream,
    required String emptyText,
    required String Function(QueryDocumentSnapshot<Map<String, dynamic>>) titleFor,
    required String Function(QueryDocumentSnapshot<Map<String, dynamic>>) subtitleFor,
    required ValueChanged<QueryDocumentSnapshot<Map<String, dynamic>>> onTap,
  }) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return _errorState(snapshot.error);
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data?.docs ?? const [];
          if (docs.isEmpty) return _emptyState(emptyText);
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final doc = docs[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: StrikrColors.surfaceRaised,
                      child: Icon(Icons.chat_bubble_outline_rounded, color: StrikrColors.accent)),
                  title: Text(titleFor(doc), maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(subtitleFor(doc), maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => onTap(doc),
                ),
              );
            },
          );
        },
      );

  Widget _memberDirectory() => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _repository.watchMembers(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return _errorState(snapshot.error);
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final members = (snapshot.data?.docs ?? const [])
              .where((doc) => doc.id != _repository.uid)
              .toList();
          if (members.isEmpty) return _emptyState('No other members are available yet.');
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: members.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final member = members[index];
              final name = (member.data()['displayName'] as String?)?.trim();
              final displayName = name == null || name.isEmpty ? 'Strikr member' : name;
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: StrikrColors.surfaceRaised,
                      child: Icon(Icons.person_outline_rounded, color: StrikrColors.accent)),
                  title: Text(displayName),
                  subtitle: const Text('Private one-to-one chat'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _openDirectThread(member.id, displayName),
                ),
              );
            },
          );
        },
      );

  String _lastMessage(Map<String, dynamic> data) {
    final text = data['lastMessage'] as String?;
    return text == null || text.isEmpty ? 'No messages yet' : text;
  }

  Widget _emptyState(String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center,
              style: const TextStyle(color: StrikrColors.textSecondary)),
        ),
      );

  Widget _errorState(Object? error) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Could not load chats. Check your connection and Firebase rules.\n$error',
              textAlign: TextAlign.center, style: const TextStyle(color: StrikrColors.textSecondary)),
        ),
      );
}

class ChatThreadScreen extends StatelessWidget {
  const ChatThreadScreen({
    required this.repository,
    required this.channel,
    required this.conversationId,
    required this.title,
    required this.imagePicker,
    super.key,
  });

  final ChatRepository repository;
  final String channel;
  final String conversationId;
  final String title;
  final ImagePicker imagePicker;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ChatMessagesPane(
          repository: repository,
          channel: channel,
          conversationId: conversationId,
          imagePicker: imagePicker,
        ),
      );
}

class ChatMessagesPane extends StatefulWidget {
  const ChatMessagesPane({
    required this.repository,
    required this.channel,
    required this.conversationId,
    required this.imagePicker,
    super.key,
  });

  final ChatRepository repository;
  final String channel;
  final String conversationId;
  final ImagePicker imagePicker;

  @override
  State<ChatMessagesPane> createState() => _ChatMessagesPaneState();
}

class _ChatMessagesPaneState extends State<ChatMessagesPane> {
  final TextEditingController _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendText() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    _controller.clear();
    try {
      await widget.repository.sendText(
        channel: widget.channel,
        conversationId: widget.conversationId,
        text: text,
      );
    } catch (error) {
      if (mounted) {
        _controller.text = text;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Message was not sent: $error')));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _pickPhoto() async {
    if (_sending) return;
    try {
      final image = await widget.imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 82,
      );
      if (image == null || !mounted) return;
      setState(() => _sending = true);
      await widget.repository.sendPhoto(
        channel: widget.channel,
        conversationId: widget.conversationId,
        image: image,
      );
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Photo was not sent: $error')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: widget.repository.watchMessages(channel: widget.channel, conversationId: widget.conversationId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('Could not load messages. Check your connection and Firebase rules.\n${snapshot.error}',
                          textAlign: TextAlign.center, style: const TextStyle(color: StrikrColors.textSecondary)),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                final docs = snapshot.data?.docs ?? const [];
                if (docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(widget.channel == 'global'
                          ? 'Start the conversation.'
                          : 'Your private conversation starts here.',
                          textAlign: TextAlign.center, style: const TextStyle(color: StrikrColors.textSecondary)),
                    ),
                  );
                }
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data();
                    final isMe = data['senderId'] == widget.repository.uid;
                    return _MessageBubble(
                      key: ValueKey(doc.id),
                      data: data,
                      isMe: isMe,
                    );
                  },
                );
              },
            ),
          ),
          _composer(),
        ],
      );

  Widget _composer() => Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        decoration: const BoxDecoration(
          color: StrikrColors.surface,
          border: Border(top: BorderSide(color: StrikrColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              IconButton(
                tooltip: 'Choose a photo',
                onPressed: _sending ? null : _pickPhoto,
                icon: const Icon(Icons.image_outlined, color: StrikrColors.accent),
              ),
              Expanded(
                child: TextField(
                  controller: _controller,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 2000,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Write a message',
                    counterText: '',
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onSubmitted: (_) => _sendText(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _sending ? null : _sendText,
                icon: _sending
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.data,
    required this.isMe,
    super.key,
  });

  final Map<String, dynamic> data;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final isPhoto = data['type'] == 'photo';
    final name = data['senderName'] as String? ?? 'Member';
    final senderIsAdmin = data['senderRole'] == 'admin';
    final timestamp = data['createdAt'];
    final time = timestamp is Timestamp ? _formatTime(timestamp.toDate()) : '';
    final color = isMe ? StrikrColors.surfaceRaised : StrikrColors.surface;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        child: Card(
          color: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: isMe ? StrikrColors.accent.withValues(alpha: 0.3) : StrikrColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isMe)
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: StrikrColors.accent)),
                        ),
                      ),
                    if (senderIsAdmin)
                      const Padding(
                        padding: EdgeInsets.only(left: 6, bottom: 6),
                        child: Text(
                          'ADMIN',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: StrikrColors.accent),
                        ),
                      ),
                  ],
                ),
                if (isPhoto)
                  _ChatPhoto(path: data['photoPath'] as String? ?? '')
                else
                  Text(data['text'] as String? ?? '', style: const TextStyle(color: StrikrColors.textPrimary)),
                if (time.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(time, style: const TextStyle(fontSize: 10, color: StrikrColors.textSecondary)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
}

class _ChatPhoto extends StatefulWidget {
  const _ChatPhoto({required this.path});

  final String path;

  @override
  State<_ChatPhoto> createState() => _ChatPhotoState();
}

class _ChatPhotoState extends State<_ChatPhoto> {
  late Future<Uint8List?> _bytes;

  @override
  void initState() {
    super.initState();
    _bytes = _loadPhoto(widget.path);
  }

  @override
  void didUpdateWidget(covariant _ChatPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) _bytes = _loadPhoto(widget.path);
  }

  Future<Uint8List?> _loadPhoto(String path) =>
      path.isEmpty ? Future.value(null) : FirebaseStorage.instance.ref(path).getData(5 * 1024 * 1024);

  @override
  Widget build(BuildContext context) {
    if (widget.path.isEmpty) return const Text('Photo unavailable');
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: FutureBuilder<Uint8List?>(
        future: _bytes,
        builder: (context, snapshot) {
          if (snapshot.hasError) return const SizedBox(width: 220, height: 120, child: Center(child: Text('Photo unavailable')));
          if (!snapshot.hasData) return const SizedBox(width: 220, height: 160, child: Center(child: CircularProgressIndicator()));
          return Image.memory(snapshot.data!, width: 260, fit: BoxFit.cover);
        },
      ),
    );
  }
}
