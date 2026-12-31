import '../models/evacuation_plan.dart';
import 'repositories.dart';

/// Provides offline bundled school assembly points and emergency evacuation plans.
class EvacuationService implements EvacuationRepository {
  const EvacuationService();

  @override
  Future<List<AssemblyPoint>> fetchAssemblyPoints() async => getAssemblyPoints();

  @override
  Future<List<EvacuationPlan>> fetchEvacuationPlans() async => getEvacuationPlans();

  List<AssemblyPoint> getAssemblyPoints() {
    return const [
      AssemblyPoint(
        id: 'north_playground',
        name: 'North Playground',
        zoneLabel: 'Primary Zone',
        landmark: 'Adjacent to Main Gate & Security Desk',
        exitRoutes: ['Block A Stairs', 'Block B East Corridor', 'Main Walkway'],
        capacityHint: 'All classrooms (Blocks A & B)',
        isPrimary: true,
      ),
      AssemblyPoint(
        id: 'south_field',
        name: 'South Sports Field',
        zoneLabel: 'Secondary Zone',
        landmark: 'Open grass field near East Gate',
        exitRoutes: ['Block B Rear Exit', 'Science Wing Ramp'],
        capacityHint: 'Overflow when Main Gate is blocked',
      ),
      AssemblyPoint(
        id: 'main_auditorium',
        name: 'Main Auditorium',
        zoneLabel: 'Indoor Shelter',
        landmark: 'Ground Floor, Block C (windowless hall)',
        exitRoutes: ['Block C Interior Corridor', 'Central Lobby'],
        capacityHint: 'Severe weather / high-wind shelter',
        isIndoorShelter: true,
      ),
    ];
  }

