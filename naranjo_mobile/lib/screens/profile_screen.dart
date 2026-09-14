import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/user.dart';
import '../services/user_service.dart';
import '../widgets/custom_text.dart';

// Enhancement 3: Profile Screen

class ProfileScreen extends StatefulWidget {
  final User? user;

  const ProfileScreen({super.key, this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Enhancement 3: Fetch user data via UserService().getUserData()
  Future<void> _loadUserData() async {
    try {
      final data = await _userService.getUserData();
      if (!mounted) return;
      setState(() {
        _userData = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Enhancement 3: Allow update username
  void _showUpdateUsernameDialog() {
    final controller = TextEditingController(
      text: _userData?['username'] ?? '',
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Username'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'New Username',
              hintText: 'Enter new username',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Username cannot be empty';
              if (v.trim().length < 3) return 'At least 3 characters required';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E3882),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(ctx);
              try {
                // Enhancement 1: updateUsername via UserService
                await _userService.updateUsername(username: controller.text.trim());
                await _loadUserData();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Username updated successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to update username: $e'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // Enhancement 3: Allow change password
  void _showChangePasswordDialog() {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Password'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: currentPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Current Password',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New Password',
                  hintText: 'Min. 6 characters',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (v.length < 6) return 'At least 6 characters required';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E3882),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final email = _userData?['email'] ?? '';
              Navigator.pop(ctx);
              try {
                // Enhancement 1: resetPasswordFromCurrentPassword via UserService
                await _userService.resetPasswordFromCurrentPassword(
                  currentPassword: currentPasswordController.text.trim(),
                  newPassword: newPasswordController.text.trim(),
                  email: email,
                );
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password changed successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to change password: $e'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  // Enhancement 3: Allow delete account
  void _showDeleteAccountDialog() {
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Are you sure you want to permanently delete your account? Enter your password to confirm.',
                style: TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm Password',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Password required' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final email = _userData?['email'] ?? '';
              Navigator.pop(ctx);
              try {
                // Enhancement 1: deleteAccount via UserService
                await _userService.deleteAccount(
                  email: email,
                  password: passwordController.text.trim(),
                );
                if (!mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/signin',
                  (route) => false,
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to delete account: $e'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final data = _userData ?? {};
    // Enhancement 3: Show user details depending on the LoginType()
    final loginType = data['loginType'] ?? 'dummyjson';
    final isFirebase = loginType == 'firebase';

    final String firstName = data['firstName'] ?? widget.user?.firstName ?? '';
    final String lastName = data['lastName'] ?? widget.user?.lastName ?? '';
    final String fullName = '$firstName $lastName'.trim().isNotEmpty
        ? '$firstName $lastName'.trim()
        : (data['username'] ?? 'User');
    final String username = data['username'] ?? widget.user?.username ?? '';
    final String email = data['email'] ?? widget.user?.email ?? '';
    final String image = data['image'] ?? widget.user?.image ?? '';
    final String gender = data['gender'] ?? widget.user?.gender ?? '';
    final String contactNo = data['contactNo'] ?? '';
    final int age = data['age'] ?? 0;
    final int id = data['id'] ?? widget.user?.id ?? 0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Column(
        children: [
          // User Avatar & Name Card
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 16.w),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 42.r,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: image.isNotEmpty ? NetworkImage(image) : null,
                  child: image.isEmpty
                      ? Icon(
                          isFirebase ? Icons.verified_user : Icons.person,
                          size: 40.sp,
                          color: const Color(0xFF2E3882),
                        )
                      : null,
                ),
                SizedBox(height: 12.h),
                // Full Name
                CustomText(
                  text: fullName,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4.h),
                // Username
                Text(
                  '@$username',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.sp,
                    color: const Color(0xFFF1B738),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 8.h),
                // LoginType Badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: isFirebase
                        ? Colors.orange.shade50
                        : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isFirebase ? Colors.orange : const Color(0xFF2E3882),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    isFirebase ? 'Firebase Auth' : 'DummyJSON Auth',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: isFirebase ? Colors.deepOrange : const Color(0xFF2E3882),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // Enhancement 3: User Details Card depending on LoginType
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Email Row
                _buildInfoRow(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: email.isNotEmpty ? email : 'N/A',
                ),
                const Divider(height: 20),

                if (isFirebase) ...[
                  // Firebase-specific fields (from signup_screen / dummyjson.com/users)
                  if (contactNo.isNotEmpty) ...[
                    _buildInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Contact No',
                      value: contactNo,
                    ),
                    const Divider(height: 20),
                  ],
                  if (age > 0) ...[
                    _buildInfoRow(
                      icon: Icons.cake_outlined,
                      label: 'Age',
                      value: '$age years old',
                    ),
                    const Divider(height: 20),
                  ],
                  _buildInfoRow(
                    icon: Icons.security_outlined,
                    label: 'Auth Method',
                    value: 'Firebase SDK',
                  ),
                ] else ...[
                  // DummyJSON-specific fields
                  if (gender.isNotEmpty) ...[
                    _buildInfoRow(
                      icon: Icons.people_outline,
                      label: 'Gender',
                      value: gender,
                    ),
                    const Divider(height: 20),
                  ],
                  _buildInfoRow(
                    icon: Icons.badge_outlined,
                    label: 'User ID',
                    value: '#$id',
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // Enhancement 3: Allow update username, change password, delete account
          if (isFirebase) ...[
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.edit_outlined, color: Color(0xFF2E3882)),
                    title: const Text('Update Username'),
                    subtitle: const Text('Change your public display username'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: _showUpdateUsernameDialog,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.lock_reset_outlined, color: Color(0xFF2E3882)),
                    title: const Text('Change Password'),
                    subtitle: const Text('Update your Firebase account password'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: _showChangePasswordDialog,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.delete_forever_outlined, color: Colors.red),
                    title: const Text('Delete Account', style: TextStyle(color: Colors.red)),
                    subtitle: const Text('Permanently remove your account'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.red),
                    onTap: _showDeleteAccountDialog,
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
          ],

          // Enhancement 1 & 3: Log Out Button (clears session/token and redirects to login)
          SizedBox(
            width: double.infinity,
            height: 50.h,
            child: ElevatedButton.icon(
              onPressed: () async {
                // Enhancement 1: Clears session/token and redirects to login
                await _userService.logout();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/signin',
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout, color: Colors.white),
              label: Text(
                'Log Out',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF574D),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFF1B738), size: 20.sp),
        SizedBox(width: 12.w),
        CustomText(
          text: label,
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
        const Spacer(),
        Expanded(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13.sp,
              color: Colors.grey.shade600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

