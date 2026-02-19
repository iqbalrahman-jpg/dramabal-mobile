import 'dart:async';

import 'package:flutter/material.dart';

import '../config/app_config.dart';
import 'dashboard_api.dart';
import 'detail_page.dart';
import 'portal_dashboard_response.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({required this.config, required this.portalName, super.key});

  final AppConfig config;
  final String portalName;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const int _minChars = 3;
  static const Duration _debounceDelay = Duration(milliseconds: 500);

  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  bool _isLoading = false;
  String _error = '';
  String _keyword = '';
  List<PortalDashboardItem> _items = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    final keyword = value.trim();
    _debounce?.cancel();

    if (keyword.length < _minChars) {
      setState(() {
        _keyword = keyword;
        _isLoading = false;
        _error = '';
        _items = const [];
      });
      return;
    }

    _debounce = Timer(_debounceDelay, () => _search(keyword));
  }

  Future<void> _search(String keyword) async {
    setState(() {
      _keyword = keyword;
      _isLoading = true;
      _error = '';
    });

    try {
      final response = await DashboardApi(
        widget.config.baseUrl,
      ).fetchPortalSearch(widget.portalName, keyword);
      if (!mounted) {
        return;
      }

      setState(() {
        _items = response.items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _error = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Search ${widget.portalName}')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: 'Type at least $_minChars characters',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_keyword.length < _minChars) {
      return const Center(
        child: Text('Start typing to search (min 3 characters)'),
      );
    }

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error, textAlign: TextAlign.center),
        ),
      );
    }

    if (_items.isEmpty) {
      return const Center(child: Text('No results found'));
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: _items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (context, index) {
        final item = _items[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DetailPage(
                    config: widget.config,
                    portalName: widget.portalName,
                    itemId: item.id,
                  ),
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Image.network(
                    item.thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (_, error, stackTrace) => Container(
                      color: Colors.grey.shade300,
                      alignment: Alignment.center,
                      child: const Icon(Icons.broken_image),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
