import 'package:flutter/material.dart';

import '../services/session_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  static const Color _bgColor = Color(0xFFDCE6D2);
  static const Color _primary = Color(0xFF8FA486);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifications = true;
  bool appNotifications = true;
  bool _busy = false;

  Future<void> _logout() async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      await SessionService.instance.clear();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _tile(String title, {VoidCallback? onTap, Widget? trailing}) {
    return ListTile(
      title: Text(title),
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SettingsScreen._bgColor,

      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: SettingsScreen._primary,
      ),

      body: ListView(
        children: [
          // ACCOUNT
          _section("Account"),
          _tile("Edit Profile"),
          _tile("Change Password"),
          _tile("Connect Social"),

          const Divider(),

          // NOTIFICATIONS
          _section("Notifications"),
          SwitchListTile(
            title: const Text("Notifications"),
            value: notifications,
            onChanged: (val) {
              setState(() => notifications = val);
            },
          ),
          SwitchListTile(
            title: const Text("App Notifications"),
            value: appNotifications,
            onChanged: (val) {
              setState(() => appNotifications = val);
            },
          ),

          const Divider(),

          // MORE
          _section("More"),
          _tile("Language"),
          _tile("State"),
          _tile("Switch Account"),

          const SizedBox(height: 20),

          // LOGOUT BUTTON
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _busy ? null : _logout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SettingsScreen._primary,
                ),
                child: _busy
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Log out"),
              ),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}