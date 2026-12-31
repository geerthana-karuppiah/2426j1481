/// Categories of emergency and school contacts.
enum ContactCategory {
  police('Police'),
  fire('Fire'),
  ambulance('Ambulance'),
  administration('Admin'),
  teacher('Teachers');

  const ContactCategory(this.label);

  final String label;
}

/// Immutable directory entry for emergency services, administration, and staff.
class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.category,
    required this.availability,
    this.location,
    this.isPrimary = false,
    this.isSample = true,
  });

  final String id;
  final String name;
  final String role;
  final String phone;
  final ContactCategory category;
  final String availability;
  final String? location;
  final bool isPrimary;
  final bool isSample;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'phone': phone,
        'category': category.name,
        'availability': availability,
        'location': location,
        'isPrimary': isPrimary,
        'isSample': isSample,
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String;
    return EmergencyContact(
      id: json['id'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
      phone: json['phone'] as String,
      category: ContactCategory.values.firstWhere(
        (value) => value.name == categoryName,
        orElse: () => ContactCategory.administration,
      ),
      availability: json['availability'] as String,
      location: json['location'] as String?,
      isPrimary: json['isPrimary'] as bool? ?? false,
      isSample: json['isSample'] as bool? ?? true,
    );
  }
}
