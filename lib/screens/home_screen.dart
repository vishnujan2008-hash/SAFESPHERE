import 'package:flutter/material.dart';
import '../models/safety_item.dart';
import '../data/safety_data.dart';
import '../services/bookmark_service.dart';
import '../services/battery_service.dart';
import '../services/localization_service.dart';
import '../widgets/expandable_card.dart';
import '../widgets/search_bar.dart';
import '../widgets/custom_card.dart';
import '../widgets/quick_action_bar.dart';
import '../widgets/sos_fab.dart';
import '../widgets/cpr_timer.dart';
import '../widgets/compass_view.dart';
import '../widgets/voice_search_dialog.dart';
import 'category_detail_screen.dart';
import 'about_screen.dart';
import 'contacts_screen.dart';
import 'medical_id_screen.dart';
import 'checklists_screen.dart';
import 'weather_alerts_screen.dart';
import 'incident_screen.dart';
import 'widget_preview_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final BookmarkService _bookmarkService = BookmarkService();
  final BatteryService _batteryService = BatteryService();
  final LocalizationService _loc = LocalizationService();
  String _globalQuery = '';

  List<SafetyItem> _getGlobalSearchResults() {
    if (_globalQuery.isEmpty) return [];
    
    final query = _globalQuery.toLowerCase();
    return SafetyData.items.where((item) {
      final matchesTitle = item.title.toLowerCase().contains(query);
      final matchesSubtitle = item.subtitle?.toLowerCase().contains(query) ?? false;
      final matchesNumber = item.contactNumber?.contains(query) ?? false;
      final matchesOrg = item.officialOrg?.toLowerCase().contains(query) ?? false;
      final matchesAction = item.immediateAction?.toLowerCase().contains(query) ?? false;
      final matchesCategory = item.category.displayName.toLowerCase().contains(query);
      
      return matchesTitle || matchesSubtitle || matchesNumber || matchesOrg || matchesAction || matchesCategory;
    }).toList();
  }

  void _navigateToCategory(SafetyCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CategoryDetailScreen(category: category),
      ),
    );
  }

  void _triggerSosMenu() {
    // Shows the emergency action sheet manually by rebuilding or mounting a controller
    // Tapping the SOS FAB button does this automatically, so we simulate by finding key
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return const SizedBox(
          // Placeholder as it matches the FAB dialog overlay
          height: 10,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchResults = _getGlobalSearchResults();
    final isSearching = _globalQuery.isNotEmpty;

    return ValueListenableBuilder<bool>(
      valueListenable: _batteryService.isBatterySaverEnabled,
      builder: (context, batterySaver, _) {
        return Scaffold(
          backgroundColor: batterySaver ? Colors.black : const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: batterySaver ? Colors.black : Colors.white,
            elevation: 0,
            centerTitle: false,
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                  ),
                  child: ClipOval(
                    child: Image.asset('assets/logo.jpg', fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _loc.translate('app_name'),
                  style: TextStyle(
                    color: batterySaver ? Colors.white : const Color(0xFF1E293B),
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.info_outline_rounded, size: 22),
                tooltip: 'About SafeSphere',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const AboutScreen()),
                  );
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          bottomNavigationBar: QuickActionBar(
            onSosTap: () {
              // Simply let the SOS FAB overlay handle it, or show emergency sheet directly
              const SosFab().createState().build(context);
            },
          ),
          body: Stack(
            children: [
              // Main content
              SingleChildScrollView(
                physics: batterySaver ? const ClampingScrollPhysics() : const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // HERO SECTION
                    if (!isSearching) ...[
                      Container(
                        color: batterySaver ? Colors.black : Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                        child: Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: batterySaver ? null : [
                                  BoxShadow(
                                    color: const Color(0xFF2563EB).withOpacity(0.08),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/logo.jpg',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16.0),
                            Text(
                              _loc.translate('app_name'),
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: batterySaver ? Colors.white : const Color(0xFF1E293B),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              _loc.translate('app_subtitle'),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: batterySaver ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                                letterSpacing: 0.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // SEARCH BAR CONTAINER
                    Container(
                      color: batterySaver ? Colors.black : Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                      child: CustomSearchBar(
                        controller: _searchController,
                        hintText: _loc.translate('search_placeholder'),
                        onChanged: (val) {
                          setState(() {
                            _globalQuery = val;
                          });
                        },
                        onMicTap: () {
                          VoiceSearchDialog.show(
                            context,
                            onSearchTextSet: (text) {
                              setState(() {
                                _searchController.text = text;
                                _globalQuery = text;
                              });
                            },
                          );
                        },
                      ),
                    ),
                    
                    const SizedBox(height: 8.0),

                    // SEARCH RESULTS VIEW OR DEFAULT HUB
                    if (isSearching) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 8.0),
                        child: Text(
                          '${_loc.translate('search_results')} (${searchResults.length})',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: batterySaver ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      searchResults.isEmpty
                          ? _buildGlobalEmptyState()
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: searchResults.length,
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              itemBuilder: (context, index) {
                                return ExpandableSafetyCard(
                                  key: ValueKey(searchResults[index].id),
                                  item: searchResults[index],
                                );
                              },
                            ),
                    ] else ...[
                      // DEFAULT HUB LAYOUT: CATEGORIES GRID
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 8.0),
                        child: Text(
                          _loc.translate('categories_header'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: batterySaver ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0),
                        child: GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          childAspectRatio: 1.35,
                          mainAxisSpacing: 4.0,
                          crossAxisSpacing: 4.0,
                          children: [
                            _buildCategoryGridCard(SafetyCategory.emergencyNumbers, batterySaver),
                            _buildCategoryGridCard(SafetyCategory.firstAid, batterySaver),
                            _buildCategoryGridCard(SafetyCategory.cyberSafety, batterySaver),
                            _buildCategoryGridCard(SafetyCategory.womenSafety, batterySaver),
                            _buildCategoryGridCard(SafetyCategory.childSafety, batterySaver),
                            _buildCategoryGridCard(SafetyCategory.mentalHealth, batterySaver),
                            _buildCategoryGridCard(SafetyCategory.disasterGuide, batterySaver),
                            _buildCategoryGridCard(SafetyCategory.governmentServices, batterySaver),
                            _buildCategoryGridCard(SafetyCategory.missingPersons, batterySaver),
                            _buildCategoryGridCard(SafetyCategory.medicalResources, batterySaver),
                          ],
                        ),
                      ),

                      // PREMIUM EMERGENCY TOOLS ROW & LIST
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20.0, 24.0, 20.0, 8.0),
                        child: Text(
                          _loc.translate('tools_header'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: batterySaver ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      
                      _buildEmergencyToolsList(context, batterySaver),

                      // CPR HELPER METRONOME VIEW CARD
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20.0, 24.0, 20.0, 4.0),
                        child: Text(
                          _loc.translate('cpr_header'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: batterySaver ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: CprTimer(),
                      ),

                      // GPS & COMPASS VIEWER CARD
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20.0, 24.0, 20.0, 4.0),
                        child: Text(
                          _loc.translate('navigation_header'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: batterySaver ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: CompassView(),
                      ),

                      // BATTERY SAVER OPTIMIZATION CARD
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        child: CustomCard(
                          margin: EdgeInsets.zero,
                          color: batterySaver ? const Color(0xFF0F172A) : const Color(0xFFFFFBEB),
                          border: Border.all(color: batterySaver ? Colors.grey.shade800 : const Color(0xFFFDE68A), width: 1.5),
                          child: SwitchListTile(
                            title: Text(
                              _loc.translate('battery_saver'),
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                            ),
                            subtitle: Text(
                              _loc.translate('battery_saver_sub'),
                              style: const TextStyle(fontSize: 12, height: 1.3),
                            ),
                            value: batterySaver,
                            activeColor: const Color(0xFF2563EB),
                            onChanged: (_) {
                              _batteryService.toggleBatterySaver();
                            },
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),

                      // BOOKMARKS SECTION
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20.0, 24.0, 20.0, 8.0),
                        child: Text(
                          _loc.translate('bookmarks_header'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: batterySaver ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      ValueListenableBuilder<List<String>>(
                        valueListenable: _bookmarkService.bookmarkedIds,
                        builder: (context, bookmarkedIds, _) {
                          final savedItems = SafetyData.items.where((item) => bookmarkedIds.contains(item.id)).toList();
                          
                          if (savedItems.isEmpty) {
                            return _buildBookmarksEmptyState();
                          }

                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: savedItems.length,
                            padding: const EdgeInsets.only(bottom: 32.0),
                            itemBuilder: (context, index) {
                              return ExpandableSafetyCard(
                                key: ValueKey('bookmark_${savedItems[index].id}'),
                                item: savedItems[index],
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              // Persistent SOS Button Float Overlay
              const SosFab(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryGridCard(SafetyCategory category, bool batterySaver) {
    final catColor = category.color;
    
    return CustomCard(
      margin: const EdgeInsets.all(8.0),
      padding: const EdgeInsets.all(16.0),
      borderRadius: 20.0,
      elevation: batterySaver ? 0.0 : 3.0,
      color: batterySaver ? const Color(0xFF0F172A) : Colors.white,
      onTap: () => _navigateToCategory(category),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: catColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Icon(
              category.icon,
              color: catColor,
              size: 22,
            ),
          ),
          Text(
            category.displayName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: batterySaver ? Colors.white : const Color(0xFF1E293B),
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyToolsList(BuildContext context, bool batterySaver) {
    final List<Map<String, dynamic>> tools = [
      {
        'title': 'Emergency Contacts',
        'subtitle': 'Manage Father, Mother, and Warden speed dials',
        'icon': Icons.people_alt_rounded,
        'color': const Color(0xFF2563EB),
        'screen': const ContactsScreen(),
      },
      {
        'title': 'Emergency Medical ID',
        'subtitle': 'Set up your health profile and generate QR Card',
        'icon': Icons.badge_rounded,
        'color': const Color(0xFFEF4444),
        'screen': const MedicalIDScreen(),
      },
      {
        'title': 'Safety Checklists',
        'subtitle': 'Interactive guidelines for fires or snake bites',
        'icon': Icons.fact_check_rounded,
        'color': const Color(0xFF22C55E),
        'screen': const ChecklistsScreen(),
      },
      {
        'title': 'Disaster & Weather Alerts',
        'subtitle': 'Severe rain, heatwave, and flood warnings',
        'icon': Icons.warning_rounded,
        'color': const Color(0xFFF59E0B),
        'screen': const WeatherAlertsScreen(),
      },
      {
        'title': 'Incident Documentation',
        'subtitle': 'Log notes, attach coordinates, and share reports',
        'icon': Icons.edit_note_rounded,
        'color': const Color(0xFF6366F1),
        'screen': const IncidentScreen(),
      },
      {
        'title': 'Home Screen Widget Simulator',
        'subtitle': 'Preview widget quick-actions on your home screen',
        'icon': Icons.widgets_rounded,
        'color': const Color(0xFF8B5CF6),
        'screen': WidgetPreviewScreen(onSosTrigger: () {
          // Trigger the SOS menu
          _triggerSosMenu();
        }),
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tools.length,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      itemBuilder: (context, index) {
        final tool = tools[index];
        final Color col = tool['color'] as Color;
        
        return CustomCard(
          margin: const EdgeInsets.symmetric(vertical: 6.0),
          padding: const EdgeInsets.all(16.0),
          color: batterySaver ? const Color(0xFF0F172A) : Colors.white,
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => tool['screen'] as Widget));
          },
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: col.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14.0),
                ),
                child: Icon(tool['icon'] as IconData, color: col, size: 22),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tool['title'].toString(),
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: batterySaver ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 3.0),
                    Text(
                      tool['subtitle'].toString(),
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF94A3B8)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGlobalEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 48.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                color: Color(0xFF94A3B8),
                size: 28,
              ),
            ),
            const SizedBox(height: 14.0),
            const Text(
              'No Safety Resources Match',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6.0),
            const Text(
              'Try typing another emergency term (e.g. "flood", "cardiac", "cyber", "women", or specific numbers).',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookmarksEmptyState() {
    return CustomCard(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 20.0),
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      borderRadius: 24,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withOpacity(0.06),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bookmark_border_rounded,
              color: Color(0xFF2563EB),
              size: 24,
            ),
          ),
          const SizedBox(height: 14.0),
          Text(
            _loc.translate('no_bookmarks'),
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6.0),
          Text(
            _loc.translate('bookmarks_empty_sub'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
