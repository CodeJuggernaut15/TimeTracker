import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../utils/categories.dart';

/// Create or edit a task: name + focus duration.
class TaskFormScreen extends StatefulWidget {
  final Task? task;

  const TaskFormScreen({super.key, this.task});

  bool get isEditing => task != null;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  static const List<int> _presets = [15, 25, 45, 60];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _duration;
  bool _isSpecial = false;
  late final TextEditingController _rewardController;
  String _selectedCategory = 'General';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.task?.name ?? '');
    _duration = widget.task?.durationMinutes ?? 25;
    _isSpecial = widget.task?.isSpecial ?? false;
    _rewardController = TextEditingController(text: widget.task?.rewardText ?? '');
    _selectedCategory = widget.task?.category ?? 'General';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rewardController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<TaskProvider>();
    if (widget.isEditing) {
      await provider.updateTask(
        widget.task!,
        _nameController.text,
        _duration,
        isSpecial: _isSpecial,
        rewardText: _isSpecial ? _rewardController.text : '',
        category: _selectedCategory,
      );
    } else {
      await provider.addTask(
        _nameController.text,
        _duration,
        isSpecial: _isSpecial,
        rewardText: _isSpecial ? _rewardController.text : '',
        category: _selectedCategory,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit task' : 'New task'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('What are you working on?',
                    style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _nameController,
                  autofocus: !widget.isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Read 10 pages',
                  ),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty)
                          ? 'Give your task a name'
                          : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                _categorySelector(),
                const SizedBox(height: AppSpacing.lg),
                const Text('Focus duration',
                    style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final preset in _presets)
                      _durationChip(preset),
                    if (!_presets.contains(_duration)) _durationChip(_duration),
                  ],
                ),
                 const SizedBox(height: AppSpacing.md),
                _customDurationSlider(),
                const SizedBox(height: AppSpacing.lg),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mark as Special Task',
                      style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  subtitle: const Text('Unlocks a custom reward upon completion',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  value: _isSpecial,
                  activeColor: AppColors.primary,
                  onChanged: (val) => setState(() => _isSpecial = val),
                ),
                if (_isSpecial) ...[
                  const SizedBox(height: AppSpacing.sm),
                  TextFormField(
                    controller: _rewardController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Custom Reward',
                      hintText: 'e.g. Eat chocolate, Watch TV for 30m',
                    ),
                    validator: (value) =>
                        (_isSpecial && (value == null || value.trim().isEmpty))
                            ? 'Please describe the custom reward'
                            : null,
                  ),
                ],
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _save,
                    child: Text(widget.isEditing ? 'Save changes' : 'Add task'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _durationChip(int minutes) {
    final selected = _duration == minutes;
    return ChoiceChip(
      label: Text('$minutes min'),
      selected: selected,
      onSelected: (_) => setState(() => _duration = minutes),
      backgroundColor: AppColors.surfaceHigh,
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _customDurationSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Custom: $_duration min',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
        Slider(
          value: _duration.toDouble().clamp(5, 120),
          min: 5,
          max: 120,
          divisions: 23,
          activeColor: AppColors.primary,
          label: '$_duration min',
          onChanged: (value) => setState(() => _duration = value.round()),
        ),
      ],
    );
  }

  Widget _categorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Category', style: TextStyle(color: AppColors.textMuted)),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: appCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final cat = appCategories[index];
              final isSelected = _selectedCategory == cat.name;

              return ChoiceChip(
                avatar: Icon(cat.icon, color: isSelected ? Colors.white : cat.color, size: 16),
                label: Text(cat.name),
                selected: isSelected,
                onSelected: (_) => setState(() => _selectedCategory = cat.name),
                backgroundColor: AppColors.surfaceHigh,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
