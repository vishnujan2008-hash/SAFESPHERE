import 'package:flutter/material.dart';
import '../models/safety_item.dart';
import '../data/safety_data.dart';
import '../services/bookmark_service.dart';
import '../widgets/expandable_card.dart';
import '../widgets/search_bar.dart';
import '../widgets/category_chip.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/voice_search_dialog.dart';

class CategoryDetailScreen extends StatefulWidget {
  final SafetyCategory category;

  const CategoryDetailScreen({
    Key? key,
    required this.category,
  }) : super(key: key);

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  final TextEditingController _searchController = TextEditingController();
  final BookmarkService _bookmarkService = BookmarkService();
  
  String _searchQuery = '';
  String _activeFilter = 'All'; // 'All', '24x7', 'App', 'Bookmarked'
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Simulate a brief shimmer animation to give a premium feel as requested
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SafetyItem> _getFilteredItems(List<String> bookmarkedIds) {
    // 1. Get all items in this category
    final categoryItems = SafetyData.items.where((item) => item.category == widget.category).toList();
    
    // 2. Filter by search query
    var filtered = categoryItems;
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((item) {
        final matchesTitle = item.title.toLowerCase().contains(query);
        final matchesSubtitle = item.subtitle?.toLowerCase().contains(query) ?? false;
        final matchesNumber = item.contactNumber?.contains(query) ?? false;
        final matchesOrg = item.officialOrg?.toLowerCase().contains(query) ?? false;
        final matchesAction = item.immediateAction?.toLowerCase().contains(query) ?? false;
        
        return matchesTitle || matchesSubtitle || matchesNumber || matchesOrg || matchesAction;
      }).toList();
    }

    // 3. Filter by selected chip
    if (_activeFilter == '24x7') {
      filtered = filtered.where((item) => item.is24x7).toList();
    } else if (_activeFilter == 'App') {
      filtered = filtered.where((item) => item.appName != null && item.appName != 'N/A').toList();
    } else if (_activeFilter == 'Bookmarked') {
      filtered = filtered.where((item) => bookmarkedIds.contains(item.id)).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final itemColor = widget.category.color;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.category.displayName,
          style: const TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1E293B), size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ValueListenableBuilder<List<String>>(
        valueListenable: _bookmarkService.bookmarkedIds,
        builder: (context, bookmarks, _) {
          final items = _getFilteredItems(bookmarks);
          
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Search & Filter Header block
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
                child: Column(
                  children: [
                    CustomSearchBar(
                      controller: _searchController,
                      hintText: 'Search within ${widget.category.displayName}...',
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                        });
                      },
                      onMicTap: () {
                        VoiceSearchDialog.show(
                          context,
                          onSearchTextSet: (text) {
                            setState(() {
                              _searchController.text = text;
                              _searchQuery = text;
                            });
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 12.0),
                    // Filters row
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          CategoryChip(
                            label: 'All',
                            icon: Icons.list_rounded,
                            isSelected: _activeFilter == 'All',
                            activeColor: itemColor,
                            onTap: () => setState(() => _activeFilter = 'All'),
                          ),
                          CategoryChip(
                            label: '24x7 Available',
                            icon: Icons.support_agent_rounded,
                            isSelected: _activeFilter == '24x7',
                            activeColor: itemColor,
                            onTap: () => setState(() => _activeFilter = '24x7'),
                          ),
                          CategoryChip(
                            label: 'Official Apps',
                            icon: Icons.install_mobile_rounded,
                            isSelected: _activeFilter == 'App',
                            activeColor: itemColor,
                            onTap: () => setState(() => _activeFilter = 'App'),
                          ),
                          CategoryChip(
                            label: 'Bookmarked',
                            icon: Icons.bookmark_rounded,
                            isSelected: _activeFilter == 'Bookmarked',
                            activeColor: itemColor,
                            onTap: () => setState(() => _activeFilter = 'Bookmarked'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Main content body
              Expanded(
                child: _isLoading
                    ? const ShimmerCardList(count: 3)
                    : items.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: items.length,
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            itemBuilder: (context, index) {
                              return ExpandableSafetyCard(
                                key: ValueKey(items[index].id),
                                item: items[index],
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo as small icon empty state as requested
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withOpacity(0.03),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/logo.jpg',
                    color: const Color(0xFF94A3B8).withOpacity(0.2),
                    colorBlendMode: BlendMode.dstIn,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 18.0),
              const Text(
                'No Resources Found',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8.0),
              const Text(
                'We couldn\'t find any records matching your search or filters. Try adjusting your query or active filters.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
