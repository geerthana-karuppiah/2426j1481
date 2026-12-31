import '../models/safety_guide.dart';
import 'repositories.dart';

/// Provides offline bundled safety guidance for fire, earthquake, flood,
/// severe weather, and other common school emergencies.
class GuideService implements GuideRepository {
  const GuideService();

  @override
  Future<List<SafetyGuide>> fetchGuides() async => getGuides();

  List<SafetyGuide> getGuides() {
    return const [
      SafetyGuide(
        id: 'guide_fire',
        category: GuideCategory.fire,
        title: 'Fire Safety & Evacuation',
        summary:
            'Immediate response steps for smoke, fire alarms, or visible flames inside campus buildings.',
        doSteps: [
          'Pull the nearest fire alarm or notify staff immediately.',
          'Stop classroom work and leave bags or personal belongings behind.',
          'Check closed doors with the back of your hand before opening.',
          'Stay low beneath smoke and move calmly along marked green exit signs.',
          'Gather at the North Playground assembly point for headcount.',
        ],
        dontSteps: [
          'Never use elevators during a fire alarm.',
          'Do not open doors that feel hot or show smoke around the edges.',
          'Never re-enter the building until emergency responders give the All-Clear.',
        ],
        emergencyNote:
            'If clothing catches fire: Stop, Drop, Cover your face, and Roll to extinguish flames.',
        readMinutes: 2,
      ),
      SafetyGuide(
        id: 'guide_earthquake',
        category: GuideCategory.earthquake,
        title: 'Earthquake Response',
        summary:
            'Protect yourself during shaking using Drop, Cover, and Hold On, then evacuate safely afterward.',
        doSteps: [
          'Drop to your hands and knees before shaking knocks you down.',
          'Take cover under a sturdy desk or table and protect your head and neck.',
          'Hold on firmly until shaking stops completely.',
          'Once shaking ends, exit calmly via stairs to open outdoor ground.',
          'Watch for fallen debris, cracked walls, and aftershocks.',
        ],
        dontSteps: [
          'Do not run outdoors or stand in doorways while shaking continues.',
          'Stay away from windows, glass partitions, tall shelves, and ceiling lights.',
          'Avoid trees, power lines, and exterior walls once outside.',
        ],
        emergencyNote:
            'If outdoors when shaking begins, move to a clear open area and stay crouched until shaking stops.',
        readMinutes: 2,
      ),
      SafetyGuide(
        id: 'guide_flood',
        category: GuideCategory.flood,
        title: 'Flood & Heavy Waterlogging',
        summary:
            'Steps to stay safe during campus flooding, blocked drains, or flash-flood alerts.',
        doSteps: [
          'Move students immediately from basements and ground-floor rooms to higher levels.',
          'Turn off non-essential electrical equipment only if safe and dry to do so.',
          'Listen to administration updates and keep attendance rosters together.',
          'Follow designated elevated walkways and dry exit corridors.',
          'Wait for official clearance before leaving campus or dismissing buses.',
        ],
        dontSteps: [
          'Never walk, wade, or play in moving or knee-deep floodwater.',
          'Do not touch wet electrical switches, outlets, or fallen cables.',
          'Avoid driving school vehicles through flooded roads or underpasses.',
        ],
        emergencyNote:
            'Floodwater can hide open drains, sharp debris, and live electrical hazards — treat all standing water as unsafe.',
        readMinutes: 2,
      ),
      SafetyGuide(
        id: 'guide_weather',
        category: GuideCategory.weather,
        title: 'Severe Weather & Storms',
        summary:
            'Safety protocol for lightning, thunderstorms, cyclones, heatwaves, and high winds.',
        doSteps: [
          'Move everyone inside immediately when thunder, lightning, or high winds approach.',
          'Close windows and blinds, and relocate classes to the Block C interior shelter if advised.',
          'During extreme heat, keep students hydrated and move outdoor activities indoors.',
          'Keep flashlights, drinking water, and first-aid kits ready during storm warnings.',
          'Release students only after leadership confirms safe travel conditions.',
        ],
        dontSteps: [
          'Do not shelter under tall isolated trees, metal poles, or open dugouts during lightning.',
          'Keep students away from glass windows and skylights during high winds.',
          'Do not use wired electronics plugged into wall outlets during active lightning.',
        ],
        emergencyNote:
            'Follow the 30-30 rule for lightning: stay indoors for at least 30 minutes after the last thunderclap.',
        readMinutes: 2,
      ),
      SafetyGuide(
        id: 'guide_medical',
        category: GuideCategory.medical,
        title: 'Medical Emergency & First Aid',
        summary:
            'Calm, structured first steps for injuries, fainting, allergic reactions, or sudden illness.',
        doSteps: [
          'Ensure the surrounding area is safe and clear bystanders away.',
          'Alert the school nurse/medical room (Block A, Ground Floor) and front office right away.',
          'Stay with the injured or unwell student and offer calm reassurance.',
          'Provide basic first aid only within your training (e.g., direct pressure for minor bleeding).',
          'Note the exact time, symptoms, and actions taken to brief responders.',
        ],
        dontSteps: [
          'Do not move someone with a suspected head, neck, or spinal injury unless in immediate danger.',
          'Never give food, water, or medication unless explicitly authorized by medical guidance.',
          'Do not leave an unconscious or distressed student alone.',
        ],
        emergencyNote:
            'For severe breathing trouble, chest pain, heavy bleeding, or unresponsiveness, contact emergency services immediately.',
        readMinutes: 3,
      ),
      SafetyGuide(
        id: 'guide_lockdown',
        category: GuideCategory.security,
        title: 'Campus Lockdown Protocol',
        summary:
            'Shelter-in-place guidance when an external or internal security threat requires securing rooms.',
        doSteps: [
          'Move nearby students from hallways or courtyards into the closest secure room.',
          'Lock doors, close windows, draw blinds, and turn off classroom lights.',
          'Silence all phones and devices (disable vibrate and screen alerts).',
          'Keep everyone seated quietly out of sight against an interior wall.',
          'Wait for official verification from law enforcement or administration.',
        ],
        dontSteps: [
          'Do not open locked doors for unverified knocks, voices, or calls.',
          'Avoid peeking through door windows or sending unverified rumors on chat apps.',
          'Never trigger the fire alarm unless there is an actual confirmed fire.',
        ],
        emergencyNote:
            'Authorized responders will always unlock rooms or announce a verified All-Clear code.',
        readMinutes: 2,
      ),
      SafetyGuide(
        id: 'guide_chemical_spill',
        category: GuideCategory.other,
        title: 'Science Lab & Chemical Spill',
        summary:
            'Safe containment and evacuation steps for laboratory spills, fumes, or broken glassware.',
        doSteps: [
          'Notify the lab instructor immediately and stop all experiments.',
          'Move students calmly upwind and out of the lab into a ventilated corridor.',
          'If skin or eyes are exposed, rinse continuously at the eyewash or safety shower.',
          'Restrict room entry until trained staff or emergency crews handle cleanup.',
        ],
        dontSteps: [
          'Never attempt to wipe up unknown or hazardous chemical spills yourself.',
          'Do not inhale fumes, mix cleaning agents, or pick up broken glass bare-handed.',
        ],
        emergencyNote:
            'Keep the lab Safety Data Sheets (SDS) binder accessible near the instructor desk.',
        readMinutes: 2,
      ),
      SafetyGuide(
        id: 'guide_power_outage',
        category: GuideCategory.other,
        title: 'Power Outage & Elevator Safety',
        summary:
            'Maintain calm visibility and clear movement during sudden blackouts or stuck elevators.',
        doSteps: [
          'Keep students seated calmly while emergency lighting activates.',
          'Use flashlights or phone lights instead of open flames.',
          'Report stuck elevators immediately using the emergency intercom button.',
          'Guide classes out slowly using lighted stairwells if evacuation is announced.',
        ],
        dontSteps: [
          'Never use candles or lighters anywhere inside the school.',
          'Do not try to pry open stuck elevator doors — wait for trained technicians.',
        ],
        emergencyNote:
            'Emergency exit signs and stairwells should always stay unobstructed for low-visibility evacuations.',
        readMinutes: 1,
      ),
    ];
  }
}
