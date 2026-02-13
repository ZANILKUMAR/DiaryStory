import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:drift/drift.dart' hide Column;
import 'dart:convert';
import 'package:diary_story/config/database.dart';
import 'package:diary_story/features/diary/presentation/providers/diary_provider.dart';
import 'package:diary_story/features/diary/data/models/mood_model.dart';
import 'package:diary_story/core/providers/app_providers.dart';

/// New/Edit diary entry screen with rich text editor and date picker
class NewEntryScreen extends ConsumerStatefulWidget {
  final DiaryEntry? existingEntry;

  const NewEntryScreen({Key? key, this.existingEntry}) : super(key: key);

  @override
  ConsumerState<NewEntryScreen> createState() => _NewEntryScreenState();
}

class _NewEntryScreenState extends ConsumerState<NewEntryScreen> {
  late final QuillController _contentController;
  final TextEditingController _titleController = TextEditingController();
  late Mood _selectedMood;
  late DateTime _selectedDate;
  List<String> _selectedTags = [];
  bool _isSaving = false;

  bool get _isEditing => widget.existingEntry != null;

  final List<String> _suggestedTags = [
    'Work',
    'Personal',
    'Health',
    'Family',
    'Friends',
    'Travel',
    'Goals',
    'Learning',
  ];

  @override
  void initState() {
    super.initState();
    _selectedMood = MoodPresets.all.first;
    _selectedDate = DateTime.now();

    if (_isEditing) {
      final entry = widget.existingEntry!;
      _titleController.text = entry.title;
      _selectedDate = entry.entryDateTime;

      // Restore mood from stored label
      _selectedMood = MoodPresets.getMoodByLabel(entry.mood);

      // Restore tags
      try {
        final decoded = jsonDecode(entry.tags);
        if (decoded is List) {
          _selectedTags = decoded.cast<String>();
        }
      } catch (_) {}

      // Restore content from Quill delta JSON
      try {
        final deltaJson = jsonDecode(entry.content);
        _contentController = QuillController(
          document: Document.fromJson(deltaJson),
          selection: const TextSelection.collapsed(offset: 0),
        );
      } catch (_) {
        _contentController = QuillController.basic();
      }
    } else {
      _contentController = QuillController.basic();
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          DateTime.now().hour,
          DateTime.now().minute,
        );
      });
    }
  }

  void _saveDiaryEntry() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final content = jsonEncode(_contentController.document.toDelta().toJson());

    if (_isEditing) {
      await _updateExistingEntry(content);
    } else {
      await _createNewEntry(content);
    }

    setState(() => _isSaving = false);
  }

  Future<void> _createNewEntry(String content) async {
    final entryData = DiaryEntryData(
      title: _titleController.text,
      content: content,
      dateTime: _selectedDate,
      mood: _selectedMood,
      tags: _selectedTags,
    );

    final result = await createDiaryEntry(ref, entryData);

    if (!mounted) return;

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entry saved successfully')),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save entry: ${result.errorMessage ?? "Unknown error"}'),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _updateExistingEntry(String content) async {
    final database = ref.read(appDatabaseProvider);

    final updated = DiaryEntriesCompanion(
      id: Value(widget.existingEntry!.id),
      title: Value(_titleController.text),
      content: Value(content),
      entryDateTime: Value(_selectedDate),
      mood: Value(_selectedMood.label),
      tags: Value(jsonEncode(_selectedTags)),
      updatedAt: Value(DateTime.now()),
    );

    final success = await database.updateDiaryEntry(updated);

    if (!mounted) return;

    if (success) {
      ref.invalidate(diaryEntriesProvider);
      ref.invalidate(diaryEntriesByDateProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entry updated successfully')),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update entry')),
      );
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Entry' : 'New Entry'),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _saveDiaryEntry,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title input
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'Entry Title',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            // Date & Time picker
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 20,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _formatDate(_selectedDate),
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Divider(),
            // Rich text editor toolbar
            QuillToolbar.simple(
              configurations: QuillSimpleToolbarConfigurations(
                controller: _contentController,
              ),
            ),
            const Divider(),
            // Rich text editor
            Container(
              padding: const EdgeInsets.all(16),
              height: 300,
              child: QuillEditor.basic(
                configurations: QuillEditorConfigurations(
                  controller: _contentController,
                ),
              ),
            ),
            const Divider(),
            // Mood selector
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How are you feeling?',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: MoodPresets.all.map((mood) {
                        final isSelected = mood.label == _selectedMood.label;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedMood = mood;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.primaryContainer
                                    : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                                border: isSelected
                                    ? Border.all(
                                        color: Theme.of(context).colorScheme.primary,
                                        width: 2,
                                      )
                                    : null,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    mood.emoji,
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    mood.label,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            // Tag selector
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tags',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: _suggestedTags.map((tag) {
                      final isSelected = _selectedTags.contains(tag);
                      return FilterChip(
                        label: Text(tag),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedTags.add(tag);
                            } else {
                              _selectedTags.remove(tag);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
