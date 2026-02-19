import 'package:flutter/material.dart';

class SearchPlaceholderPage extends StatelessWidget {
  const SearchPlaceholderPage({required this.portalName, super.key});

  final String portalName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Search page for $portalName will be implemented next.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
