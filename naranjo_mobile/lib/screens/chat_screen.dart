import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../services/chat_service.dart';
import '../services/user_service.dart';
import '../widgets/custom_text.dart';
import 'chat_detailscreen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _searchChatController = TextEditingController();
  final ChatService _chatService = ChatService();
  String? _currentUserEmail;
  String? _currentUserId;
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final userData = await userService.value.getUserData();
    if (mounted) {
      setState(() {
        _currentUserEmail = userData['email'];
        _currentUserId = (userData['uid'] ?? '').toString();
      });
    }
  }

  @override
  void dispose() {
    _searchChatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: CustomText(
          text: 'Messages',
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
        ),
        backgroundColor: const Color(0xFF2E3882),
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Column(
        children: [
          SizedBox(height: 16.h),
          // Enhancement 2: Chat List - Search Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: TextField(
              controller: _searchChatController,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                setState(() {
                  _searchText = value.trim();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search chat by name or email...',
                hintStyle: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13.sp,
                  color: Colors.grey.shade500,
                ),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF2E3882)),
                suffixIcon: _searchText.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.cancel, color: Colors.grey),
                        onPressed: () {
                          setState(() {
                            _searchChatController.clear();
                            _searchText = '';
                          });
                        },
                      )
                    : null,
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: Color(0xFF2E3882), width: 1.5),
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          // Users Stream
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _chatService.getUsersStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator.adaptive(),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: CustomText(
                      text: 'Error loading users: ${snapshot.error}',
                      fontSize: 14.sp,
                    ),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: CustomText(
                      text: 'No users found',
                      fontSize: 16.sp,
                    ),
                  );
                }

                // Enhancement 1: Exclude the current logged-in user from the list
                List<Map<String, dynamic>> users = snapshot.data!.where((u) {
                  final email = (u['email'] ?? '').toString().toLowerCase();
                  final uid = (u['uid'] ?? '').toString();
                  final currEmail = (_currentUserEmail ?? '').toLowerCase();
                  final currUid = _currentUserId ?? '';
                  if (currUid.isNotEmpty && uid == currUid) return false;
                  if (currEmail.isNotEmpty && email == currEmail) return false;
                  return true;
                }).toList();

                // Enhancement 2: Filter and locate other users by name or email
                if (_searchText.isNotEmpty) {
                  users = users.where((u) {
                    final fName = (u['firstName'] ?? '').toString().toLowerCase();
                    final lName = (u['lastName'] ?? '').toString().toLowerCase();
                    final username = (u['username'] ?? '').toString().toLowerCase();
                    final email = (u['email'] ?? '').toString().toLowerCase();
                    final query = _searchText.toLowerCase();
                    return fName.contains(query) ||
                        lName.contains(query) ||
                        username.contains(query) ||
                        email.contains(query);
                  }).toList();
                }

                if (users.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_search_outlined, size: 56.sp, color: Colors.grey.shade400),
                        SizedBox(height: 8.h),
                        CustomText(
                          text: _searchText.isNotEmpty ? 'No users matching search' : 'No other users available',
                          fontSize: 15.sp,
                          color: Colors.grey.shade600,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  itemCount: users.length,
                  separatorBuilder: (context, index) => SizedBox(height: 8.h),
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final firstName = (user['firstName'] ?? '').toString();
                    final lastName = (user['lastName'] ?? '').toString();
                    final fullName = '$firstName $lastName'.trim();
                    final displayName = fullName.isNotEmpty
                        ? fullName
                        : (user['username'] ?? user['email'] ?? 'User');
                    final email = (user['email'] ?? 'No email').toString();

                    return Card(
                      elevation: 1.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatDetailScreen(
                                currentUserEmail: _currentUserEmail ?? '',
                                tappedUser: user,
                              ),
                            ),
                          );
                        },
                        leading: CircleAvatar(
                          radius: 24.r,
                          backgroundColor: const Color(0xFF2E3882).withValues(alpha: 0.15),
                          child: CustomText(
                            text: firstName.isNotEmpty
                                ? firstName[0].toUpperCase()
                                : (displayName.isNotEmpty ? displayName[0].toUpperCase() : '?'),
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2E3882),
                          ),
                        ),
                        title: CustomText(
                          text: displayName,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                        subtitle: CustomText(
                          text: email,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey.shade600,
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Color(0xFF2E3882),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
