import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/todo_viewmodel.dart';

class FilterChips extends StatelessWidget {
  const FilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TodoViewModel>(
      builder: (context, viewModel, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _buildFilterChip(
                context,
                'All',
                TodoFilter.all,
                viewModel.currentFilter == TodoFilter.all,
                viewModel,
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                context,
                'Pending',
                TodoFilter.pending,
                viewModel.currentFilter == TodoFilter.pending,
                viewModel,
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                context,
                'Completed',
                TodoFilter.completed,
                viewModel.currentFilter == TodoFilter.completed,
                viewModel,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    TodoFilter filter,
    bool isSelected,
    TodoViewModel viewModel,
  ) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => viewModel.setFilter(filter),
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      checkmarkColor: Theme.of(context).colorScheme.onPrimaryContainer,
    );
  }
}
