import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shoplite/core/theme/app_sizes.dart';
import 'package:shoplite/core/theme/app_spacing.dart';
import 'package:shoplite/features/products/domain/entities/category.dart';
import 'package:shoplite/features/products/presentation/providers/category_providers.dart';

/// Scrolling row of category chips, starting with "All".
class CategoryChips extends ConsumerStatefulWidget {
  const CategoryChips({super.key});

  @override
  ConsumerState<CategoryChips> createState() => _CategoryChipsState();
}

class _CategoryChipsState extends ConsumerState<CategoryChips> {
  // Sits on the selected chip, so we can scroll to it.
  final _selectedKey = GlobalKey();

  void _showSelectedChip() {
    // Wait for the next frame: the key moves to the new chip there.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chipContext = _selectedKey.currentContext;
      if (chipContext == null) return;
      // Only this row scrolls, not the whole page.
      Scrollable.of(chipContext).position.ensureVisible(
        chipContext.findRenderObject()!,
        alignment: 0.5,
        duration: const Duration(milliseconds: 300),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Until the categories load, or if they fail, only "All" shows.
    final categories = ref.watch(categoriesProvider).value ?? <Category>[];
    final selected = ref.watch(selectedCategoryProvider);
    ref.listen(selectedCategoryProvider, (_, _) => _showSelectedChip());

    Widget chip(String label, String? slug) => _CategoryChip(
      key: slug == selected ? _selectedKey : null,
      label: label,
      isSelected: slug == selected,
      onTap: () => ref.read(selectedCategoryProvider.notifier).select(slug),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          chip('All', null),
          for (final category in categories) chip(category.name, category.slug),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      // The chip draws its border inside the padding.
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg - AppSizes.borderWidth,
        vertical: AppSpacing.sm - AppSizes.borderWidth,
      ),
    );
  }
}
