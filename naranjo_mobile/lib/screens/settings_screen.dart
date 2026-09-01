import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

// Enhancement 3: Add settings page to move the dark/light mode switch
class SettingsScreen extends StatelessWidget {
	const SettingsScreen({super.key});

	@override
	Widget build(BuildContext context) {
		final theme = context.watch<ThemeProvider>();
		return Scaffold(
			appBar: AppBar(title: const Text('Settings')),
			body: Padding(
				padding: const EdgeInsets.all(16.0),
				child: ListTile(
					title: const Text('Dark Mode'),
					// Enhancement 3: Dark/light mode switch relocated here
					trailing: Switch(
						value: theme.isDark,
						onChanged: (_) => theme.toggleTheme(),
					),
				),
			),
		);
	}
}
