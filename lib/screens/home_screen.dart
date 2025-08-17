import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:notes_app/provider/theme_provider.dart';
import 'package:notes_app/screens/edit_note.dart';
import 'package:provider/provider.dart';
import '../provider/notes_provider.dart';
import '../models/note_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Notes'),
          actions: [
            Consumer<ThemeProvider>(
              builder:
                  (_, themeProvider, __) => Switch(
                    value: themeProvider.isDark,
                    onChanged: (_) => themeProvider.toggleTheme(),
                  ),
            ),
          ],
        ),
        body: Consumer<NoteProvider>(
          builder: (context, noteProvider, _) {
            if (noteProvider.isLoading && noteProvider.notes.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (noteProvider.notes.isEmpty) {
              return Center(
                child: Text(
                  'No notes yet.',
                  style: GoogleFonts.roboto(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }

            return ListView.separated(
              itemCount: noteProvider.notes.length,
              separatorBuilder:
                  (_, __) =>
                      Divider(color: Theme.of(context).dividerColor, height: 1),
              itemBuilder: (context, index) {
                final note = noteProvider.notes[index];
                final tag = 'note-title-${note.id ?? 'new-$index'}';

                return ListTile(
                  title: Hero(
                    tag: tag,
                    child: Material(
                      color: Colors.transparent,
                      child: Text(note.title, style: GoogleFonts.roboto()),
                    ),
                  ),
                  subtitle: Text(
                    note.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    note.timeStamp.toLocal().toString().split('.').first,
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => EditNoteScreen(note: note, heroTag: tag),
                      ),
                    );
                  },
                  onLongPress: () => _confirmDelete(context, note),
                );
              },
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.blue,
          onPressed: () {
            const tag = 'note-title-new';
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const EditNoteScreen(heroTag: tag),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Notes note) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => PopScope(
            canPop: true,
            onPopInvokedWithResult: (didPop, result) async {
              if (didPop) return;
            },
            child: AlertDialog(
              title: const Text("Delete Note?"),
              content: const Text("Are you sure you want to delete this note?"),
              actions: [
                TextButton(
                  child: const Text("Cancel"),
                  onPressed: () => Navigator.pop(context, false),
                ),
                TextButton(
                  child: const Text(
                    "Delete",
                    style: TextStyle(color: Colors.red),
                  ),
                  onPressed: () => Navigator.pop(context, true),
                ),
              ],
            ),
          ),
    );

    if (confirm == true && context.mounted) {
      await context.read<NoteProvider>().deleteNote(note.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Note deleted")));
      }
    }
  }
}
