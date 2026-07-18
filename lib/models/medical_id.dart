class MedicalID {
  final String name;
  final String age;
  final String bloodGroup;
  final String height;
  final String weight;
  final String medicalConditions;
  final String allergies;
  final String currentMedicines;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String doctorName;
  final String doctorPhone;
  final String insuranceProvider;
  final String insurancePolicyNumber;
  final String notes;

  const MedicalID({
    this.name = '',
    this.age = '',
    this.bloodGroup = 'A+',
    this.height = '',
    this.weight = '',
    this.medicalConditions = '',
    this.allergies = '',
    this.currentMedicines = '',
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.doctorName = '',
    this.doctorPhone = '',
    this.insuranceProvider = '',
    this.insurancePolicyNumber = '',
    this.notes = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
      'bloodGroup': bloodGroup,
      'height': height,
      'weight': weight,
      'medicalConditions': medicalConditions,
      'allergies': allergies,
      'currentMedicines': currentMedicines,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'doctorName': doctorName,
      'doctorPhone': doctorPhone,
      'insuranceProvider': insuranceProvider,
      'insurancePolicyNumber': insurancePolicyNumber,
      'notes': notes,
    };
  }

  factory MedicalID.fromJson(Map<String, dynamic> json) {
    return MedicalID(
      name: json['name'] as String? ?? '',
      age: json['age'] as String? ?? '',
      bloodGroup: json['bloodGroup'] as String? ?? 'A+',
      height: json['height'] as String? ?? '',
      weight: json['weight'] as String? ?? '',
      medicalConditions: json['medicalConditions'] as String? ?? '',
      allergies: json['allergies'] as String? ?? '',
      currentMedicines: json['currentMedicines'] as String? ?? '',
      emergencyContactName: json['emergencyContactName'] as String? ?? '',
      emergencyContactPhone: json['emergencyContactPhone'] as String? ?? '',
      doctorName: json['doctorName'] as String? ?? '',
      doctorPhone: json['doctorPhone'] as String? ?? '',
      insuranceProvider: json['insuranceProvider'] as String? ?? '',
      insurancePolicyNumber: json['insurancePolicyNumber'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
    );
  }

  // Create formatted text representation for QR scans
  String toQRString() {
    return 'MEDID\n'
        'Name: $name\n'
        'Blood: $bloodGroup\n'
        'Age: $age\n'
        'Conditions: $medicalConditions\n'
        'Allergies: $allergies\n'
        'Meds: $currentMedicines\n'
        'SOS Contact: $emergencyContactName ($emergencyContactPhone)\n'
        'Doctor: $doctorName ($doctorPhone)';
  }
}
