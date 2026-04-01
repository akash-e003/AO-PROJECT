import 'package:flutter/material.dart';
import '../utils/permission_utils.dart';
import 'home_screen.dart';

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({Key? key}) : super(key: key);

  @override
  _PermissionScreenState createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> with WidgetsBindingObserver {
  bool _storageGranted = false;
  bool _notificationGranted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkInitialPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkInitialPermissions();
    }
  }

  Future<void> _checkInitialPermissions() async {
    bool storage = await PermissionUtils.checkStoragePermission();
    bool notification = await PermissionUtils.checkNotificationPermission();
    setState(() {
      _storageGranted = storage;
      _notificationGranted = notification;
    });
  }

  void _checkAndProceed() {
    if (_storageGranted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Storage permission is required!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permissions Required'),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text(
              'To provide the best experience, we need the following access:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 32),
            _buildPermissionItem(
              title: 'Storage Access',
              description: 'Required to read and modify your files.',
              icon: Icons.storage,
              isGranted: _storageGranted,
              onTap: () async {
                bool granted = await PermissionUtils.requestStoragePermission();
                setState(() => _storageGranted = granted);
              },
            ),
            const Divider(),
            _buildPermissionItem(
              title: 'Notification',
              description: 'To let you know when background tasks finish.',
              icon: Icons.notifications,
              isGranted: _notificationGranted,
              onTap: () async {
                bool granted = await PermissionUtils.requestNotificationPermission();
                setState(() => _notificationGranted = granted);
              },
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF185FA5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _checkAndProceed,
                child: const Text('Allow & Continue', style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionItem({
    required String title,
    required String description,
    required IconData icon,
    required bool isGranted,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: Colors.blue.withOpacity(0.1),
        child: Icon(icon, color: const Color(0xFF185FA5)),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(description),
      trailing: Switch(
        value: isGranted,
        onChanged: (val) {
          if (val && !isGranted) onTap();
        },
        activeColor: const Color(0xFF185FA5),
      ),
    );
  }
}
