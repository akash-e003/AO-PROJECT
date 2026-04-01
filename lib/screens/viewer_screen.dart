import 'dart:io';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:open_filex/open_filex.dart';
import '../utils/file_utils.dart';
import '../widgets/edit_toolbar.dart';

class ViewerScreen extends StatefulWidget {
  final File file;

  const ViewerScreen({Key? key, required this.file}) : super(key: key);

  @override
  _ViewerScreenState createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  late FileCategory _category;

  @override
  void initState() {
    super.initState();
    _category = FileUtils.getFileCategory(widget.file.path);
  }

  void _openExternally() {
    OpenFilex.open(widget.file.path);
  }

  void _editImage() async {
    final imageBytes = await widget.file.readAsBytes();
    if (!mounted) return;
    
    var editedImage = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageEditor(
          image: imageBytes,
        ),
      ),
    );
    
    if (editedImage != null) {
      // Save it back or handle
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image edited (in memory preview).')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    String filename = widget.file.path.split('/').last;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(filename, style: const TextStyle(fontSize: 16)),
        backgroundColor: const Color(0xFF0C447C),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_new),
            tooltip: 'Open with...',
            onPressed: _openExternally,
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildViewer(),
          ),
          EditToolbar(
            category: _category,
            onAction: (action) {
              if (action == 'Edit Image') {
                _editImage();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$action not fully implemented yet.')),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildViewer() {
    switch (_category) {
      case FileCategory.documents:
        if (widget.file.path.toLowerCase().endsWith('.pdf')) {
          return SfPdfViewer.file(widget.file);
        } else {
          return _buildUnsupportedViewer(Icons.description, 'Document Viewer Placeholder\n(Use Open Externally)');
        }
      case FileCategory.images:
        return Center(
          child: InteractiveViewer(
            child: Image.file(widget.file),
          ),
        );
      case FileCategory.videos:
        // Due to complexity of setting up video player natively, we offer external or a placeholder UI
        return _buildUnsupportedViewer(Icons.videocam, 'Video Player Placeholder\n(Tap Top Right button to play)');
      case FileCategory.audio:
        return _buildUnsupportedViewer(Icons.audiotrack, 'Audio Player Placeholder\n(Tap Top Right button to play)');
      case FileCategory.archives:
        return _buildUnsupportedViewer(Icons.folder_zip, 'Archive Viewer Placeholder\n(Extract feature in progress)');
      default:
        return _buildUnsupportedViewer(Icons.insert_drive_file, 'File not supported for inline viewing\nUse External Open');
    }
  }

  Widget _buildUnsupportedViewer(IconData icon, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.white54),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _openExternally,
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open Externally'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF185FA5),
              foregroundColor: Colors.white,
            ),
          )
        ],
      ),
    );
  }
}
