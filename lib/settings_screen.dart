import 'package:flutter/material.dart';
import 'app_settings.dart';

class SettingsScreen extends StatefulWidget {
  final AppSettings settings;
  const SettingsScreen({super.key, required this.settings});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.settings.studentName == 'Student' ? '' : widget.settings.studentName,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                SwitchListTile(
                  title: const Text('Dark mode'),
                  value: widget.settings.darkMode,
                  onChanged: (val) => widget.settings.toggleDarkMode(val),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Your name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    widget.settings.setStudentName(_nameController.text);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Name saved!')),
                    );
                  },
                  child: const Text('Save Name'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => widget.settings.toggleLoggedIn(),
                  child: Text(widget.settings.loggedIn ? 'Log out' : 'Log in'),
                ),
                const SizedBox(height: 30),
                OutlinedButton(
                  onPressed: () async {
                    await widget.settings.resetPreferences();
                    _nameController.text = '';
                  },
                  child: const Text('Reset preferences'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
