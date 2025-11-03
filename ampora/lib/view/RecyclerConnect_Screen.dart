import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:developer';

class RecyclerConnectScreen extends StatefulWidget {
  final String userId;
  final String userName;

  const RecyclerConnectScreen({
    Key? key,
    required this.userId,
    required this.userName,
  }) : super(key: key);

  @override
  State<RecyclerConnectScreen> createState() => _RecyclerConnectScreenState();
}

class _RecyclerConnectScreenState extends State<RecyclerConnectScreen>
    with SingleTickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late TabController _tabController;
  String _searchQuery = "";
  String _selectedFilter = "All";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Launch phone call
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      _showErrorSnackbar('Could not launch phone dialer');
    }
  }

  // Launch email
  Future<void> _sendEmail(String email) async {
    final Uri emailUri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      _showErrorSnackbar('Could not launch email client');
    }
  }

  // Launch maps
  Future<void> _openMaps(String address) async {
    final Uri mapsUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}',
    );
    if (await canLaunchUrl(mapsUri)) {
      await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
    } else {
      _showErrorSnackbar('Could not launch maps');
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Battery Recyclers',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Color(0xFF9B5DE5),
          unselectedLabelColor: Colors.grey.shade600,
          indicatorColor: Color(0xFF9B5DE5),
          indicatorWeight: 3,
          tabs: [
            Tab(icon: Icon(LucideIcons.building2), text: 'Find Recyclers'),
            Tab(icon: Icon(LucideIcons.messageCircle), text: 'My Chats'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildRecyclersListTab(), _buildMyChatsTab()],
      ),
    );
  }

  // ==================== RECYCLERS LIST TAB ====================
  Widget _buildRecyclersListTab() {
    return Column(
      children: [
        // Search and Filter
        Container(
          color: Colors.white,
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // Search Bar
              TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search recyclers...',
                  prefixIcon: Icon(LucideIcons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
              SizedBox(height: 12),
              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('All'),
                    _buildFilterChip('Verified'),
                    _buildFilterChip('Top Rated'),
                    _buildFilterChip('Nearby'),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Recyclers List
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream:
                _firestore
                    .collection('recyclers')
                    .where('isActive', isEqualTo: true)
                    .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF9B5DE5),
                    ),
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return _buildEmptyState(
                  icon: LucideIcons.building2,
                  title: 'No Recyclers Found',
                  subtitle: 'Check back later for available recyclers',
                );
              }

              var recyclers =
                  snapshot.data!.docs.where((doc) {
                    var data = doc.data() as Map<String, dynamic>;
                    String name = (data['companyName'] ?? '').toLowerCase();
                    String city = (data['city'] ?? '').toLowerCase();

                    // Apply search filter
                    if (_searchQuery.isNotEmpty &&
                        !name.contains(_searchQuery) &&
                        !city.contains(_searchQuery)) {
                      return false;
                    }

                    // Apply category filter
                    if (_selectedFilter == 'Verified' &&
                        data['isVerified'] != true) {
                      return false;
                    }
                    if (_selectedFilter == 'Top Rated' &&
                        (data['rating'] ?? 0) < 4.0) {
                      return false;
                    }

                    return true;
                  }).toList();

              if (recyclers.isEmpty) {
                return _buildEmptyState(
                  icon: LucideIcons.searchX,
                  title: 'No Results',
                  subtitle: 'Try adjusting your filters',
                );
              }

              return ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: recyclers.length,
                itemBuilder: (context, index) {
                  var recycler =
                      recyclers[index].data() as Map<String, dynamic>;
                  return _buildRecyclerCard(recycler, recyclers[index].id);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label) {
    bool isSelected = _selectedFilter == label;
    return Padding(
      padding: EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedFilter = selected ? label : "All";
          });
        },
        backgroundColor: Colors.grey.shade100,
        selectedColor: Color(0xFF9B5DE5).withOpacity(0.2),
        labelStyle: TextStyle(
          color: isSelected ? Color(0xFF9B5DE5) : Colors.grey.shade700,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: isSelected ? Color(0xFF9B5DE5) : Colors.transparent,
          ),
        ),
      ),
    );
  }

  Widget _buildRecyclerCard(Map<String, dynamic> recycler, String recyclerId) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          // Header with logo and name
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                // Logo
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Color(0xFF9B5DE5).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child:
                      recycler['logoUrl'] != null
                          ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              recycler['logoUrl'],
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (context, error, stackTrace) => Icon(
                                    LucideIcons.building2,
                                    color: Color(0xFF9B5DE5),
                                  ),
                            ),
                          )
                          : Icon(
                            LucideIcons.building2,
                            color: Color(0xFF9B5DE5),
                          ),
                ),
                SizedBox(width: 12),
                // Company Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              recycler['companyName'] ?? 'Unknown',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          if (recycler['isVerified'] == true)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    LucideIcons.checkCircle2,
                                    size: 12,
                                    color: Colors.green.shade700,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Verified',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            LucideIcons.mapPin,
                            size: 14,
                            color: Colors.grey.shade600,
                          ),
                          SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${recycler['city'] ?? 'Unknown'}, ${recycler['state'] ?? ''}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (recycler['rating'] != null) ...[
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              LucideIcons.star,
                              size: 14,
                              color: Colors.amber,
                            ),
                            SizedBox(width: 4),
                            Text(
                              '${recycler['rating'].toStringAsFixed(1)}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              ' (${recycler['reviewCount'] ?? 0} reviews)',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Services
          if (recycler['services'] != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    (recycler['services'] as List)
                        .take(3)
                        .map(
                          (service) => Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              service,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        )
                        .toList(),
              ),
            ),

          SizedBox(height: 16),

          // Action Buttons
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                // Call Button
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _makePhoneCall(recycler['phone'] ?? ''),
                    icon: Icon(LucideIcons.phone, size: 16),
                    label: Text('Call'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Color(0xFF9B5DE5),
                      side: BorderSide(color: Color(0xFF9B5DE5)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                // Chat Button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _openChat(recycler, recyclerId),
                    icon: Icon(LucideIcons.messageCircle, size: 16),
                    label: Text('Chat'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF9B5DE5),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                // More Options
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: IconButton(
                    onPressed: () => _showMoreOptions(recycler),
                    icon: Icon(LucideIcons.moreVertical, size: 20),
                    color: Colors.grey.shade700,
                    padding: EdgeInsets.all(8),
                    constraints: BoxConstraints(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openChat(Map<String, dynamic> recycler, String recyclerId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => ChatScreen(
              userId: widget.userId,
              userName: widget.userName,
              recyclerId: recyclerId,
              recyclerName: recycler['companyName'] ?? 'Unknown',
              recyclerLogo: recycler['logoUrl'],
            ),
      ),
    );
  }

  void _showMoreOptions(Map<String, dynamic> recycler) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(height: 20),
                _buildBottomSheetOption(
                  icon: LucideIcons.mail,
                  title: 'Send Email',
                  onTap: () {
                    Navigator.pop(context);
                    _sendEmail(recycler['email'] ?? '');
                  },
                ),
                _buildBottomSheetOption(
                  icon: LucideIcons.mapPin,
                  title: 'View on Map',
                  onTap: () {
                    Navigator.pop(context);
                    _openMaps(recycler['address'] ?? '');
                  },
                ),
                _buildBottomSheetOption(
                  icon: LucideIcons.share2,
                  title: 'Share',
                  onTap: () {
                    Navigator.pop(context);
                    // Implement share functionality
                  },
                ),
                _buildBottomSheetOption(
                  icon: LucideIcons.flag,
                  title: 'Report',
                  onTap: () {
                    Navigator.pop(context);
                    // Implement report functionality
                  },
                  isDestructive: true,
                ),
                SizedBox(height: 10),
              ],
            ),
          ),
    );
  }

  Widget _buildBottomSheetOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : Colors.grey.shade700,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  // ==================== MY CHATS TAB ====================
  Widget _buildMyChatsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream:
          _firestore
              .collection('chats')
              .where('userId', isEqualTo: widget.userId)
              .orderBy('lastMessageTime', descending: true)
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF9B5DE5)),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState(
            icon: LucideIcons.messageCircle,
            title: 'No Chats Yet',
            subtitle: 'Start a conversation with a recycler',
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            var chat =
                snapshot.data!.docs[index].data() as Map<String, dynamic>;
            return _buildChatListItem(chat, snapshot.data!.docs[index].id);
          },
        );
      },
    );
  }

  Widget _buildChatListItem(Map<String, dynamic> chat, String chatId) {
    bool hasUnread = chat['unreadCount'] != null && chat['unreadCount'] > 0;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: Color(0xFF9B5DE5).withOpacity(0.1),
          backgroundImage:
              chat['recyclerLogo'] != null
                  ? NetworkImage(chat['recyclerLogo'])
                  : null,
          child:
              chat['recyclerLogo'] == null
                  ? Icon(LucideIcons.building2, color: Color(0xFF9B5DE5))
                  : null,
        ),
        title: Text(
          chat['recyclerName'] ?? 'Unknown',
          style: TextStyle(
            fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        subtitle: Text(
          chat['lastMessage'] ?? 'No messages yet',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _formatTimestamp(chat['lastMessageTime']),
              style: TextStyle(
                fontSize: 12,
                color: hasUnread ? Color(0xFF9B5DE5) : Colors.grey.shade600,
              ),
            ),
            if (hasUnread) ...[
              SizedBox(height: 4),
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Color(0xFF9B5DE5),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${chat['unreadCount']}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => ChatScreen(
                    userId: widget.userId,
                    userName: widget.userName,
                    recyclerId: chat['recyclerId'],
                    recyclerName: chat['recyclerName'],
                    recyclerLogo: chat['recyclerLogo'],
                    chatId: chatId,
                  ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 64, color: Colors.grey.shade400),
            ),
            SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';

    try {
      DateTime dateTime;
      if (timestamp is Timestamp) {
        dateTime = timestamp.toDate();
      } else if (timestamp is DateTime) {
        dateTime = timestamp;
      } else {
        return '';
      }

      DateTime now = DateTime.now();
      Duration difference = now.difference(dateTime);

      if (difference.inDays == 0) {
        return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
      }
    } catch (e) {
      return '';
    }
  }
}

