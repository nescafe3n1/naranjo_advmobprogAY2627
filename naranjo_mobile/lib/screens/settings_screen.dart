import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';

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
					trailing: Switch(
						value: theme.isDark,
						onChanged: (_) => theme.toggleTheme(),
					),
				),
			),
		);
	}
}
