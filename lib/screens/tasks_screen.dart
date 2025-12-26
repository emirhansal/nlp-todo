import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/task_item.dart';
import '../widgets/filter_bottom_sheet.dart';
import 'add_edit_task_screen.dart';

enum TaskFilter { all, today, thisWeek, byCategory }
enum TaskSort { dueDate, priority, recentlyAdded }

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  List<Task> _filteredTasks = [];
  
  TaskFilter _currentFilter = TaskFilter.all;
  TaskSort _currentSort = TaskSort.dueDate;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _applyFiltersAndSort();
  }

  void _applyFiltersAndSort() {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    List<Task> filtered = List.from(taskProvider.activeTasks);

    // Apply filters
    switch (_currentFilter) {
      case TaskFilter.today:
        filtered = filtered.where((task) => task.isDueToday).toList();
        break;
      case TaskFilter.thisWeek:
        filtered = filtered.where((task) => task.isDueThisWeek).toList();
        break;
      case TaskFilter.byCategory:
        if (_selectedCategory != null) {
          filtered = filtered
              .where((task) => task.category.toLowerCase() == _selectedCategory!.toLowerCase())
              .toList();
        }
        break;
      case TaskFilter.all:
        break;
    }

    // Apply sorting
    switch (_currentSort) {
      case TaskSort.dueDate:
        filtered.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
      case TaskSort.priority:
        final priorityOrder = {'urgent': 0, 'high': 1, 'normal': 2, 'low': 3};
        filtered.sort((a, b) {
          final aPriority = priorityOrder[a.priority.toLowerCase()] ?? 2;
          final bPriority = priorityOrder[b.priority.toLowerCase()] ?? 2;
          return aPriority.compareTo(bPriority);
        });
        break;
      case TaskSort.recentlyAdded:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    setState(() {
      _filteredTasks = filtered;
    });
  }

  Future<void> _toggleTaskCompletion(Task task) async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    await taskProvider.toggleTaskCompletion(task.id);
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Task completed!'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await taskProvider.toggleTaskCompletion(task.id);
          },
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _deleteTask(Task task) async {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    await taskProvider.deleteTask(task.id);
    
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Task deleted'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheet(
        currentFilter: _currentFilter,
        currentSort: _currentSort,
        selectedCategory: _selectedCategory,
        onFilterChanged: (filter, category) {
          setState(() {
            _currentFilter = filter;
            _selectedCategory = category;
            _applyFiltersAndSort();
          });
          Navigator.pop(context);
        },
        onSortChanged: (sort) {
          setState(() {
            _currentSort = sort;
            _applyFiltersAndSort();
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _navigateToAddTask() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditTaskScreen(),
      ),
    );
  }

  Future<void> _navigateToEditTask(Task task) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditTaskScreen(task: task),
      ),
    );
  }

  String _getFilterLabel() {
    switch (_currentFilter) {
      case TaskFilter.today:
        return 'Today';
      case TaskFilter.thisWeek:
        return 'This Week';
      case TaskFilter.byCategory:
        return _selectedCategory ?? 'Category';
      case TaskFilter.all:
        return 'All Tasks';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        // Update filtered tasks when provider changes
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _applyFiltersAndSort();
          }
        });

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Tasks'),
            actions: [
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: _showFilterBottomSheet,
                tooltip: 'Filter & Sort',
              ),
            ],
          ),
          body: taskProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : _buildBody(),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _navigateToAddTask,
            icon: const Icon(Icons.add),
            label: const Text('Add Task'),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    if (_filteredTasks.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        _buildFilterChip(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              final taskProvider = Provider.of<TaskProvider>(context, listen: false);
              await taskProvider.loadTasks();
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredTasks.length,
              itemBuilder: (context, index) {
                final task = _filteredTasks[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Slidable(
                    key: ValueKey(task.id),
                    endActionPane: ActionPane(
                      motion: const DrawerMotion(),
                      children: [
                        SlidableAction(
                          onPressed: (_) => _navigateToEditTask(task),
                          backgroundColor: AppTheme.primaryBlue,
                          foregroundColor: Colors.white,
                          icon: Icons.edit,
                          label: 'Edit',
                          borderRadius: BorderRadius.circular(12),
                        ),
                        SlidableAction(
                          onPressed: (_) => _deleteTask(task),
                          backgroundColor: AppTheme.errorRed,
                          foregroundColor: Colors.white,
                          icon: Icons.delete,
                          label: 'Delete',
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ],
                    ),
                    startActionPane: ActionPane(
                      motion: const DrawerMotion(),
                      children: [
                        SlidableAction(
                          onPressed: (_) => _toggleTaskCompletion(task),
                          backgroundColor: AppTheme.successGreen,
                          foregroundColor: Colors.white,
                          icon: Icons.check,
                          label: 'Complete',
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ],
                    ),
                    child: TaskItem(
                      task: task,
                      onTap: () => _navigateToEditTask(task),
                      onCheckboxChanged: (value) => _toggleTaskCompletion(task),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Chip(
            avatar: Icon(
              Icons.filter_alt,
              size: 18,
              color: AppTheme.primaryBlue,
            ),
            label: Text(_getFilterLabel()),
            onDeleted: _currentFilter != TaskFilter.all
                ? () {
                    setState(() {
                      _currentFilter = TaskFilter.all;
                      _selectedCategory = null;
                      _applyFiltersAndSort();
                    });
                  }
                : null,
          ),
          const SizedBox(width: 8),
          Text(
            '${_filteredTasks.length} ${_filteredTasks.length == 1 ? 'task' : 'tasks'}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt,
              size: 120,
              color: AppTheme.grey300,
            ),
            const SizedBox(height: 24),
            Text(
              'No tasks yet',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: AppTheme.grey400,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap the + button to add your first task',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.grey400,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