// ==================== CHAT SCREEN ====================
class ChatScreen extends StatefulWidget {
  final String userId;
  final String userName;
  final String recyclerId;
  final String recyclerName;
  final String? recyclerLogo;
  final String? chatId;

  const ChatScreen({
    Key? key,
    required this.userId,
    required this.userName,
    required this.recyclerId,
    required this.recyclerName,
    this.recyclerLogo,
    this.chatId,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late String _currentChatId;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    if (widget.chatId != null) {
      _currentChatId = widget.chatId!;
      _markMessagesAsRead();
    } else {
      _currentChatId = await _createOrGetChat();
    }
    setState(() {
      _isInitialized = true;
    });
  }

  Future<String> _createOrGetChat() async {
    try {
      // Check if chat already exists
      var existingChat =
          await _firestore
              .collection('chats')
              .where('userId', isEqualTo: widget.userId)
              .where('recyclerId', isEqualTo: widget.recyclerId)
              .limit(1)
              .get();

      if (existingChat.docs.isNotEmpty) {
        return existingChat.docs.first.id;
      }

      // Create new chat
      var chatDoc = await _firestore.collection('chats').add({
        'userId': widget.userId,
        'userName': widget.userName,
        'recyclerId': widget.recyclerId,
        'recyclerName': widget.recyclerName,
        'recyclerLogo': widget.recyclerLogo,
        'lastMessage': '',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return chatDoc.id;
    } catch (e) {
      log('Error creating chat: $e');
      return '';
    }
  }

  Future<void> _markMessagesAsRead() async {
    try {
      await _firestore.collection('chats').doc(_currentChatId).update({
        'unreadCount': 0,
      });
    } catch (e) {
      log('Error marking messages as read: $e');
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    String message = _messageController.text.trim();
    _messageController.clear();

    try {
      // Add message to messages subcollection
      await _firestore
          .collection('chats')
          .doc(_currentChatId)
          .collection('messages')
          .add({
            'senderId': widget.userId,
            'senderName': widget.userName,
            'message': message,
            'timestamp': FieldValue.serverTimestamp(),
            'isRead': false,
          });

      // Update chat document
      await _firestore.collection('chats').doc(_currentChatId).update({
        'lastMessage': message,
        'lastMessageTime': FieldValue.serverTimestamp(),
      });

      // Scroll to bottom
      _scrollToBottom();
    } catch (e) {
      log('Error sending message: $e');
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFF9B5DE5).withOpacity(0.1),
              backgroundImage:
                  widget.recyclerLogo != null
                      ? NetworkImage(widget.recyclerLogo!)
                      : null,
              child:
                  widget.recyclerLogo == null
                      ? Icon(
                        LucideIcons.building2,
                        color: Color(0xFF9B5DE5),
                        size: 16,
                      )
                      : null,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.recyclerName,
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Active now',
                    style: TextStyle(color: Colors.green, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(LucideIcons.phone, color: Colors.black87),
            onPressed: () {
              // Add phone call functionality
            },
          ),
          IconButton(
            icon: Icon(LucideIcons.moreVertical, color: Colors.black87),
            onPressed: () {
              // Add more options
            },
          ),
        ],
      ),
      body:
          !_isInitialized
              ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF9B5DE5)),
                ),
              )
              : Column(
                children: [
                  // Messages List
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream:
                          _firestore
                              .collection('chats')
                              .doc(_currentChatId)
                              .collection('messages')
                              .orderBy('timestamp', descending: false)
                              .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF9B5DE5),
                              ),
                            ),
                          );
                        }

                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  LucideIcons.messageCircle,
                                  size: 64,
                                  color: Colors.grey.shade300,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No messages yet',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Start the conversation!',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _scrollToBottom();
                        });

                        return ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.all(16),
                          itemCount: snapshot.data!.docs.length,
                          itemBuilder: (context, index) {
                            var message =
                                snapshot.data!.docs[index].data()
                                    as Map<String, dynamic>;
                            bool isMe = message['senderId'] == widget.userId;
                            return _buildMessageBubble(message, isMe);
                          },
                        );
                      },
                    ),
                  ),

                  // Message Input
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Attachment Button
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: Icon(
                              LucideIcons.paperclip,
                              color: Colors.grey.shade700,
                            ),
                            onPressed: () {
                              // Add attachment functionality
                            },
                          ),
                        ),
                        SizedBox(width: 12),
                        // Text Input
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            decoration: InputDecoration(
                              hintText: 'Type a message...',
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                            ),
                            maxLines: null,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _sendMessage(),
                          ),
                        ),
                        SizedBox(width: 12),
                        // Send Button
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: Icon(LucideIcons.send, color: Colors.white),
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

  Widget _buildMessageBubble(Map<String, dynamic> message, bool isMe) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFF9B5DE5).withOpacity(0.1),
              child: Icon(
                LucideIcons.building2,
                color: Color(0xFF9B5DE5),
                size: 16,
              ),
            ),
            SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMe ? Color(0xFF9B5DE5) : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message['message'] ?? '',
                    style: TextStyle(
                      color: isMe ? Colors.white : Colors.black87,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    _formatMessageTime(message['timestamp']),
                    style: TextStyle(
                      color:
                          isMe
                              ? Colors.white.withOpacity(0.7)
                              : Colors.grey.shade600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) SizedBox(width: 8),
        ],
      ),
    );
  }

  String _formatMessageTime(dynamic timestamp) {
    if (timestamp == null) return '';

    try {
      DateTime dateTime;
      if (timestamp is Timestamp) {
        dateTime = timestamp.toDate();
      } else if (timestamp is DateTime) {
        dateTime = timestamp;
      } else {
        return '';
      }

      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
