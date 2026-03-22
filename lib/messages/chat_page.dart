// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Find/create_request.dart';
import 'package:caremate/Find/request_status.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/chat/chat_service.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';

import 'com_wdiget.dart';

class MessagesChatScreenAlt extends StatefulWidget {
  final String fullName;
  final String receiverEmail;
  final String receiverID;

  const MessagesChatScreenAlt({
    Key? key,
    required this.fullName,
    required this.receiverEmail,
    required this.receiverID,
  }) : super(key: key);

  @override
  State<MessagesChatScreenAlt> createState() => _MessagesChatScreenAltState();
}

class _MessagesChatScreenAltState extends State<MessagesChatScreenAlt> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();
  final ChatService _chatService = ChatService();
  final AuthService _authService = AuthService();
  final FocusNode _focusNode = FocusNode();

  // Cache profile images so we don't re-fetch on every rebuild
  final Map<String, String?> _avatarCache = {};

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        Future.delayed(
            const Duration(milliseconds: 500), _scrollToBottom);
      }
    });
    Future.delayed(const Duration(milliseconds: 500), _scrollToBottom);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();
    await _chatService.sendMessage(widget.receiverID, text);
    _scrollToBottom();
  }

  Future<String?> _getRequestId(String userA, String userB) async {
    // Check if userA sent to userB
    var snap = await FirebaseFirestore.instance
        .collection('requests')
        .where('receiverUid', isEqualTo: userA)
        .where('senderUid', isEqualTo: userB)
        .limit(1)
        .get();

    if (snap.docs.isNotEmpty) return snap.docs.first.id;

    // Check if userB sent to userA
    snap = await FirebaseFirestore.instance
        .collection('requests')
        .where('receiverUid', isEqualTo: userB)
        .where('senderUid', isEqualTo: userA)
        .limit(1)
        .get();

    return snap.docs.isNotEmpty ? snap.docs.first.id : null;
  }


  // ── Manage Request bottom sheet ────────────────────────────────────────────
  void _showManageSheet(BuildContext context) async {
    final senderID = _authService.getCurrentUser()!.uid;

    // Show sheet immediately with a loading state — no artificial delay
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ManageRequestSheet(
        receiverID: widget.receiverID,
        senderID: senderID,
        getRequestId: _getRequestId,
      ),
    );
  }

  // ── Avatar helper with in-memory cache ────────────────────────────────────
  Future<String?> _getAvatar(String uid) async {
    if (_avatarCache.containsKey(uid)) return _avatarCache[uid];
    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(uid)
        .get();
    final url = doc.exists
        ? (doc.data() as Map<String, dynamic>)['profileImageUrl']
    as String?
        : null;
    _avatarCache[uid] = url;
    return url;
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final senderID = _authService.getCurrentUser()!.uid;
    final isDark = !AppTheme.isLightTheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(context, isDark),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(child: _buildMessageList(senderID, isDark)),
            _buildInputBar(isDark),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, bool isDark) {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      leading: InkWell(
        onTap: () => Navigator.pop(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Image.asset(
            AppTheme.isLightTheme
                ? ConstanceData.h31
                : ConstanceData.dh31,
            height: 22,
          ),
        ),
      ),
      centerTitle: true,
      title: Column(
        children: [
          Text(
            widget.fullName,
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                fontSize: 15, fontWeight: FontWeight.bold),
          ),
          // Online indicator via Realtime DB (optional — graceful if absent)
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('Users')
                .doc(widget.receiverID)
                .snapshots(),
            builder: (_, snap) {
              // You can hook this to Firebase Realtime DB if needed
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: InkWell(
            onTap: () => _showManageSheet(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.tune_rounded,
                      size: 15,
                      color: Theme.of(context).primaryColor),
                  const SizedBox(width: 5),
                  Text(
                    'Manage',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(
          height: 1,
          color: isDark ? Colors.white10 : Colors.grey.shade100,
        ),
      ),
    );
  }

  // ── Message list ───────────────────────────────────────────────────────────
  Widget _buildMessageList(String senderID, bool isDark) {
    return StreamBuilder<QuerySnapshot>(
      stream: _chatService.getMessages(widget.receiverID, senderID),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
              child: Text('Something went wrong',
                  style: TextStyle(
                      color: Theme.of(context).disabledColor)));
        }
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFF53C4FE)));
        }

        final docs = snapshot.data!.docs;

        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            final timestamp =
            ComWidget.getTimeStamp(data['timestamp']);

            // Show timestamp only when it changes from previous message
            final prevData = i > 0
                ? docs[i - 1].data() as Map<String, dynamic>
                : null;
            final prevTs = prevData != null
                ? ComWidget.getTimeStamp(prevData['timestamp'])
                : null;
            final showTs = prevTs != timestamp;

            return Column(
              children: [
                if (showTs) ...[
                  const SizedBox(height: 8),
                  _TimestampLabel(label: timestamp),
                  const SizedBox(height: 8),
                ],
                _buildMessageBubble(data, senderID, isDark),
                const SizedBox(height: 4),
              ],
            );
          },
        );
      },
    );
  }

  // ── Message bubble ─────────────────────────────────────────────────────────
  Widget _buildMessageBubble(
      Map<String, dynamic> data, String senderID, bool isDark) {
    final isMe = data['senderID'] == senderID;
    final uid = data['senderID'] as String;

    return Padding(
      padding: EdgeInsets.only(
          left: isMe ? 48 : 0, right: isMe ? 0 : 48, bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
        isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            _CachedAvatar(uid: uid, getAvatar: _getAvatar),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMe
                    ? Theme.of(context).primaryColor
                    : (isDark
                    ? const Color(0xFF2C2C2E)
                    : const Color(0xFFF0F0F0)),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isMe ? 20 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 20),
                ),
              ),
              child: Text(
                data['message'] ?? '',
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                  fontSize: 14,
                  height: 1.4,
                  color: isMe
                      ? Colors.white
                      : Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .color,
                ),
              ),
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            _CachedAvatar(uid: senderID, getAvatar: _getAvatar),
          ],
        ],
      ),
    );
  }

  // ── Input bar ──────────────────────────────────────────────────────────────
  Widget _buildInputBar(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.transparent
                : Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
        borderRadius:
        const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Text field
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 120),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF2C2C2E)
                      : const Color(0xFFF0F0F0),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 2),
                  child: TextField(
                    controller: _messageController,
                    focusNode: _focusNode,
                    maxLines: null,
                    textInputAction: TextInputAction.newline,
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Message…',
                      hintStyle: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).disabledColor),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Send button
          GestureDetector(
            onTap: _sendMessage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Timestamp label ──────────────────────────────────────────────────────────
class _TimestampLabel extends StatelessWidget {
  final String label;
  const _TimestampLabel({required this.label});
  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.isLightTheme
            ? Colors.grey.shade100
            : Colors.white10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.displayLarge!.copyWith(
            fontSize: 11,
            color: Theme.of(context).disabledColor),
      ),
    ),
  );
}

