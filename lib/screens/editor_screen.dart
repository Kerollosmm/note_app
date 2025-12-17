import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/note.dart';
import '../services/storage_service.dart';

class EditorScreen extends StatefulWidget {
  final Note? note;

  const EditorScreen({super.key, this.note});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _bodyController;
  late List<String> _tags;
  bool _isDirty = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _bodyController = TextEditingController(text: widget.note?.body ?? '');
    _tags = List.from(widget.note?.tags ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.isEmpty && body.isEmpty) return;

    final storage = Provider.of<StorageService>(context, listen: false);

    if (widget.note != null) {
      widget.note!.title = title;
      widget.note!.body = body;
      widget.note!.tags = _tags;
      await storage.updateNote(widget.note!);
    } else {
      final newNote = Note.create(title: title, body: body, tags: _tags);
      await storage.addNote(newNote);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMetaInfo(),
                    _buildTags(),
                    _buildTitleInput(),
                    _buildBodyInput(),
                  ],
                ),
              ),
            ),
            _buildFormattingToolbar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () {
              if (_isDirty) {
                _saveNote();
              }
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back_ios_new),
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
              padding: const EdgeInsets.all(12),
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.ios_share),
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                  padding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () {
                  _saveNote();
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text('Done', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaInfo() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16.0),
      child: Center(
        child: Text(
          'LAST EDITED TODAY AT 10:42 AM', // Placeholder
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildTags() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ..._tags.map((tag) => Chip(
              label: Text(tag, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              backgroundColor: Theme.of(context).colorScheme.surface,
              side: BorderSide.none,
              avatar: const CircleAvatar(radius: 3, backgroundColor: Colors.blue),
            )),
        IconButton(
          onPressed: _showAddTagDialog,
          icon: const Icon(Icons.add, size: 16),
          style: IconButton.styleFrom(
            side: const BorderSide(style: BorderStyle.solid, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  void _showAddTagDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String newTag = '';
        return AlertDialog(
          title: const Text('Add Tag'),
          content: TextField(
            autofocus: true,
            onChanged: (value) => newTag = value,
            decoration: const InputDecoration(hintText: 'Tag name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (newTag.isNotEmpty) {
                  setState(() {
                    _tags.add(newTag);
                    _isDirty = true;
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTitleInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: TextField(
        controller: _titleController,
        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, height: 1.1),
        decoration: InputDecoration(
          hintText: 'Untitled Note',
          hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (_) => _isDirty = true,
      ),
    );
  }

  Widget _buildBodyInput() {
    return TextField(
      controller: _bodyController,
      maxLines: null,
      style: const TextStyle(fontSize: 18, height: 1.5),
      decoration: InputDecoration(
        hintText: 'Start typing...',
        hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
      onChanged: (_) => _isDirty = true,
    );
  }

  Widget _buildFormattingToolbar() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
             BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
             _buildToolbarButton(Icons.format_bold, true),
             _buildToolbarButton(Icons.format_italic, false),
             _buildToolbarButton(Icons.format_underlined, false),
             Container(width: 1, height: 24, color: Colors.grey.withOpacity(0.3), margin: const EdgeInsets.symmetric(horizontal: 4)),
             _buildToolbarButton(Icons.format_list_bulleted, false),
             _buildToolbarButton(Icons.check_box_outlined, false),
             _buildToolbarButton(Icons.add_photo_alternate_outlined, false),
             _buildToolbarButton(Icons.palette_outlined, false),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbarButton(IconData icon, bool isActive) {
    return Container(
      width: 44,
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: isActive ? Theme.of(context).colorScheme.primary : Colors.transparent,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        onPressed: () {},
        icon: Icon(
          icon,
          color: isActive ? Colors.black : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          size: 20,
        ),
      ),
    );
  }
}
