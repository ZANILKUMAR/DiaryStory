import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diary_story/features/diary/presentation/providers/diary_provider.dart';
import 'package:diary_story/core/providers/app_providers.dart';
import 'package:diary_story/config/database.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:uuid/uuid.dart';
import 'dart:convert';

/// Gratitude journal screen
class GratitudeScreen extends ConsumerStatefulWidget {
  const GratitudeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<GratitudeScreen> createState() => _GratitudeScreenState();
}

class _GratitudeScreenState extends ConsumerState<GratitudeScreen> {
  @override
  Widget build(BuildContext context) {
    final gratitudeEntries = ref.watch(gratitudeEntriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gratitude Journal'),
        elevation: 0,
      ),
      body: gratitudeEntries.when(
        data: (entries) {
          if (entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🙏', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text(
                    'No gratitude entries yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start by adding things you\'re grateful for',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final gratitudes = jsonDecode(entry.gratitudes) as List;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Grateful For',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      ...gratitudes.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            children: [
                              const Text('✓ ', style: TextStyle(fontSize: 18, color: Colors.green)),
                              Expanded(
                                child: Text(
                                  item as String,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator.adaptive(),
        ),
        error: (err, stack) => Center(
          child: Text('Error loading gratitude entries: $err'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddGratitudeDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddGratitudeDialog(BuildContext context) {
    final controller = TextEditingController();
    final gratitudes = <String>[];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Gratitude Entry'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: 'What are you grateful for?',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              if (gratitudes.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: gratitudes.map((g) {
                    return Chip(
                      label: Text(g),
                      onDeleted: () {
                        setState(() {
                          gratitudes.remove(g);
                        });
                      },
                    );
                  }).toList(),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  setState(() {
                    gratitudes.add(controller.text);
                    controller.clear();
                  });
                }
              },
              child: const Text('Add'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: gratitudes.isEmpty
                  ? null
                  : () async {
                      // Save gratitude entry to database
                      try {
                        final database = ref.read(appDatabaseProvider);
                        await database.insertGratitudeEntry(
                          GratitudeEntriesCompanion(
                            id: Value(const Uuid().v4()),
                            date: Value(DateTime.now()),
                            gratitudes: Value(jsonEncode(gratitudes)),
                            createdAt: Value(DateTime.now()),
                          ),
                        );
                        ref.invalidate(gratitudeEntriesProvider);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Gratitude entry saved!')),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to save: $e')),
                          );
                        }
                      }
                    },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