// ─── Cached avatar ────────────────────────────────────────────────────────────
class _CachedAvatar extends StatelessWidget {
  final String uid;
  final Future<String?> Function(String) getAvatar;
  const _CachedAvatar({required this.uid, required this.getAvatar});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: getAvatar(uid),
      builder: (_, snap) {
        final url = snap.data;
        return CircleAvatar(
          radius: 14,
          backgroundImage: (url != null && url.isNotEmpty)
              ? NetworkImage(url)
              : AssetImage(ConstanceData.avatar) as ImageProvider,
        );
      },
    );
  }
}

// ─── Manage Request Bottom Sheet ─────────────────────────────────────────────
class _ManageRequestSheet extends StatefulWidget {
  final String receiverID;
  final String senderID;
  final Future<String?> Function(String, String) getRequestId;

  const _ManageRequestSheet({
    required this.receiverID,
    required this.senderID,
    required this.getRequestId,
  });

  @override
  State<_ManageRequestSheet> createState() => _ManageRequestSheetState();
}

class _ManageRequestSheetState extends State<_ManageRequestSheet> {
  // null = loading, '' = no request, non-empty = has request
  String? _requestId;
  Map<String, dynamic>? _requestData;
  bool _navigating = false;
  bool _isCaregiver = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // 1. Check if the CURRENT user is a caregiver
    final cgDoc = await FirebaseFirestore.instance
        .collection('caregiver-info')
        .doc(widget.senderID)
        .get();

