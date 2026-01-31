import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'ai_service.dart';
import 'package:flutter/material.dart';

/// Returns list of maps: { "id": docId, "data": docData }
Future<List<Map<String, dynamic>>> aiSearch(String query) async {
  if (query.trim().isEmpty) return [];

  final data = await analyzeQuery(query);
  final String category = (data["category"] ?? '').toString().toLowerCase();
  final List keywords = (data["keywords"] ?? []) as List;

  final Set<String> seen = {};
  final List<Map<String, dynamic>> results = [];

  final col = FirebaseFirestore.instance.collection("products");

  try {
    if (category.isNotEmpty) {
      final catSnap = await col.where("category", isEqualTo: category).get();
      for (final d in catSnap.docs) {
        if (seen.add(d.id)) results.add({"id": d.id, "data": d.data()});
      }
    }

    for (final kw in keywords) {
      final k = kw.toString().toLowerCase();
      if (k.isEmpty) continue;
      final keySnap = await col.where("keywords", arrayContains: k).get();
      for (final d in keySnap.docs) {
        if (seen.add(d.id)) results.add({"id": d.id, "data": d.data()});
      }
    }

    // If nothing found, try a naive text search on name field (last resort)
    if (results.isEmpty) {
      final term = query.toLowerCase().split(' ').first;
      final nameSnap = await col.where('keywords', arrayContains: term).get();
      for (final d in nameSnap.docs) {
        if (seen.add(d.id)) results.add({"id": d.id, "data": d.data()});
      }
    }

    return results;
  } catch (e, st) {
    if (kDebugMode) {
      debugPrint('aiSearch error: $e\n$st');
    }
    rethrow;
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> searchResults = [];
  bool _isSearching = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('AI Search Demo'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search',
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: () async {
                    final res = await aiSearch(_searchController.text);
                    setState(() {
                      searchResults = res;
                      _isSearching = true;
                    });
                  },
                ),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          Expanded(
            child: _isSearching
                ? ListView.builder(
                    itemCount: searchResults.length,
                    itemBuilder: (context, index) {
                      final item = searchResults[index];
                      return ListTile(
                        title: Text(item["data"]["name"] ?? ''),
                        subtitle: Text(item["data"]["description"] ?? ''),
                      );
                    },
                  )
                : Center(
                    child: Text('No results found.'),
                  ),
          ),
          VoiceInput(
            hintText: 'Tap mic to search',
            onResult: (text) async {
              _searchController.text = text;
              final res = await aiSearch(text);
              setState(() {
                searchResults = res;
                _isSearching = true;
              });
            },
          ),
        ],
      ),
    );
  }

  void _onSearchChanged(String text) async {
    if (text.trim().isEmpty) {
      setState(() {
        searchResults = [];
        _isSearching = false;
      });
      return;
    }
    final res = await aiSearch(text);
    setState(() {
      searchResults = res;
      _isSearching = true;
    });
  }
}

class VoiceInput extends StatelessWidget {
  final String hintText;
  final Function(String) onResult;

  const VoiceInput({Key? key, required this.hintText, required this.onResult})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              readOnly: true,
              decoration: InputDecoration(
                hintText: hintText,
                border: OutlineInputBorder(),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.mic),
            onPressed: () async {
              // Implement your voice recognition logic here
              // For now, let's just simulate with a static text
              String simulatedVoiceInput = "Sample voice input";
              onResult(simulatedVoiceInput);
            },
          ),
        ],
      ),
    );
  }
}