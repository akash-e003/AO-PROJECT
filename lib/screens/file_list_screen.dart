import 'dart:io';
import 'package:flutter/material.dart';
import '../utils/file_utils.dart';
import 'viewer_screen.dart';

class FileListScreen extends StatefulWidget {
  final FileCategory category;
  final String title;

  const FileListScreen({
    Key? key,
    required this.category,
    required this.title,
  }) : super(key: key);

  @override
  _FileListScreenState createState() => _FileListScreenState();
}

class _FileListScreenState extends State<FileListScreen> {
  List<File> _files = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    setState(() => _isLoading = true);
    var files = await FileUtils.getFiles(widget.category);
    setState(() {
      _files = files;
      _isLoading = false;
    });
  }

  void _openFile(File file) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ViewerScreen(file: file),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFF0C447C),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _files.isEmpty
              ? Center(child: Text('No ${widget.title} found.'))
              : ListView.separated(
                  itemCount: _files.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    File file = _files[index];
                    String filename = file.path.split('/').last;
                    int size = 0;
                    try { size = file.lengthSync(); } catch (_) {}
                    DateTime modified = DateTime.now();
                    try { modified = file.lastModifiedSync(); } catch (_) {}

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: _buildFileIcon(),
                      title: Text(filename, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Row(
                        children: [
                          Text(FileUtils.formatBytes(size, 2)),
                          const SizedBox(width: 8),
                          Text("${modified.day}/${modified.month}/${modified.year}"),
                        ],
                      ),
                      onTap: () => _openFile(file),
                    );
                  },
                ),
    );
  }

  Widget _buildFileIcon() {
    IconData icon;
    Color color;
    switch (widget.category) {
      case FileCategory.documents:
        icon = Icons.description;
        color = Colors.blue;
        break;
      case FileCategory.images:
        icon = Icons.image;
        color = Colors.orange;
        break;
      case FileCategory.videos:
        icon = Icons.videocam;
        color = Colors.purple;
        break;
      case FileCategory.audio:
        icon = Icons.audiotrack;
        color = Colors.green;
        break;
      case FileCategory.archives:
        icon = Icons.folder_zip;
        color = Colors.red;
        break;
      case FileCategory.apk:
        icon = Icons.android;
        color = Colors.teal;
        break;
      default:
        icon = Icons.insert_drive_file;
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color),
    );
  }
}
