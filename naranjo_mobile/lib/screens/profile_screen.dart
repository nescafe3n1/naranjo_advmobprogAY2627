import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/user.dart';
import '../services/user_service.dart';
import '../widgets/custom_text.dart';

// Enhancement 3: Rendering the data on the profile_screen creating UI on it.
class ProfileScreen extends StatelessWidget {
  final User? user;

  const ProfileScreen({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final currentUser = user!;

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
                  backgroundImage: currentUser.image.isNotEmpty
                      ? NetworkImage(currentUser.image)
                      : null,
                  child: currentUser.image.isEmpty
                      ? Icon(Icons.person, size: 40.sp, color: Colors.grey)
                      : null,
                ),
                SizedBox(height: 12.h),
                // Full Name
                CustomText(
                  text: '${currentUser.firstName} ${currentUser.lastName}',
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4.h),
                // Username
                Text(
                  '@${currentUser.username}',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.sp,
                    color: const Color(0xFFF1B738),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // User Information Details Card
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
                  value: currentUser.email,
                ),
                const Divider(height: 24),
                // Gender Row
                _buildInfoRow(
                  icon: Icons.people_outline,
                  label: 'Gender',
                  value: currentUser.gender,
                ),
                const Divider(height: 24),
                // User ID Row
                _buildInfoRow(
                  icon: Icons.badge_outlined,
                  label: 'User ID',
                  value: '#${currentUser.id}',
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),

          // Log Out Button
          SizedBox(
            width: double.infinity,
            height: 50.h,
            child: ElevatedButton.icon(
              onPressed: () async {
                final userService = UserService();
                await userService.logout();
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
