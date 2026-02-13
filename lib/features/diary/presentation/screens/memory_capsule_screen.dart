import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:diary_story/features/diary/presentation/providers/diary_provider.dart';
import 'package:diary_story/core/providers/app_providers.dart';
import 'package:diary_story/config/database.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

/// Memory capsule screen for writing future letters
class MemoryCapsuleScreen extends ConsumerStatefulWidget {
  const MemoryCapsuleScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MemoryCapsuleScreen> createState() => _MemoryCapsuleScreenState();
}

class _MemoryCapsuleScreenState extends ConsumerState<MemoryCapsuleScreen> {
  @override
  Widget build(BuildContext context) {
    final capsules = ref.watch(memoryCapsuleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory Capsule'),
        elevation: 0,
      ),
      body: capsules.when(
        data: (capsuleList) {
          if (capsuleList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('📬', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text(
                    'No memory capsules yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Write a letter to your future self',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: capsuleList.length,
            itemBuilder: (context, index) {
              final capsule = capsuleList[index];
              final daysUntilOpened = capsule.openDate.difference(DateTime.now()).inDays;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  capsule.title,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Opens ${DateFormat('MMM dd, yyyy').format(capsule.openDate)}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Colors.grey.shade600,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: capsule.isOpened
                                  ? Colors.green.shade100
                                  : Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              capsule.isOpened
                                  ? 'Opened'
                                  : 'In $daysUntilOpened days',
                              style: TextStyle(
                                color: capsule.isOpened ? Colors.green : Colors.blue,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (!capsule.isOpened)
                        Padding(
                          padding: const EdgeInsets.only(top: 12.0),
                          child: Text(
                            '🔐 This capsule is locked until ${DateFormat('MMM dd').format(capsule.openDate)}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.amber.shade700,
                            ),
                          ),
                        ),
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
          child: Text('Error loading memory capsules: $err'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showNewCapsuleDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showNewCapsuleDialog(BuildContext context) {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 30));

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Create Memory Capsule'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    hintText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(
                    hintText: 'Write your message to your future self',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (date != null) {
                      setState(() {
                        selectedDate = date;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('MMM dd, yyyy').format(selectedDate),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: titleController.text.isEmpty
                  ? null
                  : () async {
                      // Save memory capsule to database
                      try {
                        final database = ref.read(appDatabaseProvider);
                        await database.insertMemoryCapsule(
                          MemoryCapsulesCompanion(
                            id: Value(const Uuid().v4()),
                            title: Value(titleController.text),
                            content: Value(contentController.text),
                            writeDate: Value(DateTime.now()),
                            openDate: Value(selectedDate),
                            isOpened: const Value(false),
                            createdAt: Value(DateTime.now()),
                          ),
                        );
                        ref.invalidate(memoryCapsuleProvider);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Memory capsule created!')),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to create: $e')),
                          );
                        }
                      }
                    },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}
