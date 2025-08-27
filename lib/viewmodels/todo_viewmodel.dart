import 'package:flutter/foundation.dart';
import '../models/todo.dart';
import '../repositories/todo_repository.dart';

enum TodoFilter { all, pending, completed }

class TodoViewModel extends ChangeNotifier {

  final TodoRepositoryInterface _repository = TodoRepository();

  List<Todo> _todos = [];
  TodoFilter _currentFilter = TodoFilter.all;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Todo> get todos {
    switch (_currentFilter) {
      case TodoFilter.all:
        return _todos;
      case TodoFilter.pending:
        return _todos.where((todo) => !todo.isCompleted).toList();
      case TodoFilter.completed:
        return _todos.where((todo) => todo.isCompleted).toList();
    }
  }

  TodoFilter get currentFilter => _currentFilter;

  bool get isLoading => _isLoading;

  String? get error => _error;

  int get totalTodos => _todos.length;

  int get completedTodos => _todos.where((todo) => todo.isCompleted).length;

  int get pendingTodos => _todos.where((todo) => !todo.isCompleted).length;

  // Initialize and load todos
  TodoViewModel() {
    loadTodos();
  }

  Future<void> loadTodos() async {
    _setLoading(true);
    _clearError();

    try {
      _todos = await _repository.getAllTodos();
      _sortTodos();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load todos: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addTodo({
    required String title,
    String description = '',
    Priority priority = Priority.medium,
    DateTime? dueDate,
  }) async {
    if (title.trim().isEmpty) {
      _setError('Todo title cannot be empty');
      return;
    }

    _clearError();

    try {
      final todo = Todo(
        title: title.trim(),
        description: description.trim(),
        priority: priority,
        dueDate: dueDate,
      );

      await _repository.addTodo(todo);
      _todos.add(todo);
      _sortTodos();
      notifyListeners();
    } catch (e) {
      _setError('Failed to add todo: $e');
    }
  }

  Future<void> updateTodo(Todo todo) async {
    _clearError();

    try {
      await _repository.updateTodo(todo);
      final index = _todos.indexWhere((t) => t.id == todo.id);
      if (index != -1) {
        _todos[index] = todo;
        _sortTodos();
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to update todo: $e');
    }
  }

  Future<void> toggleTodoCompletion(String id) async {
    final todo = _todos.firstWhere((t) => t.id == id);
    final updatedTodo = todo.copyWith(isCompleted: !todo.isCompleted);
    await updateTodo(updatedTodo);
  }

  Future<void> deleteTodo(String id) async {
    _clearError();

    try {
      await _repository.deleteTodo(id);
      _todos.removeWhere((todo) => todo.id == id);
      notifyListeners();
    } catch (e) {
      _setError('Failed to delete todo: $e');
    }
  }

  void setFilter(TodoFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  void _sortTodos() {
    _todos.sort((a, b) {
      // First, sort by completion status (pending first)
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }

      // Then by priority (high first)
      final priorityComparison = b.priority.index.compareTo(a.priority.index);
      if (priorityComparison != 0) return priorityComparison;

      // Finally by creation date (newest first)
      return b.createdAt.compareTo(a.createdAt);
    });
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}
