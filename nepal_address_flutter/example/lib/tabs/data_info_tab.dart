import 'package:flutter/material.dart';
import 'package:nepal_address_flutter/nepal_address_flutter.dart';

/// Tab 4: Data Info Tab displaying dataset provenance, totals, and verification metrics.
class DataInfoTab extends StatelessWidget {
  const DataInfoTab({super.key});

  @override
  Widget build(BuildContext context) {
    final info = NepalAddress.dataInfo;
    final provincesCount = NepalAddress.provinces.length;
    final districtsCount = NepalAddress.districts.length;
    final localLevelsCount = NepalAddress.localLevels.length;
    final wardsCount = NepalAddress.wards.length;

    // Type counts
    final metroCount = NepalAddress.localLevels
        .where((l) => l.type == LocalLevelType.metropolitanCity)
        .length;
    final subMetroCount = NepalAddress.localLevels
        .where((l) => l.type == LocalLevelType.subMetropolitanCity)
        .length;
    final muniCount = NepalAddress.localLevels
        .where((l) => l.type == LocalLevelType.municipality)
        .length;
    final ruralCount = NepalAddress.localLevels
        .where((l) => l.type == LocalLevelType.ruralMunicipality)
        .length;

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // 1. Dataset Overview & Counts
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.analytics_outlined, color: Colors.blue),
                    SizedBox(width: 8),
                    Text(
                      'Dataset Counts',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                _buildStatRow('Provinces', '$provincesCount'),
                _buildStatRow('Districts', '$districtsCount'),
                _buildStatRow('Local Levels (Palikas)', '$localLevelsCount'),
                _buildStatRow('Wards', '$wardsCount'),
                const SizedBox(height: 12),
                const Text(
                  'Local Level Classifications:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 12.0),
                  child: Column(
                    children: [
                      _buildStatRow(
                        'Metropolitan Cities (महानगरपालिका)',
                        '$metroCount',
                      ),
                      _buildStatRow(
                        'Sub-Metropolitan Cities (उपमहानगरपालिका)',
                        '$subMetroCount',
                      ),
                      _buildStatRow('Municipalities (नगरपालिका)', '$muniCount'),
                      _buildStatRow(
                        'Rural Municipalities (गाउँपालिका)',
                        '$ruralCount',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 2. Verification Counts
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.verified_outlined, color: Colors.green),
                    SizedBox(width: 8),
                    Text(
                      'Verification Counts',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                _buildStatRow(
                  'Total Local Levels Verified',
                  '${info.verification.totalLocalLevels}',
                ),
                _buildStatRow(
                  'Unverified Conflicts',
                  '${info.verification.unverifiedConflicts}',
                ),
                _buildStatRow(
                  'Pending Matches',
                  '${info.verification.pendingMatches}',
                ),
                _buildStatRow('Held Items', '${info.verification.holdItems}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 3. Metadata & Release Info
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.purple),
                    SizedBox(width: 8),
                    Text(
                      'Metadata & Upstream Sources',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                _buildStatRow('Release Date', info.releaseDate),
                _buildStatRow('Last Reviewed', info.lastReviewed),
                _buildStatRow('Generated At', info.generatedAt),
                const SizedBox(height: 12),
                const Text(
                  'Upstream Datasets:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                for (final src in info.sources)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8.0),
                    padding: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          src.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'URL: ${src.url}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade800,
                          ),
                        ),
                        Text(
                          'License: ${src.license} | Retrieved: ${src.downloadDate}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        if (src.contents.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            src.contents,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
