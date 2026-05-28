import Foundation

// MARK: - Static catalog content (read-only app content, not user data)

struct Exercise: Identifiable, Hashable {
    let id: String
    let name: String
    let group: MuscleGroup
    let motion: MotionType
    let equipment: String
    let kcalPerMin: Double
    let cue: String              // one-line technique cue
    let steps: [String]          // step-by-step instructions
}

struct Program: Identifiable, Hashable {
    let id: String
    let name: String
    let goal: Goal
    let level: FitnessLevel
    let summary: String
    let rounds: Int
    let workSeconds: Int
    let restSeconds: Int
    let exerciseIDs: [String]
}

enum AchievementKind {
    case sessions(Int)
    case streak(Int)
    case totalCalories(Int)
    case totalMinutes(Int)
    case singleSessionMinutes(Int)
    case measurementsLogged(Int)
}

struct Achievement: Identifiable {
    let id: String
    let title: String
    let detail: String
    let kind: AchievementKind
}

enum ExerciseLibrary {
    static let all: [Exercise] = [
        // CHEST
        Exercise(id: "push_up", name: "Push-Up", group: .chest, motion: .push, equipment: "Bodyweight", kcalPerMin: 8,
                 cue: "Elbows at 45°, body in one line",
                 steps: ["Set hands slightly wider than shoulders.",
                         "Brace your core and keep hips level.",
                         "Lower until elbows reach 90 degrees.",
                         "Drive back up without locking out hard."]),
        Exercise(id: "incline_push", name: "Incline Push-Up", group: .chest, motion: .push, equipment: "Bench / Box", kcalPerMin: 7,
                 cue: "Hands elevated, easier on shoulders",
                 steps: ["Place hands on a stable raised surface.",
                         "Walk feet back to a straight plank line.",
                         "Lower chest toward the edge with control.",
                         "Press up and squeeze the chest."]),
        Exercise(id: "diamond_push", name: "Diamond Push-Up", group: .chest, motion: .push, equipment: "Bodyweight", kcalPerMin: 9,
                 cue: "Hands together, triceps and inner chest",
                 steps: ["Form a diamond with index fingers and thumbs.",
                         "Keep elbows tucked close to the ribs.",
                         "Lower slowly until chest meets hands.",
                         "Extend fully at the top."]),
        Exercise(id: "chest_dip", name: "Chest Dip", group: .chest, motion: .push, equipment: "Parallel Bars", kcalPerMin: 9,
                 cue: "Lean forward to bias the chest",
                 steps: ["Support yourself on parallel bars, arms locked.",
                         "Lean the torso slightly forward.",
                         "Lower until shoulders sit below elbows.",
                         "Press back up to the start."]),

        // BACK
        Exercise(id: "superman", name: "Superman Hold", group: .back, motion: .raise, equipment: "Bodyweight", kcalPerMin: 5,
                 cue: "Lift chest and thighs off the floor",
                 steps: ["Lie face down, arms extended ahead.",
                         "Lift arms, chest and legs together.",
                         "Hold and squeeze the lower back.",
                         "Lower with control, no bouncing."]),
        Exercise(id: "pull_up", name: "Pull-Up", group: .back, motion: .pull, equipment: "Bar", kcalPerMin: 10,
                 cue: "Pull elbows down, not just up",
                 steps: ["Hang from the bar, hands shoulder-width.",
                         "Set the shoulders down and back.",
                         "Pull until chin clears the bar.",
                         "Lower under control to a full hang."]),
        Exercise(id: "inverted_row", name: "Inverted Row", group: .back, motion: .pull, equipment: "Low Bar", kcalPerMin: 8,
                 cue: "Squeeze shoulder blades together",
                 steps: ["Set a bar at hip height and hang underneath.",
                         "Keep the body rigid from head to heel.",
                         "Pull the chest toward the bar.",
                         "Lower slowly to full arm extension."]),
        Exercise(id: "reverse_fly", name: "Reverse Snow Angel", group: .back, motion: .raise, equipment: "Bodyweight", kcalPerMin: 5,
                 cue: "Sweep arms along the floor",
                 steps: ["Lie face down with arms by your sides.",
                         "Raise the chest slightly off the floor.",
                         "Sweep arms overhead, then back.",
                         "Keep thumbs up the whole arc."]),

        // LEGS
        Exercise(id: "bodyweight_squat", name: "Air Squat", group: .legs, motion: .squat, equipment: "Bodyweight", kcalPerMin: 8,
                 cue: "Knees track over toes, chest tall",
                 steps: ["Stand with feet shoulder-width apart.",
                         "Push hips back and bend the knees.",
                         "Descend until thighs are parallel.",
                         "Drive through the heels to stand."]),
        Exercise(id: "lunge", name: "Forward Lunge", group: .legs, motion: .lunge, equipment: "Bodyweight", kcalPerMin: 8,
                 cue: "Step long, drop the back knee",
                 steps: ["Step forward into a long stance.",
                         "Lower until both knees hit 90 degrees.",
                         "Keep the front knee over the ankle.",
                         "Push back to standing and switch sides."]),
        Exercise(id: "jump_squat", name: "Jump Squat", group: .legs, motion: .squat, equipment: "Bodyweight", kcalPerMin: 11,
                 cue: "Explode up, land soft",
                 steps: ["Drop into a quarter to half squat.",
                         "Explode upward into a jump.",
                         "Reach full extension in the air.",
                         "Land softly and absorb into the next rep."]),
        Exercise(id: "wall_sit", name: "Wall Sit", group: .legs, motion: .squat, equipment: "Wall", kcalPerMin: 6,
                 cue: "Thighs parallel, hold the burn",
                 steps: ["Press your back flat against a wall.",
                         "Slide down until thighs are parallel.",
                         "Keep knees stacked over ankles.",
                         "Hold steady and breathe."]),

        // SHOULDERS
        Exercise(id: "pike_push", name: "Pike Push-Up", group: .shoulders, motion: .push, equipment: "Bodyweight", kcalPerMin: 8,
                 cue: "Hips high, head between hands",
                 steps: ["Start in a downward-dog pike position.",
                         "Bend elbows to lower the crown of the head.",
                         "Keep hips stacked high over the hands.",
                         "Press back up to full extension."]),
        Exercise(id: "lateral_raise", name: "Lateral Raise", group: .shoulders, motion: .raise, equipment: "Dumbbells", kcalPerMin: 6,
                 cue: "Lead with the elbows, soft bend",
                 steps: ["Hold a weight in each hand by your sides.",
                         "Raise arms out to shoulder height.",
                         "Lead the movement with your elbows.",
                         "Lower slowly under control."]),
        Exercise(id: "front_raise", name: "Front Raise", group: .shoulders, motion: .raise, equipment: "Dumbbells", kcalPerMin: 6,
                 cue: "Raise to eye level, no swinging",
                 steps: ["Hold weights in front of your thighs.",
                         "Raise arms straight to eye level.",
                         "Pause briefly at the top.",
                         "Lower with control, core braced."]),
        Exercise(id: "shoulder_tap", name: "Plank Shoulder Tap", group: .shoulders, motion: .plank, equipment: "Bodyweight", kcalPerMin: 7,
                 cue: "Hold a plank, minimise hip sway",
                 steps: ["Hold a high plank, hands under shoulders.",
                         "Tap one hand to the opposite shoulder.",
                         "Keep the hips as still as possible.",
                         "Alternate sides at a steady pace."]),

        // ARMS
        Exercise(id: "tricep_dip", name: "Bench Tricep Dip", group: .arms, motion: .push, equipment: "Bench", kcalPerMin: 7,
                 cue: "Elbows back, not flared",
                 steps: ["Sit on a bench, hands gripping the edge.",
                         "Slide your hips off the bench.",
                         "Bend elbows to lower straight down.",
                         "Press through the palms to rise."]),
        Exercise(id: "biceps_curl", name: "Biceps Curl", group: .arms, motion: .raise, equipment: "Dumbbells", kcalPerMin: 6,
                 cue: "Elbows pinned to your sides",
                 steps: ["Hold a weight in each hand, palms forward.",
                         "Curl the weights toward the shoulders.",
                         "Keep elbows fixed against the ribs.",
                         "Lower slowly to a full stretch."]),
        Exercise(id: "hammer_curl", name: "Hammer Curl", group: .arms, motion: .raise, equipment: "Dumbbells", kcalPerMin: 6,
                 cue: "Neutral grip, thumbs up",
                 steps: ["Hold weights with a neutral grip.",
                         "Curl upward keeping thumbs pointing up.",
                         "Squeeze at the top of the rep.",
                         "Lower under control."]),
        Exercise(id: "close_push", name: "Close-Grip Push-Up", group: .arms, motion: .push, equipment: "Bodyweight", kcalPerMin: 8,
                 cue: "Hands narrow, elbows tight",
                 steps: ["Set hands inside shoulder width.",
                         "Keep elbows brushing the ribcage.",
                         "Lower the chest with control.",
                         "Press up to lock out the triceps."]),

        // CORE
        Exercise(id: "plank", name: "Forearm Plank", group: .core, motion: .plank, equipment: "Bodyweight", kcalPerMin: 5,
                 cue: "Straight line, glutes engaged",
                 steps: ["Rest on forearms and toes.",
                         "Stack elbows under the shoulders.",
                         "Squeeze glutes and brace the abs.",
                         "Hold a flat line, breathe steadily."]),
        Exercise(id: "crunch", name: "Crunch", group: .core, motion: .crunch, equipment: "Bodyweight", kcalPerMin: 6,
                 cue: "Curl the ribs toward the hips",
                 steps: ["Lie on your back, knees bent.",
                         "Curl the shoulders off the floor.",
                         "Exhale and squeeze the abs.",
                         "Lower slowly without resting fully."]),
        Exercise(id: "mountain_climber", name: "Mountain Climber", group: .core, motion: .jack, equipment: "Bodyweight", kcalPerMin: 10,
                 cue: "Fast knees, stable shoulders",
                 steps: ["Start in a high plank position.",
                         "Drive one knee toward the chest.",
                         "Switch legs quickly and rhythmically.",
                         "Keep hips low and shoulders steady."]),
        Exercise(id: "leg_raise", name: "Lying Leg Raise", group: .core, motion: .crunch, equipment: "Bodyweight", kcalPerMin: 6,
                 cue: "Press low back into the floor",
                 steps: ["Lie flat with legs extended.",
                         "Keep the lower back pressed down.",
                         "Raise straight legs to vertical.",
                         "Lower slowly without touching down."]),

        // CARDIO / FULL BODY (core motion jack)
        Exercise(id: "jumping_jack", name: "Jumping Jack", group: .legs, motion: .jack, equipment: "Bodyweight", kcalPerMin: 9,
                 cue: "Light feet, full arm sweep",
                 steps: ["Stand tall, feet together, arms down.",
                         "Jump feet wide as arms sweep overhead.",
                         "Jump back to the start position.",
                         "Keep a quick, light rhythm."]),
        Exercise(id: "burpee", name: "Burpee", group: .legs, motion: .jack, equipment: "Bodyweight", kcalPerMin: 13,
                 cue: "Chest to floor, jump at the top",
                 steps: ["Drop into a squat and plant your hands.",
                         "Kick back to a plank, lower the chest.",
                         "Jump the feet back to the hands.",
                         "Explode up into a jump."]),
        Exercise(id: "high_knees", name: "High Knees", group: .legs, motion: .jack, equipment: "Bodyweight", kcalPerMin: 11,
                 cue: "Knees to hip height, fast",
                 steps: ["Run in place lifting knees high.",
                         "Drive the knees to hip height.",
                         "Pump the arms in rhythm.",
                         "Stay light on the balls of the feet."]),
    ]

