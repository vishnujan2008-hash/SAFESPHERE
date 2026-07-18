import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/safety_item.dart';
import '../services/bookmark_service.dart';
import 'custom_card.dart';

class ExpandableSafetyCard extends StatefulWidget {
  final SafetyItem item;
  final bool initiallyExpanded;

  const ExpandableSafetyCard({
    super.key,
    required this.item,
    this.initiallyExpanded = false,
  });

  @override
  State<ExpandableSafetyCard> createState() => _ExpandableSafetyCardState();
}

class _ExpandableSafetyCardState extends State<ExpandableSafetyCard> with SingleTickerProviderStateMixin {
  late bool _isExpanded;
  final BookmarkService _bookmarkService = BookmarkService();
  late final AnimationController _expandController;
  late final Animation<double> _expandAnimation;

  // TTS Voice Reader
  final FlutterTts _flutterTts = FlutterTts();
  bool _isPlayingTts = false;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeInOut,
    );
    if (_isExpanded) {
      _expandController.value = 1.0;
    }

    _flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          _isPlayingTts = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _expandController.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _expandController.forward();
      } else {
        _expandController.reverse();
      }
    });
  }

  Future<void> _speakInstructions() async {
    if (_isPlayingTts) {
      await _flutterTts.stop();
      setState(() {
        _isPlayingTts = false;
      });
      return;
    }

    final buffer = StringBuffer();
    buffer.write('First aid instructions for ${widget.item.title}. ');
    if (widget.item.subtitle != null) {
      buffer.write('Symptoms: ${widget.item.subtitle}. ');
    }
    if (widget.item.immediateAction != null) {
      buffer.write('Immediate action required: ${widget.item.immediateAction}. ');
    }
    if (widget.item.doNotDo != null) {
      buffer.write('Important caution: ${widget.item.doNotDo}. ');
    }

    setState(() {
      _isPlayingTts = true;
    });

    try {
      await _flutterTts.setLanguage('en-IN');
      await _flutterTts.setSpeechRate(0.45); // Calming rate for stress situations
      await _flutterTts.speak(buffer.toString());
    } catch (_) {
      setState(() {
        _isPlayingTts = false;
      });
      _showSnackBar('Text-to-speech not supported on this device');
    }
  }

  Future<void> _makeCall(String number) async {
    final cleanNumber = number.split('/').first.trim().replaceAll(RegExp(r'[^\d]'), '');
    final uri = Uri.parse('tel:$cleanNumber');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        _showSnackBar('Could not launch dialer for $number');
      }
    } catch (_) {
      _showSnackBar('Calling is not supported on this device');
    }
  }

  Future<void> _openLink(String url) async {
    String finalUrl = url;
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      finalUrl = 'https://$url';
    }
    final uri = Uri.parse(finalUrl);
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        // Success
      } else {
        _showSnackBar('Could not open link: $url');
      }
    } catch (e) {
      _showSnackBar('Could not open link: $url');
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    _showSnackBar('Copied to clipboard: $text');
  }

  void _shareResource() {
    final buffer = StringBuffer();
    buffer.writeln('SafeSphere Safety Resource:');
    buffer.writeln('${widget.item.category.displayName} - ${widget.item.title}');
    if (widget.item.subtitle != null) buffer.writeln('Details: ${widget.item.subtitle}');
    if (widget.item.contactNumber != null) buffer.writeln('Contact Number: ${widget.item.contactNumber}');
    if (widget.item.immediateAction != null) buffer.writeln('Immediate Action: ${widget.item.immediateAction}');
    if (widget.item.doNotDo != null) buffer.writeln('DO NOT DO: ${widget.item.doNotDo}');
    if (widget.item.website != null) buffer.writeln('Official Website: ${widget.item.website}');
    
    Share.share(buffer.toString(), subject: 'SafeSphere: ${widget.item.title}');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itemColor = widget.item.category.color;
    
    return ValueListenableBuilder<List<String>>(
      valueListenable: _bookmarkService.bookmarkedIds,
      builder: (context, bookmarks, _) {
        final isBookmarked = bookmarks.contains(widget.item.id);
        
        return CustomCard(
          padding: EdgeInsets.zero,
          onTap: _toggleExpand,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // HEADER ROW (Always visible)
              Padding(
                padding: const EdgeInsets.all(18.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status/Severity Left Indicator Accent Icon
                    Container(
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: itemColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Icon(
                        widget.item.category.icon,
                        color: itemColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    // Title and Badges
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.item.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                    height: 1.25,
                                  ),
                                ),
                              ),
                              if (widget.item.is24x7)
                                Container(
                                  margin: const EdgeInsets.only(left: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF22C55E).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    '24x7',
                                    style: TextStyle(
                                      color: Color(0xFF22C55E),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6.0),
                          if (widget.item.contactNumber != null) ...[
                            Row(
                              children: [
                                const Icon(Icons.phone_rounded, size: 14, color: Color(0xFF64748B)),
                                const SizedBox(width: 4.0),
                                Text(
                                  widget.item.contactNumber!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: itemColor,
                                  ),
                                ),
                              ],
                            ),
                          ] else if (widget.item.subtitle != null) ...[
                            Text(
                              widget.item.subtitle!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF64748B),
                                height: 1.3,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    // Action buttons (Bookmark and Arrow Indicator)
                    Column(
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(
                            isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                            color: isBookmarked ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
                          ),
                          onPressed: () {
                            _bookmarkService.toggleBookmark(widget.item.id);
                          },
                        ),
                        const SizedBox(height: 8.0),
                        RotationTransition(
                          turns: Tween(begin: 0.0, end: 0.5).animate(_expandAnimation),
                          child: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFF94A3B8),
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // EXPANDED PORTION
              SizeTransition(
                sizeFactor: _expandAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Detailed Description / Symptoms
                          if (widget.item.subtitle != null && widget.item.contactNumber != null) ...[
                            _buildInfoSection(
                              title: widget.item.category == SafetyCategory.firstAid ? 'Symptoms / Indicators' : 'Description',
                              content: widget.item.subtitle!,
                              color: const Color(0xFF64748B),
                            ),
                            const SizedBox(height: 14.0),
                          ],
                          
                          // 2. Immediate Action (Disasters, Cyber, First Aid, etc.)
                          if (widget.item.immediateAction != null) ...[
                            _buildInfoSection(
                              title: 'Immediate Action Required',
                              content: widget.item.immediateAction!,
                              color: const Color(0xFF22C55E),
                              icon: Icons.check_circle_outline_rounded,
                              backgroundColor: const Color(0xFF22C55E).withOpacity(0.05),
                            ),
                            const SizedBox(height: 14.0),
                          ],

                          // 3. Do NOT Do (First Aid specific)
                          if (widget.item.doNotDo != null) ...[
                            _buildInfoSection(
                              title: 'DO NOT DO',
                              content: widget.item.doNotDo!,
                              color: const Color(0xFFEF4444),
                              icon: Icons.cancel_outlined,
                              backgroundColor: const Color(0xFFEF4444).withOpacity(0.05),
                            ),
                            const SizedBox(height: 14.0),
                          ],

                          // 4. When to Call / Purpose
                          if (widget.item.whenToCall != null) ...[
                            _buildInfoSection(
                              title: 'When to Call / Purpose',
                              content: widget.item.whenToCall!,
                              color: const Color(0xFF1E293B),
                            ),
                            const SizedBox(height: 14.0),
                          ],

                          // 5. Official Org details
                          if (widget.item.officialOrg != null) ...[
                            _buildInfoSection(
                              title: 'Official Agency / Department',
                              content: widget.item.officialOrg!,
                              color: const Color(0xFF64748B),
                            ),
                            const SizedBox(height: 14.0),
                          ],

                          // 6. Complaint Portal
                          if (widget.item.complaintPortal != null) ...[
                            _buildInfoSection(
                              title: 'Complaint Portal / Framework',
                              content: widget.item.complaintPortal!,
                              color: const Color(0xFF6366F1),
                            ),
                            const SizedBox(height: 14.0),
                          ],

                          const SizedBox(height: 4.0),
                          // ACTION BUTTON ROW (Call, Website, App, Copy, Share)
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: [
                              // TTS Reader Speak instructions
                              if (widget.item.category == SafetyCategory.firstAid)
                                ElevatedButton.icon(
                                  onPressed: _speakInstructions,
                                  icon: Icon(_isPlayingTts ? Icons.volume_off_rounded : Icons.volume_up_rounded, size: 16),
                                  label: Text(_isPlayingTts ? 'Mute' : 'Speak Guide'),
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: const Color(0xFF10B981), // Emerald green for audio guide
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                  ),
                                ),
                              // Call button
                              if (widget.item.contactNumber != null)
                                ElevatedButton.icon(
                                  onPressed: () => _makeCall(widget.item.contactNumber!),
                                  icon: const Icon(Icons.call_rounded, size: 16),
                                  label: const Text('Call'),
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: const Color(0xFF2563EB),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                  ),
                                ),
                              // Visit Website
                              if (widget.item.website != null)
                                OutlinedButton.icon(
                                  onPressed: () => _openLink(widget.item.website!),
                                  icon: const Icon(Icons.language_rounded, size: 16),
                                  label: const Text('Website'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF2563EB),
                                    side: const BorderSide(color: Color(0xFFD9F1FF), width: 1.5),
                                    backgroundColor: const Color(0xFFF0F9FF),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                  ),
                                ),
                              // Open App (Official Mobile App)
                              if (widget.item.appName != null && widget.item.appName != 'N/A')
                                OutlinedButton.icon(
                                  onPressed: () {
                                    _openLink(widget.item.website ?? 'https://play.google.com/store');
                                  },
                                  icon: const Icon(Icons.install_mobile_rounded, size: 16),
                                  label: Text(widget.item.appName!),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF22C55E),
                                    side: const BorderSide(color: Color(0xFFDCFCE7), width: 1.5),
                                    backgroundColor: const Color(0xFFF0FDF4),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                  ),
                                ),
                              // Copy Number
                              if (widget.item.contactNumber != null)
                                IconButton(
                                  icon: const Icon(Icons.content_copy_rounded, size: 18),
                                  color: const Color(0xFF64748B),
                                  tooltip: 'Copy Number',
                                  style: IconButton.styleFrom(
                                    backgroundColor: const Color(0xFFF8FAFC),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                                    ),
                                    padding: const EdgeInsets.all(10),
                                  ),
                                  onPressed: () => _copyToClipboard(widget.item.contactNumber!),
                                ),
                              // Share Resource
                              IconButton(
                                icon: const Icon(Icons.share_rounded, size: 18),
                                color: const Color(0xFF64748B),
                                tooltip: 'Share',
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFFF8FAFC),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                                  ),
                                  padding: const EdgeInsets.all(10),
                                ),
                                onPressed: _shareResource,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoSection({
    required String title,
    required String content,
    required Color color,
    IconData? icon,
    Color? backgroundColor,
  }) {
    return Container(
      width: double.infinity,
      padding: backgroundColor != null ? const EdgeInsets.all(14.0) : EdgeInsets.zero,
      decoration: backgroundColor != null
          ? BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: color.withOpacity(0.12), width: 1.5),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6.0),
              ],
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6.0),
          Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF334155),
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
