import 'dart:io';
import 'package:flutter/material.dart';
import 'package:storage_info/storage_info.dart';
import '../widgets/storage_bar.dart';
import '../widgets/file_card.dart';
import '../utils/file_utils.dart';
import 'file_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _usedSpace = 0;
  double _totalSpace = 0;
  String _usedLabel = "0 GB";
  String _totalLabel = "0 GB";
  List<File> _recentFiles = [];

  @override
  void initState() {
    super.initState();
    _loadStorageInfo();
    _loadRecentFiles();
  }

  Future<void> _loadStorageInfo() async {
    // Fallback while storage_info API resolves
    setState(() {
      _totalSpace = 128; // 128 GB Total
      _usedSpace = 45;   // 45 GB Used
      _totalLabel = "128.0 GB";
      _usedLabel = "45.0 GB";
    });
  }

  Future<void> _loadRecentFiles() async {
    var files = await FileUtils.getFiles(FileCategory.all);
    setState(() {
      _recentFiles = files.take(5).toList();
    });
  }

  void _openCategory(FileCategory category, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FileListScreen(category: category, title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('AO Storage', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0C447C))),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF0C447C)),
            onPressed: () {
              // Search feature placeholder
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StorageBar(
              usedSpace: _usedSpace,
              totalSpace: _totalSpace,
              usedSpaceLabel: _usedLabel,
              totalSpaceLabel: _totalLabel,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text(
                'Categories',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0C447C)),
              ),
            ),
            _buildCategoriesGrid(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Text(
                'Recent Files',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0C447C)),
              ),
            ),
            _buildRecentFilesList(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: const Color(0xFF185FA5),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.access_time), label: 'Recent'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Saved'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _buildCategoriesGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.3,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          FileCard(
            title: 'Documents',
            subtitle: 'PDF, DOCX, TXT',
            icon: Icons.description,
            color: Colors.blue,
            onTap: () => _openCategory(FileCategory.documents, 'Documents'),
          ),
          FileCard(
            title: 'Images',
            subtitle: 'JPG, PNG, GIF',
            icon: Icons.image,
            color: Colors.orange,
            onTap: () => _openCategory(FileCategory.images, 'Images'),
          ),
          FileCard(
            title: 'Videos',
            subtitle: 'MP4, MKV, AVI',
            icon: Icons.videocam,
            color: Colors.purple,
            onTap: () => _openCategory(FileCategory.videos, 'Videos'),
          ),
          FileCard(
            title: 'Audio',
            subtitle: 'MP3, WAV',
            icon: Icons.audiotrack,
            color: Colors.green,
            onTap: () => _openCategory(FileCategory.audio, 'Audio'),
          ),
          FileCard(
            title: 'Archives',
            subtitle: 'ZIP, RAR',
            icon: Icons.folder_zip,
            color: Colors.red,
            onTap: () => _openCategory(FileCategory.archives, 'Archives'),
          ),
          FileCard(
            title: 'APKs',
            subtitle: 'Installers',
            icon: Icons.android,
            color: Colors.teal,
            onTap: () => _openCategory(FileCategory.apk, 'APK Files'),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentFilesList() {
    if (_recentFiles.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text('No recent files found.'),
        ),
      );
    }
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _recentFiles.length,
      itemBuilder: (context, index) {
        File file = _recentFiles[index];
        String filename = file.path.split('/').last;
        int size = 0;
        try { size = file.lengthSync(); } catch (_) {}
        
        return ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.insert_drive_file, color: Colors.blue),
          ),
          title: Text(filename, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(FileUtils.formatBytes(size, 2)),
          onTap: () {
            // Open viewer based on type
          },
        );
      },
    );
  }
}
