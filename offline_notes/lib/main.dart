import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const OfflineNotesApp());
}

// MODEL: Represents one note or task.
class Note {
  final String id;
  String title;
  String body;
  DateTime createdAt;
  bool isCompleted;
  bool isPinned;

  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isCompleted = false,
    this.isPinned = false,
  });

  // Converts a Note object into a Map for JSON storage.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'createdAt': createdAt.toIso8601String(),
      'isCompleted': isCompleted,
      'isPinned': isPinned,
    };
  }

  // Recreates a Note object from saved JSON data.
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      createdAt: DateTime.parse(json['createdAt']),
      isCompleted: json['isCompleted'] ?? false,
      isPinned: json['isPinned'] ?? false,
    );
  }
}

class OfflineNotesApp extends StatelessWidget {
  const OfflineNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Offline Notes',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const NotesHomePage(),
    );
  }
}

class NotesHomePage extends StatefulWidget {
  const NotesHomePage({super.key});

  @override
  State<NotesHomePage> createState() => _NotesHomePageState();
}

class _NotesHomePageState extends State<NotesHomePage> {
  static const String storageKey = 'offline_notes_data';

  final List<Note> notes = [];
  final TextEditingController searchController = TextEditingController();

  bool isLoading = true;
  String searchText = '';

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  // LOAD: Retrieves saved notes when the app opens.
  Future<void> loadNotes() async {
    final preferences = await SharedPreferences.getInstance();
    final savedData = preferences.getString(storageKey);

    if (savedData != null) {
      try {
        final List<dynamic> decodedData = jsonDecode(savedData);

        notes.clear();

        notes.addAll(
          decodedData.map(
            (item) => Note.fromJson(Map<String, dynamic>.from(item)),
          ),
        );
      } catch (error) {
        debugPrint('Could not load saved notes: $error');
      }
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // SAVE: Converts all notes to JSON and stores them locally.
  Future<void> saveNotes() async {
    final preferences = await SharedPreferences.getInstance();

    final encodedData = jsonEncode(notes.map((note) => note.toJson()).toList());

    await preferences.setString(storageKey, encodedData);
  }

  List<Note> get filteredNotes {
    final results = notes.where((note) {
      final query = searchText.toLowerCase();

      return note.title.toLowerCase().contains(query) ||
          note.body.toLowerCase().contains(query);
    }).toList();

    // Pinned notes appear before unpinned notes.
    results.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }

      return b.createdAt.compareTo(a.createdAt);
    });

    return results;
  }

  Future<void> openNoteForm({Note? note}) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => NoteFormPage(note: note)),
    );

    if (result == null) return;

    setState(() {
      final index = notes.indexWhere(
        (existingNote) => existingNote.id == result.id,
      );

      if (index == -1) {
        notes.add(result);
      } else {
        notes[index] = result;
      }
    });

    await saveNotes();
  }

  Future<void> toggleCompleted(Note note) async {
    setState(() {
      note.isCompleted = !note.isCompleted;
    });

    await saveNotes();
  }

  Future<void> togglePinned(Note note) async {
    setState(() {
      note.isPinned = !note.isPinned;
    });

    await saveNotes();
  }

  Future<void> deleteNote(Note note) async {
    final originalIndex = notes.indexOf(note);

    setState(() {
      notes.remove(note);
    });

    await saveNotes();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${note.title}" deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () async {
            setState(() {
              notes.insert(originalIndex.clamp(0, notes.length), note);
            });

            await saveNotes();
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Notes & Tasks'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openNoteForm(),
        icon: const Icon(Icons.add),
        label: const Text('New Note'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search notes and tasks...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();

                    setState(() {
                      searchText = '';
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredNotes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.note_alt_outlined,
                          size: 70,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          searchText.isEmpty
                              ? 'No notes yet.\nTap New Note to begin.'
                              : 'No matching notes found.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(
                      bottom: 90,
                      left: 12,
                      right: 12,
                    ),
                    itemCount: filteredNotes.length,
                    itemBuilder: (context, index) {
                      final note = filteredNotes[index];

                      return Dismissible(
                        key: ValueKey(note.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) {
                          deleteNote(note);
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            onTap: () => openNoteForm(note: note),
                            leading: Checkbox(
                              value: note.isCompleted,
                              onChanged: (_) {
                                toggleCompleted(note);
                              },
                            ),
                            title: Text(
                              note.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                decoration: note.isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            subtitle: Text(
                              '${note.body}\n'
                              '${note.createdAt.day}/'
                              '${note.createdAt.month}/'
                              '${note.createdAt.year}',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              tooltip: note.isPinned
                                  ? 'Unpin note'
                                  : 'Pin note',
                              icon: Icon(
                                note.isPinned
                                    ? Icons.push_pin
                                    : Icons.push_pin_outlined,
                                color: note.isPinned ? Colors.deepPurple : null,
                              ),
                              onPressed: () {
                                togglePinned(note);
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// FORM SCREEN: Used to create or edit a note.
class NoteFormPage extends StatefulWidget {
  final Note? note;

  const NoteFormPage({super.key, this.note});

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController titleController;
  late final TextEditingController bodyController;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.note?.title ?? '');

    bodyController = TextEditingController(text: widget.note?.body ?? '');
  }

  void saveNote() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final existingNote = widget.note;

    final note = Note(
      id: existingNote?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: titleController.text.trim(),
      body: bodyController.text.trim(),
      createdAt: existingNote?.createdAt ?? DateTime.now(),
      isCompleted: existingNote?.isCompleted ?? false,
      isPinned: existingNote?.isPinned ?? false,
    );

    Navigator.pop(context, note);
  }

  @override
  void dispose() {
    titleController.dispose();
    bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.note != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Note' : 'Create Note')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Note Title',
                  hintText: 'Enter a title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a note title';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: bodyController,
                minLines: 5,
                maxLines: 10,
                decoration: const InputDecoration(
                  labelText: 'Note Content',
                  hintText: 'Write your note or task details here...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter note content';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 25),
              FilledButton.icon(
                onPressed: saveNote,
                icon: const Icon(Icons.save),
                label: Text(isEditing ? 'Update Note' : 'Save Note'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
