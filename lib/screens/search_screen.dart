import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../providers/app_providers.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/work_card.dart';
import 'work_detail_screen.dart';

/// Qidiruv ekrani: Barchasi / Rasmiy kutubxona / Ijodkorlar tablari va jonli filtrlar.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _queryController = TextEditingController();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(searchFilterProvider);
    final worksState = ref.watch(worksProvider);
    final results = ref.watch(filteredWorksProvider);
    final colors = Theme.of(context).colorScheme;

    if (_queryController.text != filter.query) {
      _queryController.value = TextEditingValue(
        text: filter.query,
        selection: TextSelection.collapsed(offset: filter.query.length),
      );
    }

    final categories = [AppConstants.allCategory, ...AppConstants.categories];
    const sourceOptions = [
      AppConstants.filterAllSources,
      AppConstants.filterOfficial,
      AppConstants.filterCommunity,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Qidiruv'),
        actions: [
          if (filter.query.isNotEmpty ||
              filter.category != AppConstants.allCategory ||
              filter.contentType != 'Barchasi' ||
              filter.sourceFilter != AppConstants.filterAllSources)
            TextButton(
              onPressed: () {
                _queryController.clear();
                ref.read(searchFilterProvider.notifier).clearFilters();
              },
              child: const Text('Tozalash'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Manba tablari: Barchasi / Rasmiy kutubxona / Ijodkorlar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: sourceOptions.map((option) {
                  final selected = filter.sourceFilter == option;
                  final label = option == AppConstants.filterOfficial
                      ? 'Rasmiy'
                      : option;
                  return Expanded(
                    child: Material(
                      color: selected ? colors.surface : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => ref
                            .read(searchFilterProvider.notifier)
                            .setSourceFilter(option),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _queryController,
              onChanged: (value) =>
                  ref.read(searchFilterProvider.notifier).setQuery(value),
              decoration: InputDecoration(
                hintText: "Asar, muallif yoki teg bo'yicha qidirish...",
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: filter.query.isNotEmpty
                    ? IconButton(
                        tooltip: 'Tozalash',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _queryController.clear();
                          ref.read(searchFilterProvider.notifier).setQuery('');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Kategoriya filter chiplari
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                final selected = filter.category == category;
                return FilterChip(
                  label: Text(category),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => ref
                      .read(searchFilterProvider.notifier)
                      .setCategory(category),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Natijalar soni va tur filtri
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${results.length} ta asar topildi',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: filter.contentType,
                    isDense: true,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                        ),
                    items: ['Barchasi', ...AppConstants.contentTypes]
                        .map(
                          (type) => DropdownMenuItem(
                            value: type,
                            child: Text(type == 'Barchasi' ? 'Barcha turlar' : type),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        ref
                            .read(searchFilterProvider.notifier)
                            .setContentType(value);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),

          // Ro'yxat
          Expanded(
            child: worksState.isLoading && worksState.items.isEmpty
                ? ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    itemCount: 4,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, _) => const ShimmerBox(height: 126, borderRadius: 18),
                  )
                : worksState.error != null && worksState.items.isEmpty
                    ? EmptyStateView(
                        icon: Icons.wifi_off_rounded,
                        title: "Qidiruv natijalarini yuklab bo'lmadi",
                        subtitle:
                            "Internet aloqasini tekshirib, qayta urinib ko'ring.",
                        actionLabel: 'Qayta urinish',
                        onAction: () => ref.read(worksProvider.notifier).refresh(),
                      )
                    : results.isEmpty
                        ? EmptyStateView(
                            icon: Icons.search_off_rounded,
                            title: 'Hech narsa topilmadi',
                            subtitle:
                                "Boshqa kalit so'z yoki kategoriya tanlab qayta qidirib ko'ring.",
                            actionLabel: 'Filtrlarni tozalash',
                            onAction: () {
                              _queryController.clear();
                              ref
                                  .read(searchFilterProvider.notifier)
                                  .clearFilters();
                            },
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                            itemCount: results.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final work = results[index];
                              return WorkListTileCard(
                                work: work,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        WorkDetailScreen(workId: work.id),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
