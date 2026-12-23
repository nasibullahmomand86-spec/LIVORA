
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifications = true;
  bool privateAccount = false;
  bool darkMode = true;
  String selectedLanguage = 'English';

  final List<String> languages = [
    'English',
    'فارسی',
    'دری',
    'العربية',
    'اردو',
    'Türkçe',
    'پښتو',
    'Français',
    'Español',
    'Deutsch',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090916),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111126),
        elevation: 0,
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Account Settings',
            style: TextStyle(
              color: Color(0xFFB58AFF),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          _settingTile(
            Icons.person_outline,
            'Edit Profile',
            'Manage your personal information',
            () {},
          ),
          _settingTile(
            Icons.lock_outline,
            'Change Password',
            'Protect your account',
            () {},
          ),
          _settingTile(
            Icons.security,
            'Security',
            'Manage account security',
            () {},
          ),

          const SizedBox(height: 25),

          const Text(
            'Privacy & Notifications',
            style: TextStyle(
              color: Color(0xFFB58AFF),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          _switchTile(
            Icons.notifications_outlined,
            'Notifications',
            'Receive activity notifications',
            notifications,
            (value) {
              setState(() => notifications = value);
            },
          ),
          _switchTile(
            Icons.lock_person_outlined,
            'Private Account',
            'Only approved followers can see your posts',
            privateAccount,
            (value) {
              setState(() => privateAccount = value);
            },
          ),

          const SizedBox(height: 25),

          const Text(
            'Appearance & Language',
            style: TextStyle(
              color: Color(0xFFB58AFF),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          _switchTile(
            Icons.dark_mode_outlined,
            'Dark Mode',
            'Use dark appearance',
            darkMode,
            (value) {
              setState(() => darkMode = value);
            },
          ),

          Container(
            margin: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF17172D),
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: const Icon(
                Icons.language,
                color: Color(0xFFB58AFF),
              ),
              title: const Text(
                'App Language',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                selectedLanguage,
                style: const TextStyle(color: Colors.white54),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white54,
                size: 16,
              ),
              onTap: _showLanguageDialog,
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'About LIVORA',
            style: TextStyle(
              color: Color(0xFFB58AFF),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          _settingTile(
            Icons.info_outline,
            'About Us',
            'Discover the LIVORA platform',
            () {},
          ),
          _settingTile(
            Icons.help_outline,
            'Help & Support',
            'Get assistance',
            () {},
          ),
          _settingTile(
            Icons.description_outlined,
            'Terms & Privacy Policy',
            'Read our policies',
            () {},
          ),

          const SizedBox(height: 25),

          Center(
            child: Text(
              'LIVORA • Version 1.0.0',
              style: TextStyle(
                color: Colors.white.withOpacity(0.35),
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _settingTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF17172D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: const Color(0xFFB58AFF),
        ),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white54),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white38,
          size: 15,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _switchTile(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF17172D),
        borderRadius: BorderRadius.circular(16),
      ),
      child: SwitchListTile(
        secondary: Icon(
          icon,
          color: const Color(0xFFB58AFF),
        ),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white54),
        ),
        value: value,
        activeThumbColor: const Color(0xFFB58AFF),
        onChanged: onChanged,
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF17172D),
          title: const Text(
            'Choose Language',
            style: TextStyle(color: Colors.white),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: languages.map((language) {
                return RadioListTile<String>(
                  title: Text(
                    language,
                    style: const TextStyle(color: Colors.white),
                  ),
                  value: language,
                  groupValue: selectedLanguage,
                  activeColor: const Color(0xFFB58AFF),
                  onChanged: (value) {
                    setState(() {
                      selectedLanguage = value!;
                    });
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