    static func byID(_ id: String) -> Exercise? { all.first { $0.id == id } }
    static func byIDs(_ ids: [String]) -> [Exercise] { ids.compactMap { byID($0) } }
    static func group(_ g: MuscleGroup) -> [Exercise] { all.filter { $0.group == g } }
}

enum ProgramLibrary {
    static let all: [Program] = [
        Program(id: "lean_burn", name: "Lean Burn", goal: .weightLoss, level: .beginner,
                summary: "Full-body intervals that keep the heart rate up and the calories moving.",
                rounds: 3, workSeconds: 40, restSeconds: 20,
                exerciseIDs: ["jumping_jack", "bodyweight_squat", "mountain_climber", "incline_push", "high_knees"]),
        Program(id: "fat_furnace", name: "Fat Furnace HIIT", goal: .weightLoss, level: .intermediate,
                summary: "High-intensity circuits built to torch energy in a short window.",
                rounds: 4, workSeconds: 35, restSeconds: 15,
                exerciseIDs: ["burpee", "jump_squat", "mountain_climber", "high_knees", "push_up"]),
        Program(id: "iron_base", name: "Iron Base", goal: .muscleGain, level: .beginner,
                summary: "Foundational strength volume across the major pushing and pulling patterns.",
                rounds: 3, workSeconds: 45, restSeconds: 30,
                exerciseIDs: ["push_up", "inverted_row", "bodyweight_squat", "pike_push", "plank"]),
        Program(id: "hypertrophy_split", name: "Upper Power", goal: .muscleGain, level: .advanced,
                summary: "Dense upper-body work for chest, back and arms under longer tension.",
                rounds: 4, workSeconds: 50, restSeconds: 30,
                exerciseIDs: ["diamond_push", "pull_up", "chest_dip", "biceps_curl", "lateral_raise"]),
        Program(id: "steady_form", name: "Steady Form", goal: .maintain, level: .beginner,
                summary: "A balanced routine to hold strength, mobility and conditioning.",
                rounds: 2, workSeconds: 40, restSeconds: 25,
                exerciseIDs: ["bodyweight_squat", "push_up", "superman", "plank", "lunge"]),
        Program(id: "endurance_loop", name: "Endurance Loop", goal: .maintain, level: .intermediate,
                summary: "Longer circuits that build work capacity and staying power.",
                rounds: 5, workSeconds: 45, restSeconds: 15,
                exerciseIDs: ["high_knees", "lunge", "shoulder_tap", "jumping_jack", "wall_sit"]),
    ]

