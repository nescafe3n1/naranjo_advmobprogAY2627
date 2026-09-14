import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../services/user_service.dart';

// Enhancement 3: Profile Screen & Settings

class SettingsScreen extends StatelessWidget {
	const SettingsScreen({super.key});

	@override
	Widget build(BuildContext context) {
		final theme = context.watch<ThemeProvider>();
		return Scaffold(
			appBar: AppBar(
				title: const Text('Settings'),
				backgroundColor: const Color(0xFF2E3882),
				foregroundColor: Colors.white,
			),
			body: Padding(
				padding: const EdgeInsets.all(16.0),
				child: Column(
					children: [
						ListTile(
							leading: const Icon(Icons.dark_mode_outlined, color: Color(0xFF2E3882)),
							title: const Text('Dark Mode'),
							trailing: Switch(
								value: theme.isDark,
								onChanged: (_) => theme.toggleTheme(),
							),
						),
						const Divider(),
						// Enhancement 3: Include Logout in settings -> back to login
						ListTile(
							leading: const Icon(Icons.logout, color: Colors.red),
							title: const Text(
								'Log Out',
								style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
							),
							subtitle: const Text('Sign out of your current account'),
							onTap: () async {
								final userService = UserService();
								// Enhancement 1 & 3: Clears session/token and redirects to login
								await userService.logout();
								if (!context.mounted) return;
								Navigator.pushNamedAndRemoveUntil(
									context,
									'/signin',
									(route) => false,
								);
							},
						),
					],
				),
			),
		);
	}
}

