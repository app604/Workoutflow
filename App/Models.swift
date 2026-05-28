import Foundation
import SwiftData

// MARK: - Domain enums

enum FitnessLevel: String, Codable, CaseIterable, Identifiable {
    case beginner, intermediate, advanced
    var id: String { rawValue }
    var title: String {
        switch self {
        case .beginner: return "Beginner"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        }
    }
    var blurb: String {
        switch self {
        case .beginner: return "New to training or returning after a break"
        case .intermediate: return "Train a few times a week, know the basics"
        case .advanced: return "Consistent training, looking to push harder"
        }
    }
}

enum Goal: String, Codable, CaseIterable, Identifiable {
    case weightLoss, muscleGain, maintain
    var id: String { rawValue }
    var title: String {
        switch self {
        case .weightLoss: return "Lose Weight"
        case .muscleGain: return "Build Muscle"
        case .maintain: return "Stay In Shape"
        }
    }
    var blurb: String {
        switch self {
        case .weightLoss: return "Burn calories with high-output sessions"
        case .muscleGain: return "Strength-focused volume and progression"
        case .maintain: return "Balanced routines to hold your form"
        }
    }
}

enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    case chest, back, legs, shoulders, arms, core
    var id: String { rawValue }
    var title: String {
        switch self {
        case .chest: return "Chest"
        case .back: return "Back"
        case .legs: return "Legs"
        case .shoulders: return "Shoulders"
        case .arms: return "Arms"
        case .core: return "Core"
        }
    }
}

/// Drives the line-figure technique animation.
enum MotionType: String, Codable {
    case push, squat, plank, jack, crunch, pull, lunge, raise
}

// MARK: - SwiftData models (USER data — empty on fresh install)

@Model
final class UserProfile {
    var levelRaw: String
    var goalRaw: String
    var displayName: String
    var onboardingDone: Bool
    var createdAt: Date

    init(level: FitnessLevel, goal: Goal, displayName: String = "Athlete") {
        self.levelRaw = level.rawValue
        self.goalRaw = goal.rawValue
        self.displayName = displayName
        self.onboardingDone = true
        self.createdAt = Date()
    }

    var level: FitnessLevel {
        get { FitnessLevel(rawValue: levelRaw) ?? .beginner }
        set { levelRaw = newValue.rawValue }
    }
    var goal: Goal {
        get { Goal(rawValue: goalRaw) ?? .maintain }
        set { goalRaw = newValue.rawValue }
    }
}

@Model
final class WorkoutSession {
    var title: String
    var date: Date
    var durationSeconds: Int
    var calories: Int
    var exerciseCount: Int
    var kind: String          // "Program" | "Custom" | "Exercise" | "HIIT"

    init(title: String, date: Date = Date(), durationSeconds: Int, calories: Int, exerciseCount: Int, kind: String) {
        self.title = title
        self.date = date
        self.durationSeconds = durationSeconds
        self.calories = calories
        self.exerciseCount = exerciseCount
        self.kind = kind
    }

    var durationMinutes: Int { max(1, durationSeconds / 60) }
}

@Model
final class BodyMeasurement {
    var date: Date
    var weightKg: Double
    var waistCm: Double
    var chestCm: Double
    var armCm: Double

    init(date: Date = Date(), weightKg: Double, waistCm: Double, chestCm: Double, armCm: Double) {
        self.date = date
        self.weightKg = weightKg
        self.waistCm = waistCm
        self.chestCm = chestCm
        self.armCm = armCm
    }
}

@Model
final class CustomWorkout {
    var name: String
    var createdAt: Date
    var exerciseIDs: [String]   // ids into the static ExerciseLibrary
    var workSeconds: Int
    var restSeconds: Int

    init(name: String, exerciseIDs: [String], workSeconds: Int = 40, restSeconds: Int = 20) {
        self.name = name
        self.createdAt = Date()
        self.exerciseIDs = exerciseIDs
        self.workSeconds = workSeconds
        self.restSeconds = restSeconds
    }
}