  List<EvacuationPlan> getEvacuationPlans() {
    return const [
      EvacuationPlan(
        id: 'plan_fire',
        scenario: EvacuationScenario.fire,
        title: 'Fire Evacuation',
        shortLabel: 'Fire',
        summary:
            'Evacuate the building immediately using the nearest marked stairwell and gather at the primary assembly point.',
        destinationHint: 'Assemble at North Playground (Main Gate)',
        steps: [
          EvacuationStep(
            stepNumber: 1,
            title: 'Raise & Respond to Alarm',
            instruction:
                'Stop classroom activities immediately when the fire alarm sounds or smoke is noticed.',
            safetyTip: 'Never ignore an alarm — treat every alert as real.',
          ),
          EvacuationStep(
            stepNumber: 2,
            title: 'Leave Belongings Behind',
            instruction:
                'Line up quickly without collecting bags, books, or personal items. Teachers take the attendance roster.',
          ),
          EvacuationStep(
            stepNumber: 3,
            title: 'Check Doors & Stay Low',
            instruction:
                'Feel closed doors lightly with the back of your hand before opening. If smoke is present, stay low.',
            safetyTip: 'Do not open doors that feel hot to the touch.',
          ),
          EvacuationStep(
            stepNumber: 4,
            title: 'Use Nearest Marked Stairwell',
            instruction:
                'Walk calmly in single file along the designated green exit signs to the ground floor.',
            safetyTip: 'Never use elevators during a fire emergency.',
          ),
          EvacuationStep(
            stepNumber: 5,
            title: 'Move to Assembly Point',
            instruction:
                'Proceed away from the building to the North Playground (or South Sports Field if blocked).',
          ),
          EvacuationStep(
            stepNumber: 6,
            title: 'Complete Headcount & Wait',
            instruction:
                'Remain with your class group for attendance verification and wait for the official All-Clear signal.',
          ),
        ],
        keyReminders: [
          'Keep corridors, stairwells, and fire extinguisher stations clear.',
          'Assist younger students or anyone needing mobility support.',
          'Never re-enter the building until cleared by emergency responders.',
        ],
      ),
      EvacuationPlan(
        id: 'plan_earthquake',
        scenario: EvacuationScenario.earthquake,
        title: 'Earthquake Evacuation',
        shortLabel: 'Earthquake',
        summary:
            'Protect yourself during shaking first, then evacuate calmly to open outdoor ground once shaking stops.',
        destinationHint: 'Evacuate to open North Playground after shaking stops',
        steps: [
          EvacuationStep(
            stepNumber: 1,
            title: 'Drop, Cover & Hold On',
            instruction:
                'Drop to your hands and knees, take cover under a sturdy desk, and hold on until shaking stops.',
            safetyTip: 'Move away from windows, tall shelves, and ceiling lights.',
          ),
          EvacuationStep(
            stepNumber: 2,
            title: 'Stay Indoors Until Calm',
            instruction:
                'Do not run toward doorways or stairs while the building is actively shaking.',
          ),
          EvacuationStep(
            stepNumber: 3,
            title: 'Assess Immediate Hazards',
            instruction:
                'When shaking stops, check for injuries, fallen debris, glass, or damaged exits before moving.',
          ),
          EvacuationStep(
            stepNumber: 4,
            title: 'Evacuate Calmly to Open Ground',
            instruction:
                'Follow your teacher out using stairs only, watching carefully for cracks or loose overhead fixtures.',
            safetyTip: 'Stay clear of trees, power lines, and outer walls.',
          ),
          EvacuationStep(
            stepNumber: 5,
            title: 'Headcount & Aftershock Watch',
            instruction:
                'Gather at the North Playground, report missing persons immediately, and stay alert for aftershocks.',
          ),
        ],
        keyReminders: [
          'Watch your step for broken glass and shifted furniture.',
          'Keep emergency lanes open for rescue vehicles.',
          'Wait for building inspection before returning indoors.',
        ],
      ),
      EvacuationPlan(
        id: 'plan_weather',
        scenario: EvacuationScenario.weather,
        title: 'Severe Weather Shelter',
        shortLabel: 'Weather',
        summary:
            'Move students away from glass and open courtyards into the interior Ground Floor shelter area.',
        destinationHint: 'Shelter inside Main Auditorium (Block C)',
        steps: [
          EvacuationStep(
            stepNumber: 1,
            title: 'Monitor Weather Advisory',
            instruction:
                'Listen for campus announcements about heavy storms, lightning, or high-wind warnings.',
          ),
          EvacuationStep(
            stepNumber: 2,
            title: 'Close Windows & Secure Doors',
            instruction:
                'Staff close windows, blinds, and exterior doors and turn off non-essential equipment.',
          ),
          EvacuationStep(
            stepNumber: 3,
            title: 'Move to Interior Shelter',
            instruction:
                'Escort students from upper floors and outdoor fields into the Ground Floor Main Auditorium.',
            safetyTip: 'Avoid metal poles, trees, and open balconies during lightning.',
          ),
          EvacuationStep(
            stepNumber: 4,
            title: 'Take Attendance Inside',
            instruction:
                'Seat class groups calmly away from doorways and complete a full headcount.',
          ),
          EvacuationStep(
            stepNumber: 5,
            title: 'Hold Until Official All-Clear',
            instruction:
                'Remain inside the shelter until school leadership confirms conditions are safe.',
          ),
        ],
        keyReminders: [
          'Keep flashlights and first-aid supplies accessible.',
          'Do not walk through standing floodwater on campus.',
          'Follow staff announcements before dismissing classes.',
        ],
      ),
      EvacuationPlan(
        id: 'plan_lockdown',
        scenario: EvacuationScenario.lockdown,
        title: 'Campus Lockdown',
        shortLabel: 'Lockdown',
        summary:
            'Shelter in place inside a locked, darkened room out of sight until emergency officials issue an All-Clear.',
        destinationHint: 'Remain inside nearest secure classroom',
        steps: [
          EvacuationStep(
            stepNumber: 1,
            title: 'Clear Hallways Immediately',
            instruction:
                'Bring any nearby students into the closest classroom or secure interior room right away.',
          ),
          EvacuationStep(
            stepNumber: 2,
            title: 'Lock & Secure All Doors',
            instruction:
                'Lock classroom doors, close windows, draw blinds, and turn off room lights.',
          ),
          EvacuationStep(
            stepNumber: 3,
            title: 'Move Out of Sight',
            instruction:
                'Gather quietly against an interior wall away from doors and glass panels.',
            safetyTip: 'Keep all devices on silent mode — no vibration or flashes.',
          ),
          EvacuationStep(
            stepNumber: 4,
            title: 'Stay Silent & Track Attendance',
            instruction:
                'Keep calm, remain silent, and quietly note any missing or extra students.',
          ),
          EvacuationStep(
            stepNumber: 5,
            title: 'Wait for Verified All-Clear',
            instruction:
                'Do not open the door for anyone until authorized responders or administration confirm it is safe.',
          ),
        ],
        keyReminders: [
          'Never unlock doors in response to unverified knocks or calls.',
          'Keep emergency exits blocked only if instructed by protocol.',
          'Follow official law enforcement instructions during release.',
        ],
      ),
    ];
  }
}
