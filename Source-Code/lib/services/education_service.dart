import '../models/safety_lesson.dart';
import 'repositories.dart';

/// Offline bundled library of simple, illustrated school safety lessons.
class EducationService implements EducationRepository {
  const EducationService();

  @override
  Future<List<SafetyLesson>> fetchLessons() async => getLessons();

  List<SafetyLesson> getLessons() {
    return const [
      SafetyLesson(
        id: 'lesson_gobag',
        category: LessonCategory.preparedness,
        illustration: LessonIllustrationType.backpack,
        title: 'Pack a Classroom Go-Bag',
        summary:
            'Keep essential emergency items together near the classroom exit for quick evacuation.',
        audience: 'Teachers & Staff',
        durationMinutes: 3,
        steps: [
          'Place the latest printed attendance roster and contact cards inside a waterproof folder.',
          'Add a compact first-aid pouch with bandages, antiseptic wipes, and gloves.',
          'Include a working flashlight, spare batteries, and a safety whistle.',
          'Store bottled water and emergency marker tags, then review supplies every month.',
        ],
        quickTip:
            'Hang the go-bag in the same bright-colored spot so substitute teachers can spot it instantly.',
      ),
      SafetyLesson(
        id: 'lesson_exit_signs',
        category: LessonCategory.campus,
        illustration: LessonIllustrationType.exitSign,
        title: 'Read Exit & Safety Signs',
        summary:
            'Learn what glowing green exits, red fire markers, and assembly zone signs mean on campus.',
        audience: 'All Students',
        durationMinutes: 2,
        steps: [
          'Look for green running-person signs — they always point toward the nearest safe exit.',
          'Notice red square signs marking fire alarms, hoses, and extinguishers.',
          'Check yellow triangle warnings for wet floors, stairs, or electrical hazards.',
          'Spot the blue assembly point sign outside so you know where your class gathers.',
        ],
        quickTip:
            'Whenever you enter a new classroom or lab, take 5 seconds to spot the closest two exits.',
      ),
      SafetyLesson(
        id: 'lesson_minor_cuts',
        category: LessonCategory.firstAid,
        illustration: LessonIllustrationType.firstAid,
        title: 'Basic Cut & Scrape Care',
        summary:
            'Simple hygiene-first steps to handle small playground scrapes before seeing the school nurse.',
        audience: 'Everyone',
        durationMinutes: 3,
        steps: [
          'Stay calm and help the injured student sit down in a clean area.',
          'Notify the nearest teacher or school medical room right away.',
          'Rinse minor scrapes gently under clean running water.',
          'Cover cleanly with a sterile bandage using gloves if helping someone else.',
        ],
        quickTip:
            'Never touch another person’s blood directly — ask a trained adult or use disposable gloves.',
      ),
      SafetyLesson(
        id: 'lesson_bus_safety',
        category: LessonCategory.commute,
        illustration: LessonIllustrationType.bus,
        title: 'Safe Bus & Road Crossing',
        summary:
            'Everyday habits for waiting at stops, riding the school bus, and crossing streets safely.',
        audience: 'All Students',
        durationMinutes: 3,
        steps: [
          'Stand at least two big steps back from the curb while waiting for the bus.',
          'Wait for the bus to stop completely and doors to open before lining up.',
          'Keep aisles clear, stay seated, and keep hands and heads inside windows.',
          'Cross only at marked crosswalks after looking left, right, and left again.',
        ],
        quickTip:
            'Make eye contact with the driver before stepping in front of a stopped bus.',
      ),
      SafetyLesson(
        id: 'lesson_digital_safety',
        category: LessonCategory.digital,
        illustration: LessonIllustrationType.lock,
        title: 'Stay Safe Online at School',
        summary:
            'Protect passwords, personal details, and respect classmates while using school devices.',
        audience: 'All Students',
        durationMinutes: 3,
        steps: [
          'Never share your password, home address, phone number, or school schedule publicly.',
          'Log out of shared computer lab tablets and desktops when class ends.',
          'Think before clicking unfamiliar links or downloading unknown files.',
          'Tell a trusted teacher or parent immediately if a message feels unkind or suspicious.',
        ],
        quickTip:
            'Save screenshots before blocking harmful messages so adults can help resolve the issue.',
      ),
      SafetyLesson(
        id: 'lesson_buddy_system',
        category: LessonCategory.personal,
        illustration: LessonIllustrationType.buddy,
        title: 'Use the Buddy System',
        summary:
            'Stay accounted for during field trips, assemblies, and emergency drills by pairing up.',
        audience: 'All Students',
        durationMinutes: 2,
        steps: [
          'Pair with your assigned partner before leaving the classroom.',
          'Walk together to exits, restrooms, or activity areas and never wander alone.',
          'Tell your teacher immediately if you cannot see your buddy.',
          'Line up side by side at the assembly point so headcounts finish faster.',
        ],
        quickTip:
            'If someone needs extra mobility help, pair two helpers and notify the teacher.',
      ),
      SafetyLesson(
        id: 'lesson_hydration',
        category: LessonCategory.preparedness,
        illustration: LessonIllustrationType.hydration,
        title: 'Heatwave & Hydration Habits',
        summary:
            'Prevent dehydration and heat exhaustion during sunny sports periods and hot afternoons.',
        audience: 'Everyone',
        durationMinutes: 2,
        steps: [
          'Carry a refillable water bottle and take small sips throughout the school day.',
          'Wear light caps or stay in shaded zones during peak midday heat.',
          'Take short rest breaks during outdoor games and physical education.',
          'Alert a teacher right away if you feel dizzy, very tired, or have a headache.',
        ],
        quickTip:
            'Don’t wait until you feel very thirsty — regular water breaks keep you sharp and safe.',
      ),
      SafetyLesson(
        id: 'lesson_report_hazard',
        category: LessonCategory.campus,
        illustration: LessonIllustrationType.alert,
        title: 'Spot & Report Campus Hazards',
        summary:
            'Help keep everyone safe by noticing loose wires, wet floors, or broken locks early.',
        audience: 'Everyone',
        durationMinutes: 2,
        steps: [
          'Stop before walking into spills, glass, fallen branches, or open wiring.',
          'Keep classmates safely back from the hazard area.',
          'Report the exact building, floor, and room to a teacher or office staff.',
          'Follow temporary barrier tape or rerouting signs until repairs are finished.',
        ],
        quickTip:
            'Saying something early prevents small maintenance issues from becoming real emergencies.',
      ),
    ];
  }
}
