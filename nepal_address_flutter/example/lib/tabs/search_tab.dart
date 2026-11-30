import 'package:flutter/material.dart';
import 'package:nepal_address_flutter/nepal_address_flutter.dart';

/// Tab 3: Search Tab demonstrating bilingual and fuzzy search using [NepalAddress.search].
class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _searchController = TextEditingController();
  List<SearchResult> _results = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    // Initial popular search to display immediate results
    _performSearch('Kathmandu');
    _searchController.text = 'Kathmandu';
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _performSearch(_searchController.text);
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
      });
      return;
    }

    final results = NepalAddress.search(query, limit: 30);
    setState(() {
      _results = results;
    });
  }

  Color _badgeColor(SearchLevel level) {
    switch (level) {
      case SearchLevel.province:
        return Colors.indigo.shade100;
      case SearchLevel.district:
        return Colors.teal.shade100;
      case SearchLevel.localLevel:
        return Colors.amber.shade100;
    }
  }

  Color _matchTypeColor(MatchType type) {
    switch (type) {
      case MatchType.exact:
        return Colors.green.shade100;
      case MatchType.prefix:
      case MatchType.wordPrefix:
        return Colors.blue.shade100;
      case MatchType.contains:
        return Colors.orange.shade100;
      case MatchType.fuzzy:
        return Colors.purple.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim();

    return Column(
      children: [
        // Search Input Card
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Search Nepal Address',
              hintText: 'e.g. Kathmandu, काठमाडौँ, Pokhra, Lalitpur...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),

        // Result Count Banner
        if (query.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Found ${_results.length} result${_results.length == 1 ? '' : 's'}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),

        // Results List
        Expanded(
          child: query.isEmpty
              ? const Center(
                  child: Text(
                    'Enter a search query in English, Nepali, or Romanized form.',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : _results.isEmpty
              ? Center(
                  child: Text(
                    'No results found for "$query".',
                    style: const TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  itemCount: _results.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final result = _results[index];
                    return Card(
                      elevation: 1.5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row: Level + Match Type + Score
                            Row(
                              children: [
                                Chip(
                                  label: Text(
                                    result.level.name.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  backgroundColor: _badgeColor(result.level),
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                const SizedBox(width: 6),
                                Chip(
                                  label: Text(
                                    'match: ${result.matchType.name}',
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                  backgroundColor: _matchTypeColor(
                                    result.matchType,
                                  ),
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                const Spacer(),
                                Text(
                                  'Score: ${result.score.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // English Full Path
                            Text(
                              result.fullPathEn,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Nepali Full Path
                            Text(
                              result.fullPathNp,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
