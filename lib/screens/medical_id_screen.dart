import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../models/medical_id.dart';
import '../services/medical_id_service.dart';
import '../widgets/custom_card.dart';

class MedicalIDScreen extends StatefulWidget {
  const MedicalIDScreen({super.key});

  @override
  State<MedicalIDScreen> createState() => _MedicalIDScreenState();
}

class _MedicalIDScreenState extends State<MedicalIDScreen> {
  final MedicalIDService _medicalIDService = MedicalIDService();
  bool _isEditing = false;

  final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  // Form Controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _conditionsController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _medicinesController = TextEditingController();
  final _sosNameController = TextEditingController();
  final _sosPhoneController = TextEditingController();
  final _doctorNameController = TextEditingController();
  final _doctorPhoneController = TextEditingController();
  final _insProviderController = TextEditingController();
  final _insPolicyController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedBloodGroup = 'A+';

  @override
  void initState() {
    super.initState();
    _loadFormData();
  }

  void _loadFormData() {
    final profile = _medicalIDService.medicalID.value;
    _nameController.text = profile.name;
    _ageController.text = profile.age;
    _heightController.text = profile.height;
    _weightController.text = profile.weight;
    _conditionsController.text = profile.medicalConditions;
    _allergiesController.text = profile.allergies;
    _medicinesController.text = profile.currentMedicines;
    _sosNameController.text = profile.emergencyContactName;
    _sosPhoneController.text = profile.emergencyContactPhone;
    _doctorNameController.text = profile.doctorName;
    _doctorPhoneController.text = profile.doctorPhone;
    _insProviderController.text = profile.insuranceProvider;
    _insPolicyController.text = profile.insurancePolicyNumber;
    _notesController.text = profile.notes;
    _selectedBloodGroup = profile.bloodGroup;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _conditionsController.dispose();
    _allergiesController.dispose();
    _medicinesController.dispose();
    _sosNameController.dispose();
    _sosPhoneController.dispose();
    _doctorNameController.dispose();
    _doctorPhoneController.dispose();
    _insProviderController.dispose();
    _insPolicyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    final profile = MedicalID(
      name: _nameController.text.trim(),
      age: _ageController.text.trim(),
      bloodGroup: _selectedBloodGroup,
      height: _heightController.text.trim(),
      weight: _weightController.text.trim(),
      medicalConditions: _conditionsController.text.trim(),
      allergies: _allergiesController.text.trim(),
      currentMedicines: _medicinesController.text.trim(),
      emergencyContactName: _sosNameController.text.trim(),
      emergencyContactPhone: _sosPhoneController.text.trim(),
      doctorName: _doctorNameController.text.trim(),
      doctorPhone: _doctorPhoneController.text.trim(),
      insuranceProvider: _insProviderController.text.trim(),
      insurancePolicyNumber: _insPolicyController.text.trim(),
      notes: _notesController.text.trim(),
    );

    _medicalIDService.saveMedicalID(profile);
    setState(() {
      _isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Medical ID saved successfully!'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _shareProfile(MedicalID profile) {
    final buffer = StringBuffer();
    buffer.writeln('*** MEDICAL ID PROFILE ***');
    buffer.writeln('Name: ${profile.name}');
    buffer.writeln('Blood Group: ${profile.bloodGroup}');
    buffer.writeln('Age: ${profile.age}');
    if (profile.medicalConditions.isNotEmpty) buffer.writeln('Medical Conditions: ${profile.medicalConditions}');
    if (profile.allergies.isNotEmpty) buffer.writeln('Allergies: ${profile.allergies}');
    if (profile.currentMedicines.isNotEmpty) buffer.writeln('Current Medicines: ${profile.currentMedicines}');
    buffer.writeln('Emergency Contact: ${profile.emergencyContactName} (${profile.emergencyContactPhone})');
    if (profile.doctorName.isNotEmpty) buffer.writeln('Primary Doctor: ${profile.doctorName} (${profile.doctorPhone})');
    
    Share.share(buffer.toString(), subject: 'SafeSphere Medical ID: ${profile.name}');
  }

  void _showQrDialog(MedicalID profile) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Emergency Medical QR', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Responders can scan this code to instantly view your blood type, allergies, and emergency contacts.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: QrImageView(
                data: profile.toQRString(),
                version: QrVersions.auto,
                size: 200.0,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Blood Group: ${profile.bloodGroup}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFFEF4444)),
            ),
          ],
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF2563EB);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Emergency Medical ID',
          style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w800, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1E293B), size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          ValueListenableBuilder<MedicalID>(
            valueListenable: _medicalIDService.medicalID,
            builder: (context, profile, _) {
              final hasData = profile.name.isNotEmpty;
              if (!hasData) return const SizedBox();

              return IconButton(
                icon: Icon(_isEditing ? Icons.close_rounded : Icons.edit_rounded, color: primaryColor),
                onPressed: () {
                  setState(() {
                    if (_isEditing) {
                      _loadFormData(); // Reset
                    }
                    _isEditing = !_isEditing;
                  });
                },
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ValueListenableBuilder<MedicalID>(
        valueListenable: _medicalIDService.medicalID,
        builder: (context, profile, _) {
          final hasData = profile.name.isNotEmpty;

          if (!hasData || _isEditing) {
            return _buildFormLayout();
          }

          return _buildProfileCardLayout(profile);
        },
      ),
    );
  }

  Widget _buildFormLayout() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Personal Information',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                ),
                const SizedBox(height: 16),
                _buildTextField(_nameController, 'Full Name *', TextInputType.name),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildTextField(_ageController, 'Age', TextInputType.number)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedBloodGroup,
                        decoration: InputDecoration(
                          labelText: 'Blood Group',
                          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF64748B)),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        items: _bloodGroups.map((group) {
                          return DropdownMenuItem<String>(
                            value: group,
                            child: Text(group),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedBloodGroup = val;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildTextField(_heightController, 'Height (e.g. 175 cm)', TextInputType.text)),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTextField(_weightController, 'Weight (e.g. 70 kg)', TextInputType.text)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CustomCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Medical History',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                ),
                const SizedBox(height: 16),
                _buildTextField(_conditionsController, 'Medical Conditions / Illnesses', TextInputType.multiline, maxLines: 2),
                const SizedBox(height: 12),
                _buildTextField(_allergiesController, 'Allergies (Food, Meds, Latex)', TextInputType.text),
                const SizedBox(height: 12),
                _buildTextField(_medicinesController, 'Current Active Medications', TextInputType.multiline, maxLines: 2),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CustomCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Emergency & Contacts',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                ),
                const SizedBox(height: 16),
                _buildTextField(_sosNameController, 'SOS Contact Name *', TextInputType.name),
                const SizedBox(height: 12),
                _buildTextField(_sosPhoneController, 'SOS Phone Number *', TextInputType.phone),
                const SizedBox(height: 16),
                _buildTextField(_doctorNameController, 'Primary Doctor Name', TextInputType.name),
                const SizedBox(height: 12),
                _buildTextField(_doctorPhoneController, 'Doctor Phone Number', TextInputType.phone),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CustomCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Insurance & Other',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                ),
                const SizedBox(height: 16),
                _buildTextField(_insProviderController, 'Insurance Provider', TextInputType.text),
                const SizedBox(height: 12),
                _buildTextField(_insPolicyController, 'Policy / Member ID Number', TextInputType.text),
                const SizedBox(height: 12),
                _buildTextField(_notesController, 'Special Instructions / Notes', TextInputType.multiline, maxLines: 2),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                if (_nameController.text.trim().isEmpty || _sosPhoneController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill out Name and SOS Contact details')),
                  );
                  return;
                }
                _saveProfile();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Save Medical ID', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, TextInputType type, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      keyboardType: type,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF64748B)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Widget _buildProfileCardLayout(MedicalID profile) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Premium Digital ID Card
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFEF4444), // Danger Red
                  Color(0xFF991B1B), // Dark Red
                ],
              ),
              borderRadius: BorderRadius.circular(28.0),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEF4444).withOpacity(0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.badge_rounded, color: Colors.white, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'EMERGENCY MEDICAL ID',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.0),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        profile.bloodGroup,
                        style: const TextStyle(color: Color(0xFFEF4444), fontSize: 16, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  profile.name,
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.5),
                ),
                const SizedBox(height: 6),
                Text(
                  'Age: ${profile.age.isNotEmpty ? profile.age : 'N/A'} • Ht: ${profile.height.isNotEmpty ? profile.height : 'N/A'} • Wt: ${profile.weight.isNotEmpty ? profile.weight : 'N/A'}',
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                const Divider(color: Colors.white24, height: 1),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SOS EMERGENCY CONTACT',
                          style: TextStyle(color: Colors.white54, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          profile.emergencyContactName,
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          profile.emergencyContactPhone,
                          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    // Tap to see QR Button
                    IconButton(
                      icon: const Icon(Icons.qr_code_2_rounded, color: Colors.white, size: 36),
                      onPressed: () => _showQrDialog(profile),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Detailed Records List
          CustomCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Medical Conditions', profile.medicalConditions, Icons.healing_rounded, const Color(0xFFEF4444)),
                const SizedBox(height: 16),
                _buildDetailRow('Allergies & Reactions', profile.allergies, Icons.warning_amber_rounded, const Color(0xFFF59E0B)),
                const SizedBox(height: 16),
                _buildDetailRow('Active Medications', profile.currentMedicines, Icons.medication_rounded, const Color(0xFF06B6D4)),
                const SizedBox(height: 16),
                _buildDetailRow('Primary Care Physician', 
                    profile.doctorName.isNotEmpty ? '${profile.doctorName} (${profile.doctorPhone})' : '',
                    Icons.medical_services_rounded, const Color(0xFF22C55E)),
                const SizedBox(height: 16),
                _buildDetailRow('Insurance Information', 
                    profile.insuranceProvider.isNotEmpty ? '${profile.insuranceProvider}\nID: ${profile.insurancePolicyNumber}' : '',
                    Icons.assured_workload_rounded, const Color(0xFF6366F1)),
                if (profile.notes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildDetailRow('Special Instructions', profile.notes, Icons.notes_rounded, const Color(0xFF64748B)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Action Buttons: Share, Print
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _shareProfile(profile),
                  icon: const Icon(Icons.share_rounded, size: 16),
                  label: const Text('Share Details'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color(0xFF2563EB),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // System print fallback triggering share sheet
                    final text = 'SafeSphere Medical ID Print:\nName: ${profile.name}\nBlood: ${profile.bloodGroup}\nConditions: ${profile.medicalConditions}\nAllergies: ${profile.allergies}\nSOS Contact: ${profile.emergencyContactName}';
                    Share.share(text, subject: 'Print Medical ID: ${profile.name}');
                  },
                  icon: const Icon(Icons.print_rounded, size: 16),
                  label: const Text('Print / PDF'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2563EB),
                    side: const BorderSide(color: Color(0xFFD9F1FF), width: 1.5),
                    backgroundColor: const Color(0xFFF0F9FF),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String title, String content, IconData icon, Color color) {
    final finalContent = content.trim().isEmpty ? 'None recorded' : content;
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF94A3B8), letterSpacing: 0.5),
              ),
              const SizedBox(height: 4),
              Text(
                finalContent,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF1E293B),
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
