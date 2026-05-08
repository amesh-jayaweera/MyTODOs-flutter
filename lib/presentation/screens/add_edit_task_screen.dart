import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/models/priority.dart';
import '../viewmodels/add_edit_task_view_model.dart';

class AddEditTaskScreen extends StatefulWidget {
  const AddEditTaskScreen({super.key, required this.onNavigateBack});

  final VoidCallback onNavigateBack;

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _dueController;

  var _hydrated = false;

  static String _isoLocal(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  @override
  void initState() {
    super.initState();
    final vm = context.read<AddEditTaskViewModel>();
    _titleController = TextEditingController(text: vm.title);
    _descriptionController = TextEditingController(text: vm.description);
    _dueController = TextEditingController(text: vm.dueDateInput);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _dueController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate(AddEditTaskViewModel vm) async {
    var selected = DateTime.now();
    final raw = vm.dueDateInput.trim();
    if (raw.isNotEmpty) {
      final parts = raw.split('-');
      if (parts.length == 3) {
        final y = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final d = int.tryParse(parts[2]);
        if (y != null && m != null && d != null) {
          selected = DateTime(y, m, d);
        }
      }
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        var local = selected;
        return StatefulBuilder(
          builder: (context, setLocal) {
            return AlertDialog(
              title: const Text('Due date'),
              content: SizedBox(
                width: double.maxFinite,
                child: CalendarDatePicker(
                  initialDate: local,
                  firstDate: DateTime(1970),
                  lastDate: DateTime(2100),
                  onDateChanged: (value) => setLocal(() => local = value),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    vm.updateDueDate('');
                    _dueController.text = '';
                    Navigator.pop(ctx);
                  },
                  child: const Text('Clear'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    final iso = _isoLocal(local);
                    vm.updateDueDate(iso);
                    _dueController.text = iso;
                    Navigator.pop(ctx);
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AddEditTaskViewModel>();
    final textTheme = Theme.of(context).textTheme;

    if (!_hydrated) {
      if (vm.taskId == null) {
        _hydrated = true;
      } else if (!vm.isLoading) {
        _titleController.text = vm.title;
        _descriptionController.text = vm.description;
        _dueController.text = vm.dueDateInput;
        _hydrated = true;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(vm.taskId != null ? 'Edit Task' : 'Add Task'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'nav_back_button',
          onPressed: widget.onNavigateBack,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            tooltip: 'save_task_button',
            onPressed: () async {
              vm.updateTitle(_titleController.text);
              vm.updateDescription(_descriptionController.text);
              vm.updateDueDate(_dueController.text);
              await vm.saveTask();
              if (!context.mounted) return;
              if (vm.isSaved) {
                widget.onNavigateBack();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              onChanged: vm.updateTitle,
              decoration: InputDecoration(
                labelText: 'Title',
                errorText: vm.titleError,
                border: const OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              onChanged: vm.updateDescription,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _dueController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Due date',
                errorText: vm.dueDateError,
                border: const OutlineInputBorder(),
                suffixIcon: TextButton(
                  onPressed: () => _pickDueDate(vm),
                  child: const Text('Pick'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Priority>(
                  value: vm.priority,
                  isExpanded: true,
                  items: Priority.values
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text(p.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) vm.updatePriority(value);
                  },
                ),
              ),
            ),
            if (vm.taskId != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text('Completed', style: textTheme.bodyLarge)),
                  Switch(
                    value: vm.completed,
                    onChanged: vm.updateCompleted,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
