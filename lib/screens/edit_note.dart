import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:notes_app/models/note_model.dart';
import '../provider/notes_provider.dart';

class EditNoteScreen extends StatefulWidget {
  final Notes? note;
  final String heroTag;

  const EditNoteScreen({super.key, this.note, required this.heroTag});

  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.note?.description ?? '',
    );

    _titleController.addListener(_trackChanges);
    _descriptionController.addListener(_trackChanges);
  }

  void _trackChanges() {
    final originalTitle = widget.note?.title ?? '';
    final originalDesc = widget.note?.description ?? '';
    _hasUnsavedChanges =
        _titleController.text != originalTitle ||
        _descriptionController.text != originalDesc;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<bool> _confirmDiscardChanges() async {
    if (!_hasUnsavedChanges) return true;
    return await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text("Discard changes?"),
                content: const Text(
                  "You have unsaved changes. Are you sure you want to leave without saving?",
                ),
                actions: [
                  TextButton(
                    child: const Text("Cancel"),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  TextButton(
                    child: const Text(
                      "Discard",
                      style: TextStyle(color: Colors.red),
                    ),
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ],
              ),
        ) ??
        false;
  }

  Future<void> _saveNote() async {
    if (!_formKey.currentState!.validate()) return;
    final noteProvider = context.read<NoteProvider>();
    final now = DateTime.now();

    if (widget.note != null) {
      await noteProvider.updateNote(
        widget.note!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          timeStamp: now,
        ),
      );
    } else {
      await noteProvider.addNote(
        Notes(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          timeStamp: now,
        ),
      );
    }
    _hasUnsavedChanges = false;
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<NoteProvider, bool>(
      (provider) => provider.isLoading,
    );
    final verticalSpacing = MediaQuery.of(context).size.height * 0.02;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final canExit = await _confirmDiscardChanges();
        if (canExit && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.note != null ? 'Edit Note' : 'New Note'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              final canPop = await _confirmDiscardChanges();
              if (canPop && context.mounted) Navigator.pop(context);
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: isLoading ? null : _saveNote,
            ),
          ],
        ),
        body:
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Hero(
                          tag: widget.heroTag,
                          child: Material(
                            color: Colors.transparent,
                            child: TextFormField(
                              controller: _titleController,
                              decoration: const InputDecoration(
                                labelText: 'Title',
                                border: OutlineInputBorder(),
                              ),
                              validator:
                                  (value) =>
                                      (value == null || value.isEmpty)
                                          ? 'Title is required'
                                          : null,
                            ),
                          ),
                        ),
                        SizedBox(height: verticalSpacing),
                        Expanded(
                          child: TextFormField(
                            controller: _descriptionController,
                            expands: true,
                            maxLines: null,
                            minLines: null,
                            textAlignVertical: TextAlignVertical.top,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                              alignLabelWithHint: true,
                              border: OutlineInputBorder(),
                            ),
                            validator:
                                (value) =>
                                    (value == null || value.isEmpty)
                                        ? 'Description is required'
                                        : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
      ),
    );
  }
}
