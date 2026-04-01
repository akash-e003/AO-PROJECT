import 'package:flutter/material.dart';
import '../utils/file_utils.dart';

class EditToolbar extends StatelessWidget {
  final FileCategory category;
  final Function(String) onAction;

  const EditToolbar({Key? key, required this.category, required this.onAction}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    List<Widget> actions = _buildActions();
    
    if (actions.isEmpty) return const SizedBox.shrink();

    return Container(
      color: const Color(0xFF185FA5),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: actions,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActions() {
    switch (category) {
      case FileCategory.images:
        return [
          _actionButton(Icons.edit, 'Edit Image'),
          _actionButton(Icons.crop, 'Crop'),
          _actionButton(Icons.filter, 'Filters'),
        ];
      case FileCategory.videos:
        return [
          _actionButton(Icons.cut, 'Trim'),
          _actionButton(Icons.music_note, 'Audio'),
        ];
      case FileCategory.documents:
        return [
          _actionButton(Icons.edit_document, 'Edit Text'),
          _actionButton(Icons.draw, 'Annotate'),
        ];
      default:
        return [
          _actionButton(Icons.info, 'Properties'),
          _actionButton(Icons.share, 'Share'),
        ];
    }
  }

  Widget _actionButton(IconData icon, String label) {
    return InkWell(
      onTap: () => onAction(label),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
