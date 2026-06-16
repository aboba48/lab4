import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/note.dart';
import 'add_note_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final bool isDarkMode;

  const HomeScreen({
    Key? key,
    required this.onThemeToggle,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> notes = [];
  List<Note> filteredNotes = [];
  bool isLoading = true;
  String searchQuery = '';
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadNotes();
    searchController.addListener(_filterNotes);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  /// Завантаження нотаток з SharedPreferences
  Future<void> _loadNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = prefs.getStringList('notes') ?? [];

      setState(() {
        notes = notesJson
            .map((noteString) => Note.fromJson(json.decode(noteString)))
            .toList();
        _sortNotes();
        filteredNotes = List.from(notes);
        isLoading = false;
      });
    } catch (e) {
      _showErrorSnackBar('Помилка при завантаженні нотаток: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  /// Сортування нотаток: закріплені спереду, потім за датою
  void _sortNotes() {
    notes.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }

  /// Пошук нотаток
  void _filterNotes() {
    setState(() {
      searchQuery = searchController.text.toLowerCase();
      if (searchQuery.isEmpty) {
        filteredNotes = List.from(notes);
      } else {
        filteredNotes = notes
            .where((note) =>
                note.title.toLowerCase().contains(searchQuery) ||
                note.content.toLowerCase().contains(searchQuery))
            .toList();
      }
    });
  }

  /// Додавання нової нотатки
  Future<void> _addNote(Note newNote) async {
    setState(() {
      notes.add(newNote);
      _sortNotes();
      _filterNotes();
    });
    await _saveToStorage();
  }

  /// Видалення нотатки за індексом
  Future<void> _deleteNote(int index) async {
    if (index >= 0 && index < notes.length) {
      final noteToDelete = notes[index];
      setState(() {
        notes.removeAt(index);
        _filterNotes();
      });
      await _saveToStorage();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Нотатка видалена'),
            duration: const Duration(seconds: 2),
            action: SnackBarAction(
              label: 'Скасувати',
              onPressed: () async {
                setState(() {
                  notes.add(noteToDelete);
                  _sortNotes();
                  _filterNotes();
                });
                await _saveToStorage();
              },
            ),
          ),
        );
      }
    }
  }

  /// Редагування нотатки
  Future<void> _editNote(int index, Note updatedNote) async {
    if (index >= 0 && index < notes.length) {
      setState(() {
        notes[index] = updatedNote;
        _sortNotes();
        _filterNotes();
      });
      await _saveToStorage();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Нотатка оновлена'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  /// Закріплення/відкріплення нотатки
  Future<void> _togglePin(int index) async {
    if (index >= 0 && index < notes.length) {
      setState(() {
        notes[index] = notes[index].copyWith(isPinned: !notes[index].isPinned);
        _sortNotes();
        _filterNotes();
      });
      await _saveToStorage();

      if (mounted) {
        final message = notes[index].isPinned ? 'Нотатка закріплена' : 'Нотатка відкріплена';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    }
  }

  /// Синхронізація зі сховищем
  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = notes
          .map((note) => json.encode(note.toJson()))
          .toList();
      await prefs.setStringList('notes', notesJson);
    } catch (e) {
      _showErrorSnackBar('Помилка при збереженні: $e');
    }
  }

  /// Показ повідомлення про помилку
  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Отримання кольорів на основі теми
  Color _getCardBackgroundColor(bool isPinned) {
    if (widget.isDarkMode) {
      return isPinned ? const Color(0xFF424242) : const Color(0xFF2C2C2C);
    } else {
      return isPinned ? Colors.amber[50]! : Colors.blue[50]!;
    }
  }

  Color _getCardGradientColor1(bool isPinned) {
    if (widget.isDarkMode) {
      return isPinned ? const Color(0xFF4A4A4A) : const Color(0xFF333333);
    } else {
      return isPinned ? Colors.amber[50]! : Colors.blue[50]!;
    }
  }

  Color _getCardGradientColor2(bool isPinned) {
    if (widget.isDarkMode) {
      return isPinned ? const Color(0xFF555555) : const Color(0xFF3E3E3E);
    } else {
      return isPinned ? Colors.amber[100]! : Colors.blue[100]!;
    }
  }

  Color _getTextColor() {
    return widget.isDarkMode ? Colors.grey[200]! : Colors.black87;
  }

  Color _getSubTextColor() {
    return widget.isDarkMode ? Colors.grey[400]! : Colors.black54;
  }

  Color _getDateColor() {
    return widget.isDarkMode ? Colors.grey[500]! : Colors.grey[600]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мої Нотатки'),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onThemeToggle,
            tooltip: 'Перемикати тему',
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(
              children: [
                /// Поле пошуку
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: 'Пошук нотаток...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                searchController.clear();
                                _filterNotes();
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                /// Список нотаток
                Expanded(
                  child: filteredNotes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                searchQuery.isNotEmpty
                                    ? Icons.search_off
                                    : Icons.note_outlined,
                                size: 80,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                searchQuery.isNotEmpty
                                    ? 'Нотаток не знайдено'
                                    : 'Нотаток немає',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                searchQuery.isNotEmpty
                                    ? 'Спробуйте змінити пошук'
                                    : 'Натисніть кнопку + щоб додати нотатку',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredNotes.length,
                          itemBuilder: (context, index) {
                            final note = filteredNotes[index];
                            final noteIndex = notes.indexOf(note);
                            return _buildNoteCard(note, noteIndex);
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddNoteScreen(),
            ),
          );

          if (result != null && result is Note) {
            await _addNote(result);
          }
        },
        tooltip: 'Додати нотатку',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Побудова карточки нотатки
  Widget _buildNoteCard(Note note, int index) {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddNoteScreen(noteToEdit: note),
          ),
        );

        if (result != null && result is Note) {
          await _editNote(index, result);
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 2,
        color: _getCardBackgroundColor(note.isPinned),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              colors: [
                _getCardGradientColor1(note.isPinned),
                _getCardGradientColor2(note.isPinned),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        if (note.isPinned)
                          Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Icon(
                              Icons.push_pin,
                              color: widget.isDarkMode
                                  ? Colors.amber[300]
                                  : Colors.amber[700],
                              size: 20,
                            ),
                          ),
                        Expanded(
                          child: Text(
                            note.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _getTextColor(),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: Row(
                          children: [
                            Icon(
                              note.isPinned
                                  ? Icons.push_pin_outlined
                                  : Icons.push_pin,
                              color: widget.isDarkMode
                                  ? Colors.amber[300]
                                  : Colors.amber[700],
                            ),
                            const SizedBox(width: 8),
                            Text(note.isPinned ? 'Відкріпити' : 'Закріпити'),
                          ],
                        ),
                        onTap: () {
                          _togglePin(index);
                        },
                      ),
                      PopupMenuItem(
                        child: const Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Видалити'),
                          ],
                        ),
                        onTap: () {
                          _showDeleteConfirmation(index);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                note.content,
                style: TextStyle(
                  fontSize: 14,
                  color: _getSubTextColor(),
                  height: 1.5,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Text(
                note.formattedDate,
                style: TextStyle(
                  fontSize: 12,
                  color: _getDateColor(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Підтвердження видалення
  void _showDeleteConfirmation(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Видалити нотатку?'),
        content: const Text('Цю дію не можна скасувати.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteNote(index);
            },
            child: const Text(
              'Видалити',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}