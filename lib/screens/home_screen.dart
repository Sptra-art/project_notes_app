import 'package:flutter/material.dart';
import 'add_note.dart';
import 'edit_note.dart';
import '../models/note.dart';
import '../services/note_service.dart';
import '../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NoteService noteService = NoteService();

  List<Note> notes = [];
  List<Note> filteredNotes = [];

  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    loadNotes();

    // 🔥 SEARCH FOCUS BEHAVIOR FIX
    searchFocusNode.addListener(() {
      if (searchFocusNode.hasFocus) {
        setState(() {
          filteredNotes = [];
        });
      } else {
        setState(() {
          searchQuery = "";
          searchController.clear();
          filteredNotes = List.from(notes);
        });
      }
    });
  }

  void loadNotes() {
    setState(() {
      notes = noteService.getNotes();
      filteredNotes = List.from(notes);
    });
  }

  void searchNotes(String query) {
    setState(() {
      searchQuery = query;

      if (query.isEmpty) {
        filteredNotes = [];
      } else {
        filteredNotes = notes.where((note) {
          return note.title.toLowerCase().contains(query.toLowerCase()) ||
              note.content.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  // ✨ HIGHLIGHT UPGRADE
  Widget highlightText(String text, String query) {
    if (query.isEmpty) {
      return Text(
        text,
        style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
      );
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();

    List<TextSpan> spans = [];
    int start = 0;

    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);

      if (index < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }

      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }

      spans.add(
        TextSpan(
          text: text.substring(index, index + query.length),
          style: TextStyle(
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? Colors.yellow.withOpacity(0.35)
                : Colors.yellow.withOpacity(0.75),
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
      );

      start = index + query.length;
    }

    return RichText(
      text: TextSpan(
        style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
        children: spans,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.grey[100],

      appBar: AppBar(
        title: const Text("Catatan Saya"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: isDark ? Colors.black : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black,
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
            onPressed: () {
              MyApp.of(context)?.toggleTheme();
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // 🔍 SEARCH BAR + CLEAR BUTTON
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              focusNode: searchFocusNode,
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchNotes(value);
                });
              },
              decoration: InputDecoration(
                hintText: "Cari catatan...",
                prefixIcon: const Icon(Icons.search),

                // ❌ CLEAR BUTTON
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() {
                            searchController.clear();
                            searchQuery = "";
                            filteredNotes = List.from(notes);
                            searchFocusNode.unfocus();
                          });
                        },
                      )
                    : null,

                filled: true,
                fillColor: isDark ? Colors.grey[900] : Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // 📋 LIST NOTES
          Expanded(
            child: filteredNotes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.note_alt_outlined,
                          size: 80,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Belum ada catatan",
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredNotes.length,
                    itemBuilder: (context, index) {
                      final note = filteredNotes[index];

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Dismissible(
                          key: Key(note.title + index.toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            color: Colors.red,
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          onDismissed: (direction) {
                            noteService.deleteNote(index);
                            loadNotes();
                          },
                          child: Card(
                            elevation: isDark ? 0 : 3,
                            color: isDark ? Colors.grey[900] : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),

                              title: highlightText(note.title, searchQuery),
                              subtitle: highlightText(
                                note.content,
                                searchQuery,
                              ),

                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => EditNoteScreen(
                                      title: note.title,
                                      content: note.content,
                                    ),
                                  ),
                                );

                                if (result != null) {
                                  noteService.updateNote(
                                    index,
                                    Note(
                                      title: result['title'],
                                      content: result['content'],
                                    ),
                                  );
                                  loadNotes();
                                }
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

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddNoteScreen()),
          );

          if (result != null) {
            noteService.addNote(
              Note(title: result['title'], content: result['content']),
            );

            loadNotes();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