    // 2. Fetch the request ID using our new 2-way check
    final id = await widget.getRequestId(widget.receiverID, widget.senderID);

    Map<String, dynamic>? reqData;
    if (id != null) {
      final doc = await FirebaseFirestore.instance
          .collection('requests')
          .doc(id)
          .get();
      if (doc.exists) reqData = doc.data() as Map<String, dynamic>;
    }

    if (mounted) {
      setState(() {
        _isCaregiver = cgDoc.exists;
        _requestId = id ?? '';
        _requestData = reqData;
      });
    }
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasRequest = _requestId != null && _requestId!.isNotEmpty;
    final status = _requestData?['status'] as String?;
    final isDark = !AppTheme.isLightTheme;
    final primary = Theme.of(context).primaryColor;
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 16, 24, safeBottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Title
          Row(
            children: [
              Text('Request',
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const Spacer(),
              if (hasRequest && status != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${status[0].toUpperCase()}${status.substring(1)}',
                    style: TextStyle(
                      color: _statusColor(status),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          // Dynamic text depending on who is looking
          Text(
            hasRequest
                ? 'You have an existing request with this ${_isCaregiver ? 'client' : 'caregiver'}.'
                : (_isCaregiver
                ? 'No active request from this client yet.'
                : 'No active request yet. Start one now.'),
            style: Theme.of(context)
                .textTheme
                .displayLarge!
                .copyWith(
                fontSize: 13,
                color: Theme.of(context).disabledColor,
                height: 1.4),
          ),

          // Request summary card (only if a request exists)
          if (_requestId == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                  child: CircularProgressIndicator(color: Color(0xFF53C4FE))),
            )
          else if (hasRequest && _requestData != null) ...[
            const SizedBox(height: 20),
            _RequestSummaryCard(requestData: _requestData!, isDark: isDark),
          ] else
            const SizedBox(height: 24),

          // CTA button: Only show "Create Request" if the user is NOT a caregiver
          if (_requestId != null && (hasRequest || !_isCaregiver))
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: _navigating
                    ? null
                    : () async {
                  setState(() => _navigating = true);
                  Navigator.pop(context);
                  if (hasRequest) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RequestManagerScreen(requestId: _requestId!),
                      ),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RequestinterviewStep1PlanScreen(
                            receiverUid: widget.receiverID),
                      ),
                    );
                  }
                },
                icon: Icon(
                    hasRequest
                        ? Icons.manage_search_rounded
                        : Icons.add_circle_outline_rounded,
                    size: 18),
                label: Text(
                    hasRequest ? 'Manage Request' : 'Create Request',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Request summary card inside the sheet ───────────────────────────────────
class _RequestSummaryCard extends StatelessWidget {
  final Map<String, dynamic> requestData;
  final bool isDark;
  const _RequestSummaryCard(
      {required this.requestData, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final days = (requestData['preferredDays'] as List?)
        ?.map((e) => e.toString())
        .toList() ??
        [];
    final from = requestData['fromTime'] ?? '—';
    final to = requestData['toTime'] ?? '—';
    final desc = requestData['description'] as String? ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? Colors.white12 : Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Days + time
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...days.map((d) => _MiniChip(
                label: d,
                color: Theme.of(context).primaryColor,
              )),
              _MiniChip(
                label: '$from – $to',
                color: Colors.teal,
                icon: Icons.access_time_rounded,
              ),
            ],
          ),

          if (desc.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              desc.length > 100 ? '${desc.substring(0, 100)}…' : desc,
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(
                  fontSize: 12,
                  height: 1.5,
                  color: Theme.of(context).disabledColor),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const _MiniChip({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) => Container(
    padding:
    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
        ],
        Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: color)),
      ],
    ),
  );
}