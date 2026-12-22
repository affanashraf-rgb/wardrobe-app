import 'package:flutter/material.dart';

import '../api.dart';
import '../config.dart';
import '../models.dart';

class SuggestionsScreen extends StatefulWidget {
  final ApiClient api;
  final VoidCallback onOutfitSaved;

  const SuggestionsScreen({
    super.key,
    required this.api,
    required this.onOutfitSaved,
  });

  @override
  State<SuggestionsScreen> createState() => _SuggestionsScreenState();
}

class _SuggestionsScreenState extends State<SuggestionsScreen> {
  List<Outfit> _outfits = [];
  final Set<int> _savedIndices = {};
  final Set<int> _savingIndices = {};
  bool _loading = false;
  bool _hasRequested = false;
  String? _error;

  Future<void> _suggestOutfits() async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _error = null;
      _savedIndices.clear();
      _savingIndices.clear();
    });

    try {
      final outfits = await widget.api.suggestOutfits(topK: 3);
      if (!mounted) return;
      setState(() {
        _outfits = outfits;
        _hasRequested = true;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _hasRequested = true;
        _loading = false;
      });
    }
  }

  Future<void> _saveOutfit(int index) async {
    if (_savedIndices.contains(index) || _savingIndices.contains(index)) return;

    setState(() {
      _savingIndices.add(index);
    });

    try {
      await widget.api.saveOutfit(_outfits[index]);
      if (!mounted) return;
      setState(() {
        _savedIndices.add(index);
      });
      widget.onOutfitSaved();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Outfit saved')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _savingIndices.remove(index);
        });
      }
    }
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _suggestOutfits,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_hasRequested) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'Tap "Suggest outfits" to see combinations from your wardrobe.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (_outfits.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'Add at least a top and a bottom (or a dress), plus shoes.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      itemCount: _outfits.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final outfit = _outfits[index];
        final isSaved = _savedIndices.contains(index);
        final isSaving = _savingIndices.contains(index);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      'Outfit ${index + 1}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    Text(
                      'Match score: ${outfit.score.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: outfit.items
                      .map(
                        (item) => SizedBox(
                          width: 96,
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: Container(
                                    color: Colors.grey.shade100,
                                    child: Image.network(
                                      AppConfig.imageUrl(item.imageUrl),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(
                                        Icons.broken_image_outlined,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: (isSaved || isSaving)
                        ? null
                        : () => _saveOutfit(index),
                    child: isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(isSaved ? 'Saved' : 'Save'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _loading ? null : _suggestOutfits,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Suggest outfits'),
              ),
            ),
          ),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }
}
