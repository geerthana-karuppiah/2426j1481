import '../models/emergency_contact.dart';
import 'repositories.dart';

/// Provides clearly labeled sample emergency contacts for SchoolSafe demos.
///
/// Replace these placeholder entries with your school's verified numbers
/// before deploying for real campus use.
class ContactService implements ContactRepository {
  const ContactService();

  @override
  Future<List<EmergencyContact>> fetchContacts() async => getSampleContacts();

  List<EmergencyContact> getSampleContacts() {
    return const [
      // Police
      EmergencyContact(
        id: 'police_dispatch',
        name: 'Police Emergency Dispatch',
        role: 'Emergency Police Line (Sample)',
        phone: '555-0100',
        category: ContactCategory.police,
        availability: '24/7 Emergency',
        location: 'City Dispatch Center',
        isPrimary: true,
      ),
      EmergencyContact(
        id: 'police_liaison',
        name: 'Officer R. Nair (Sample)',
        role: 'School Resource Liaison',
        phone: '555-0104',
        category: ContactCategory.police,
        availability: 'Mon–Fri • 7:30 AM – 4:30 PM',
        location: 'North Precinct',
      ),

      // Fire Services
      EmergencyContact(
        id: 'fire_dispatch',
        name: 'Fire & Rescue Services',
        role: 'Emergency Fire Line (Sample)',
        phone: '555-0101',
        category: ContactCategory.fire,
        availability: '24/7 Emergency',
        location: 'Central Fire Station #3',
        isPrimary: true,
      ),
      EmergencyContact(
        id: 'fire_station',
        name: 'Station #3 Duty Desk',
        role: 'Non-Emergency Fire Inspection (Sample)',
        phone: '555-0112',
        category: ContactCategory.fire,
        availability: 'Daily • 8:00 AM – 8:00 PM',
        location: '2.1 km from Main Gate',
      ),

      // Ambulance & Medical
      EmergencyContact(
        id: 'ambulance_dispatch',
        name: 'Ambulance & EMS',
        role: 'Emergency Medical Line (Sample)',
        phone: '555-0102',
        category: ContactCategory.ambulance,
        availability: '24/7 Emergency',
        location: 'District Medical Dispatch',
        isPrimary: true,
      ),
      EmergencyContact(
        id: 'school_nurse',
        name: 'Nurse A. Thomas (Sample)',
        role: 'Campus Medical Room',
        phone: '555-0125',
        category: ContactCategory.ambulance,
        availability: 'School Hours • 8:00 AM – 3:45 PM',
        location: 'Block A, Ground Floor',
      ),

      // School Administration
      EmergencyContact(
        id: 'admin_principal',
        name: 'Dr. M. Kapoor (Sample)',
        role: 'School Principal',
        phone: '555-0130',
        category: ContactCategory.administration,
        availability: 'Mon–Fri • 8:00 AM – 5:00 PM',
        location: 'Admin Wing, Room 101',
        isPrimary: true,
      ),
      EmergencyContact(
        id: 'admin_safety',
        name: 'Mr. S. Menon (Sample)',
        role: 'Campus Safety Coordinator',
        phone: '555-0131',
        category: ContactCategory.administration,
        availability: 'Mon–Sat • 7:30 AM – 5:30 PM',
        location: 'Block A, Security Desk',
      ),
      EmergencyContact(
        id: 'admin_reception',
        name: 'Main Reception Office',
        role: 'General & Parent Helpline (Sample)',
        phone: '555-0132',
        category: ContactCategory.administration,
        availability: 'Mon–Fri • 7:45 AM – 4:30 PM',
        location: 'Main Entrance Lobby',
      ),

      // Teachers
      EmergencyContact(
        id: 'teacher_homeroom',
        name: 'Ms. P. Rao (Sample)',
        role: 'Floor Warden — Block A',
        phone: '555-0140',
        category: ContactCategory.teacher,
        availability: 'School Hours • 8:00 AM – 3:30 PM',
        location: 'Room A-204',
      ),
      EmergencyContact(
        id: 'teacher_lab',
        name: 'Mr. D. Verma (Sample)',
        role: 'Science Lab Safety Lead',
        phone: '555-0141',
        category: ContactCategory.teacher,
        availability: 'School Hours • 8:00 AM – 3:30 PM',
        location: 'Block B, Lab 2',
      ),
      EmergencyContact(
        id: 'teacher_sports',
        name: 'Coach K. Iyer (Sample)',
        role: 'Outdoor Field & Drill Lead',
        phone: '555-0142',
        category: ContactCategory.teacher,
        availability: 'School Hours • 7:30 AM – 4:00 PM',
        location: 'North Playground Office',
      ),
    ];
  }
}
