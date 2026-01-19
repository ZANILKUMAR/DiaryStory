import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'dart:convert';
import 'package:diary_story/features/diary/presentation/providers/diary_provider.dart';
import 'package:diary_story/features/diary/data/models/mood_model.dart';

/// New diary entry screen with rich text editor
class NewEntryScreen extends ConsumerStatefulWidget {
  const NewEntryScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<NewEntryScreen> createState() => _NewEntryScreenState();
}

class _NewEntryScreenState extends ConsumerState<NewEntryScreen> {
  late final QuillController _contentController;
  final TextEditingController _titleController = TextEditingController();
  late Mood _selectedMood;
  List<String> _selectedTags = [];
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
    _contentController = QuillController.basic();
    _selectedMood = MoodPresets.all.first;
  }

  @override
  void dispose() {
    _contentController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _saveDiaryEntry() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    final content = jsonEncode(_contentController.document.toDelta().toJson());

    final entryData = DiaryEntryData(
      title: _titleController.text,
      content: content,
      dateTime: DateTime.now(),
      mood: _selectedMood,
      tags: _selectedTags,
    );

    // Save entry using function
    await createDiaryEntry(ref, entryData);

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Entry'),
        actions: [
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
