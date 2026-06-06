import 'package:hive/hive.dart';
import '../models/note.dart';

class NoteService {
  final Box<Note> noteBox = Hive.box<Note>('notes');

  List<Note> getNotes() {
    return noteBox.values.toList();
  }

  void addNote(Note note) {
    noteBox.add(note);
  }

  void updateNote(int index, Note note) {
    noteBox.putAt(index, note);
  }

  void deleteNote(int index) {
    noteBox.deleteAt(index);
  }
}
