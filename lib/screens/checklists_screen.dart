import 'package:flutter/material.dart';
import '../widgets/custom_card.dart';
import '../widgets/category_chip.dart';

class ChecklistsScreen extends StatefulWidget {
  const ChecklistsScreen({super.key});

  @override
  State<ChecklistsScreen> createState() => _ChecklistsScreenState();
}

class _ChecklistsScreenState extends State<ChecklistsScreen> {
  final Map<String, List<Map<String, dynamic>>> _checklistsData = {
    'Snake Bite': [
      {'text': 'Stay calm; panic increases heart rate and spreads venom.', 'checked': false},
      {'text': 'Keep the patient completely still and reassure them.', 'checked': false},
      {'text': 'Position the affected limb below heart level.', 'checked': false},
      {'text': 'Remove tight rings, jewelry, or constricting clothing.', 'checked': false},
      {'text': 'Call Emergency Medical Services (108) immediately.', 'checked': false},
      {'text': 'Do NOT cut the wound or try to suck out the venom.', 'checked': false},
      {'text': 'Do NOT apply ice or use a tight tourniquet.', 'checked': false},
    ],
    'Burns': [
      {'text': 'Immediately cool the burn under cool, running water for 20 minutes.', 'checked': false},
      {'text': 'Remove clothing or jewelry near the burn unless stuck.', 'checked': false},
      {'text': 'Cover the burn loosely with clean, non-stick gauze.', 'checked': false},
      {'text': 'Call EMS (108) for deep, large, or facial burns.', 'checked': false},
      {'text': 'Do NOT apply toothpaste, butter, oil, or ice.', 'checked': false},
      {'text': 'Do NOT break blisters or pop skin bubbles.', 'checked': false},
    ],
    'Fire': [
      {'text': 'Crawl low under smoke to find exit routes.', 'checked': false},
      {'text': 'Feel doors with the back of your hand before opening (if hot, do NOT open).', 'checked': false},
      {'text': 'Use stairs only; never take elevators.', 'checked': false},
      {'text': 'If clothes catch fire: Stop, Drop, and Roll.', 'checked': false},
      {'text': 'Call Fire Brigade (101) once in a safe zone.', 'checked': false},
    ],
    'Flood': [
      {'text': 'Immediately move to higher ground or upper building floors.', 'checked': false},
      {'text': 'Do NOT walk, swim, or drive through moving floodwaters.', 'checked': false},
      {'text': 'Turn off main electricity switch if safe to reach.', 'checked': false},
      {'text': 'Keep emergency kit with clean water, meds, and dry food ready.', 'checked': false},
      {'text': 'Call National Disaster Helpline (1078) for rescue.', 'checked': false},
    ],
    'Earthquake': [
      {'text': 'DROP down onto your hands and knees.', 'checked': false},
      {'text': 'COVER your head and neck under sturdy furniture.', 'checked': false},
      {'text': 'HOLD ON to your shelter until shaking stops.', 'checked': false},
      {'text': 'Stay away from glass windows, mirrors, or heavy cabinets.', 'checked': false},
      {'text': 'If outdoors, move to an open area away from power lines and buildings.', 'checked': false},
      {'text': 'Dial 112 once the tremors have subsided.', 'checked': false},
    ],
    'Electric Shock': [
      {'text': 'Do NOT touch the victim if they are still in contact with the live current.', 'checked': false},
      {'text': 'Safely disconnect power source (turn off main switch).', 'checked': false},
      {'text': 'Use dry wood, plastic, or cardboard to push the victim away if switch is unreachable.', 'checked': false},
      {'text': 'Check breathing and pulse; start CPR immediately if unresponsive.', 'checked': false},
      {'text': 'Call Medical Helpline (108) for immediate critical care.', 'checked': false},
    ],
  };

  late List<String> _categories;
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();
    _categories = _checklistsData.keys.toList();
    _selectedCategory = _categories.first;
  }

  void _toggleCheck(int index) {
    setState(() {
      final list = _checklistsData[_selectedCategory]!;
      list[index]['checked'] = !list[index]['checked'];
    });
  }

  void _resetChecklist() {
    setState(() {
      final list = _checklistsData[_selectedCategory]!;
      for (var item in list) {
        item['checked'] = false;
      }
    });
  }

  double _getCompletionProgress() {
    final list = _checklistsData[_selectedCategory]!;
    final checked = list.where((item) => item['checked'] == true).length;
    return checked / list.length;
  }

  @override
  Widget build(BuildContext context) {
    final list = _checklistsData[_selectedCategory]!;
    final progress = _getCompletionProgress();
    final completedCount = list.where((item) => item['checked'] == true).length;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Emergency Checklists',
          style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w800, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1E293B), size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Horizontal Selector Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: _categories.map((cat) {
                  return CategoryChip(
                    label: cat,
                    isSelected: _selectedCategory == cat,
                    activeColor: const Color(0xFF2563EB),
                    onTap: () {
                      setState(() {
                        _selectedCategory = cat;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
          ),
          
          // Progress Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$_selectedCategory Checklist',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                ),
                TextButton.icon(
                  onPressed: _resetChecklist,
                  icon: const Icon(Icons.refresh_rounded, size: 14, color: Color(0xFF64748B)),
                  label: const Text('Reset', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                ),
              ],
            ),
          ),
          
          // Progress Bar Card
          CustomCard(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Preparedness Progress', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF64748B))),
                    Text('$completedCount of ${list.length} steps', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF2563EB))),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                  ),
                ),
              ],
            ),
          ),
          
          // Checklist Items List
          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: list.length,
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              itemBuilder: (context, index) {
                final item = list[index];
                final bool isWarningText = item['text'].toString().contains('Do NOT');
                
                return CustomCard(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                  color: item['checked'] 
                      ? const Color(0xFFF1F5F9).withOpacity(0.5) 
                      : isWarningText 
                          ? const Color(0xFFFFF1F2).withOpacity(0.4) 
                          : Colors.white,
                  child: CheckboxListTile(
                    value: item['checked'] as bool,
                    onChanged: (_) => _toggleCheck(index),
                    activeColor: const Color(0xFF2563EB),
                    title: Text(
                      item['text'] as String,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: item['checked'] as bool
                            ? const Color(0xFF94A3B8)
                            : isWarningText
                                ? const Color(0xFFBE123C) // Dark rose for warnings
                                : const Color(0xFF1E293B),
                        decoration: item['checked'] as bool ? TextDecoration.lineThrough : null,
                        height: 1.35,
                      ),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