    static func byID(_ id: String) -> Program? { all.first { $0.id == id } }
    static func forGoal(_ goal: Goal) -> [Program] { all.filter { $0.goal == goal } }
}

extension Program {
    /// Total active seconds (excludes inter-round rest before the first exercise).
    var estimatedSeconds: Int {
        rounds * exerciseIDs.count * (workSeconds + restSeconds)
    }
    var estimatedCalories: Int {
        let mins = Double(rounds * exerciseIDs.count) * Double(workSeconds) / 60.0
        let avgKcal = ExerciseLibrary.byIDs(exerciseIDs).map { $0.kcalPerMin }.reduce(0, +)
            / Double(max(1, exerciseIDs.count))
        return Int((mins * avgKcal).rounded())
    }
}

enum AchievementCatalog {
    static let all: [Achievement] = [
        Achievement(id: "first_step", title: "First Rep", detail: "Finish your first workout", kind: .sessions(1)),
        Achievement(id: "five_sessions", title: "Getting Going", detail: "Complete 5 workouts", kind: .sessions(5)),
        Achievement(id: "ten_sessions", title: "Committed", detail: "Complete 15 workouts", kind: .sessions(15)),
        Achievement(id: "streak_3", title: "On A Roll", detail: "Hit a 3-day streak", kind: .streak(3)),
        Achievement(id: "streak_7", title: "Week Strong", detail: "Hit a 7-day streak", kind: .streak(7)),
        Achievement(id: "cal_1000", title: "Calorie Crusher", detail: "Burn 1,000 calories total", kind: .totalCalories(1000)),
        Achievement(id: "min_120", title: "Time Banked", detail: "Log 120 active minutes", kind: .totalMinutes(120)),
        Achievement(id: "long_session", title: "Deep Work", detail: "Finish a 30-minute session", kind: .singleSessionMinutes(30)),
        Achievement(id: "tracker", title: "Self Aware", detail: "Log 3 body measurements", kind: .measurementsLogged(3)),
    ]
}
