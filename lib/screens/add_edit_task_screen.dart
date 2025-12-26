import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../nlp_classifier.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/smart_suggestion_bar.dart';

class AddEditTaskScreen extends StatefulWidget {
  final Task? task;

  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  late NlpClassifier _nlpClassifier;
  bool _nlpInitialized = false;

  String _selectedCategory = 'Personal';
  String _selectedPriority = 'Normal';
  DateTime? _selectedDueDate;
  TimeOfDay? _selectedTime;

  String? _suggestedCategory;
  String? _suggestedPriority;
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _initNlp();
    
    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _descriptionController.text = widget.task!.description;
      _selectedCategory = widget.task!.category;
      _selectedPriority = widget.task!.priority;
      _selectedDueDate = widget.task!.dueDate;
      if (_selectedDueDate != null) {
        _selectedTime = TimeOfDay.fromDateTime(_selectedDueDate!);
      }
    }

    _titleController.addListener(_onTextChanged);
    _descriptionController.addListener(_onTextChanged);
  }

  Future<void> _initNlp() async {
    _nlpClassifier = NlpClassifier();
    await _nlpClassifier.init();
    setState(() {
      _nlpInitialized = true;
    });
  }

  void _onTextChanged() {
    if (!_nlpInitialized) return;
    
    final text = '${_titleController.text} ${_descriptionController.text}'.trim();
    if (text.isEmpty) {
      setState(() {
        _showSuggestions = false;
      });
      return;
    }

    final category = _nlpClassifier.predictCategory(text);
    final priority = _nlpClassifier.predictPriority(text);

    setState(() {
      _suggestedCategory = category;
      _suggestedPriority = priority;
      _showSuggestions = true;
    });
  }

  void _applySuggestions() {
    if (_suggestedCategory != null && _suggestedPriority != null) {
      setState(() {
        _selectedCategory = _suggestedCategory!;
        _selectedPriority = _suggestedPriority!;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Smart suggestions applied!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDueDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        if (_selectedDueDate != null) {
          _selectedDueDate = DateTime(
            _selectedDueDate!.year,
            _selectedDueDate!.month,
            _selectedDueDate!.day,
            picked.hour,
            picked.minute,
          );
        }
      });
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    final taskProvider = Provider.of<TaskProvider>(context, listen: false);

    final task = Task(
      id: widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      priority: _selectedPriority,
      dueDate: _selectedDueDate,
      createdAt: widget.task?.createdAt ?? DateTime.now(),
      isCompleted: widget.task?.isCompleted ?? false,
      completedAt: widget.task?.completedAt,
    );

    if (widget.task == null) {
      await taskProvider.addTask(task);
    } else {
      await taskProvider.updateTask(task);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    if (_nlpInitialized) {
      _nlpClassifier.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Task' : 'Add Task'),
        actions: [
          TextButton(
            onPressed: _saveTask,
            child: Text(
              'Save',
              style: TextStyle(
                color: AppTheme.primaryBlue,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title field
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                hintText: 'What do you need to do?',
                prefixIcon: Icon(Icons.title),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a task title';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Description field
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                hintText: 'Add more details...',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 24),

            // Smart suggestions bar
            if (_showSuggestions && _suggestedCategory != null && _suggestedPriority != null)
              SmartSuggestionBar(
                suggestedCategory: _suggestedCategory!,
                suggestedPriority: _suggestedPriority!,
                onApply: _applySuggestions,
                onCategoryTap: () => _showCategoryPicker(),
                onPriorityTap: () => _showPriorityPicker(),
              ),

            if (_showSuggestions) const SizedBox(height: 24),

            // Category selection
            _buildSectionTitle('Category'),
            const SizedBox(height: 12),
            _buildCategorySelector(),
            const SizedBox(height: 24),

            // Priority selection
            _buildSectionTitle('Priority'),
            const SizedBox(height: 12),
            _buildPrioritySelector(),
            const SizedBox(height: 24),

            // Due date & time
            _buildSectionTitle('Due Date & Time'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildDateTimeCard(
                    icon: Icons.calendar_today,
                    label: _selectedDueDate != null
                        ? DateFormat('MMM d, yyyy').format(_selectedDueDate!)
                        : 'Select Date',
                    onTap: _selectDate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDateTimeCard(
                    icon: Icons.access_time,
                    label: _selectedTime != null
                        ? _selectedTime!.format(context)
                        : 'Select Time',
                    onTap: _selectTime,
                  ),
                ),
              ],
            ),
            
            if (_selectedDueDate != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedDueDate = null;
                    _selectedTime = null;
                  });
                },
                icon: const Icon(Icons.clear),
                label: const Text('Clear Date & Time'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
          ),
    );
  }

  Widget _buildCategorySelector() {
    final categories = [
      'Work',
      'Personal',
      'Shopping',
      'Health',
      'School',
      'Home',
      'Other',
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((category) {
        final isSelected = _selectedCategory == category;
        final color = AppTheme.getCategoryColor(category);
        final icon = AppTheme.getCategoryIcon(category);

        return InkWell(
          onTap: () => setState(() => _selectedCategory = category),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? color.withOpacity(0.2) : color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? color : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  category,
                  style: TextStyle(
                    color: color,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPrioritySelector() {
    final priorities = ['Low', 'Normal', 'High', 'Urgent'];

    return Row(
      children: priorities.map((priority) {
        final isSelected = _selectedPriority == priority;
        final color = AppTheme.getPriorityColor(priority);
        final icon = AppTheme.getPriorityIcon(priority);

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              onTap: () => setState(() => _selectedPriority = priority),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: isSelected ? color.withOpacity(0.2) : color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? color : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(icon, color: color, size: 24),
                    const SizedBox(height: 4),
                    Text(
                      priority,
                      style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDateTimeCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.primaryBlue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.primaryBlue.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppTheme.primaryBlue),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCategoryPicker() {
    // This would open the category selector section
    // For now, it's already visible on the screen
  }

  void _showPriorityPicker() {
    // This would open the priority selector section
    // For now, it's already visible on the screen
  }
}

