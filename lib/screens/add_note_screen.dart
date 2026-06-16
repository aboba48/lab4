import 'package:flutter/material.dart';
import '../models/note.dart';

class AddNoteScreen extends StatefulWidget {
  final Note? noteToEdit;

  const AddNoteScreen({Key? key, this.noteToEdit}) : super(key: key);

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  late TextEditingController titleController;
  late TextEditingController contentController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(
      text: widget.noteToEdit?.title ?? '',
    );
    contentController = TextEditingController(
      text: widget.noteToEdit?.content ?? '',
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  /// Валідація введення
  String? _validateInput(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Введіть текст';
    }
    return null;
  }

  /// Збереження нотатки
  void _saveNote() {
    if (_formKey.currentState!.validate()) {
      final newNote = Note(
        title: titleController.text.trim(),
        content: contentController.text.trim(),
        createdAt: widget.noteToEdit?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        isPinned: widget.noteToEdit?.isPinned ?? false,
      );

      Navigator.pop(context, newNote);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.noteToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редагувати нотатку' : 'Нова нотатка'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                /// Поле для введення назви
                TextFormField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Назва нотатки',
                    hintText: 'Введіть назву',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.title),
                  ),
                  validator: _validateInput,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 20),

                /// Поле для введення змісту
                TextFormField(
                  controller: contentController,
                  decoration: InputDecoration(
                    labelText: 'Вміст нотатки',
                    hintText: 'Введіть текст нотатки',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.description),
                    alignLabelWithHint: true,
                  ),
                  validator: _validateInput,
                  maxLines: 10,
                  minLines: 5,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),

                /// Кнопка збереження
                ElevatedButton(
                  onPressed: _saveNote,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Зберегти',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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