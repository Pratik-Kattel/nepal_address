import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:nepal_address_flutter/nepal_address_flutter.dart';

/// Tab 1: Form Tab showcasing [NepalAddressFormField] with validation, saving, and reset.
class FormTab extends StatefulWidget {
  const FormTab({super.key});

  @override
  State<FormTab> createState() => _FormTabState();
}

class _FormTabState extends State<FormTab> {
  final _formKey = GlobalKey<FormState>();
  NepalAddressLanguage _language = NepalAddressLanguage.english;
  SelectedAddress? _submittedAddress;

  void _onSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();
      setState(() {});
    }
  }

  void _onReset() {
    _formKey.currentState?.reset();
    setState(() {
      _submittedAddress = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Language Toggle
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Language',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                SegmentedButton<NepalAddressLanguage>(
                  segments: const [
                    ButtonSegment(
                      value: NepalAddressLanguage.english,
                      label: Text('English'),
                    ),
                    ButtonSegment(
                      value: NepalAddressLanguage.nepali,
                      label: Text('नेपाली'),
                    ),
                    ButtonSegment(
                      value: NepalAddressLanguage.bilingual,
                      label: Text('Bilingual / दुवै'),
                    ),
                  ],
                  selected: {_language},
                  onSelectionChanged: (selected) {
                    setState(() {
                      _language = selected.first;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Form containing NepalAddressFormField
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Nepal Address Form',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  NepalAddressFormField(
                    showWard: true,
                    language: _language,
                    requiredLevels: const {
                      NepalAddressLevel.province,
                      NepalAddressLevel.district,
                      NepalAddressLevel.localLevel,
                      NepalAddressLevel.ward,
                    },
                    onSaved: (value) {
                      _submittedAddress = value;
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _onSubmit,
                          icon: const Icon(Icons.check),
                          label: const Text('Submit'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _onReset,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // Submitted Output Section
        if (_submittedAddress != null) ...[
          const SizedBox(height: 16),
          Card(
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 8),
                      Text(
                        'Saved SelectedAddress',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  const Text(
                    'Formatted Addresses:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text('• English:   ${_submittedAddress!.en}'),
                  Text('• Nepali:    ${_submittedAddress!.np}'),
                  Text('• Bilingual: ${_submittedAddress!.bilingual}'),
                  const SizedBox(height: 16),
                  const Text(
                    'JSON Representation:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade900,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SelectableText(
                      const JsonEncoder.withIndent(
                        '  ',
                      ).convert(_submittedAddress!.toJson()),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: Colors.greenAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
