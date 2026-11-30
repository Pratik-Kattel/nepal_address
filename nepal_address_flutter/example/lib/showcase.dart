/// Multi-tab showcase app demonstrating various widgets, search, and dataset info.
///
/// Run this showcase:
///   flutter run -t lib/showcase.dart
library;

import 'package:flutter/material.dart';

import 'tabs/data_info_tab.dart';
import 'tabs/dropdowns_tab.dart';
import 'tabs/form_tab.dart';
import 'tabs/search_tab.dart';

void main() {
  runApp(const NepalAddressShowcaseApp());
}

class NepalAddressShowcaseApp extends StatelessWidget {
  const NepalAddressShowcaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nepal Address Showcase',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const ShowcaseHomePage(),
    );
  }
}

class ShowcaseHomePage extends StatelessWidget {
  const ShowcaseHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Nepal Address Showcase'),
          bottom: const TabBar(
            isScrollable: false,
            tabs: [
              Tab(icon: Icon(Icons.edit_note), text: 'Address Form'),
              Tab(icon: Icon(Icons.arrow_drop_down_circle), text: 'Dropdowns'),
              Tab(icon: Icon(Icons.search), text: 'Search'),
              Tab(icon: Icon(Icons.info), text: 'Data Info'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [FormTab(), DropdownsTab(), SearchTab(), DataInfoTab()],
        ),
      ),
    );
  }
}
