import SwiftUI
import SwiftData

@main
struct LineWorkoutFlowApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
                .tint(Palette.accent)
        }
        .modelContainer(for: [UserProfile.self, WorkoutSession.self, BodyMeasurement.self, CustomWorkout.self])
    }
}
