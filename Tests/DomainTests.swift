import Foundation

@main struct DomainTests {
    @MainActor static func main() throws {
        let c = TrainingCalendar.calendar
        func date(_ value: String) -> Date {
            let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd HH:mm"; f.timeZone = c.timeZone
            return f.date(from: value)!
        }
        let now = date("2026-11-11 12:00")
        let week = TrainingCalendar.weekDays(containing: now)
        assert(c.component(.weekday, from: week[0]) == 2)
        assert(c.isDate(week[6], inSameDayAs: date("2026-11-15 12:00")))
        func session(_ stamp: String) -> Session { Session(workoutID: "tennis", name: "Tênis", startedAt: date(stamp), finishedAt: date(stamp), durationMinutes: 60) }
        let previous = ["2026-11-02 12:00","2026-11-03 12:00","2026-11-04 12:00","2026-11-06 12:00"].map(session)
        assert(TrainingCalendar.streak(previous, goal: 4, now: now) == 1, "Unfinished current week must preserve last week's streak")
        assert(TrainingCalendar.streak(previous + [session("2026-11-09 12:00"),session("2026-11-09 18:00")], goal: 4, now: now) == 1)
        let boundary = c.dateInterval(of: .weekOfYear, for: now)!
        assert(TrainingCalendar.trainingDays([session("2026-11-08 23:59"), session("2026-11-09 00:00"), session("2026-11-16 00:00")], in: boundary).count == 1)
        assert(TrainingCalendar.streak(previous, goal: 4, now: date("2026-11-18 12:00")) == 0, "Missed full week breaks streak")
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("ritmo-tests-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: tmp) }
        let store = TrainingStore(directory: tmp)
        let workout = store.data.workouts.first { $0.id == "upper" }!
        store.start(workout)
        let id = store.data.active!.id
        store.start(Seed.workouts[2])
        assert(store.data.active!.id == id, "Starting another workout must preserve the active session")
        let e = workout.exercises[0]
        store.updateEntry(e.id, 0) { $0.weight = "6,5"; $0.reps = "10" }
        store.toggle(e, 0)
        let reloaded = TrainingStore(directory: tmp)
        assert(reloaded.entry(e.id,0).weight == "6,5" && reloaded.entry(e.id,0).completed)
        assert(reloaded.data.restDeadline != nil)
        reloaded.finish(minutes: 38)
        assert(reloaded.data.active == nil && reloaded.data.history.count == 1 && reloaded.data.restDeadline == nil)
        reloaded.start(workout)
        assert(reloaded.entry(e.id,0).weight == "6,5" && !reloaded.entry(e.id,0).completed, "Reuse last load without pre-completing sets")
        reloaded.discard()
        assert(reloaded.data.history.count == 1 && reloaded.data.active == nil)
        let restored = TrainingStore(directory: tmp)
        assert(restored.data.history[0].durationMinutes == 38)
        let encoded = try JSONEncoder().encode(restored.data)
        let decoded = try JSONDecoder().decode(AppData.self, from: encoded)
        assert(decoded.history.count == 1 && decoded.workouts.count == 5)
        let corruptDirectory = tmp.appendingPathComponent("corrupt")
        try FileManager.default.createDirectory(at: corruptDirectory, withIntermediateDirectories: true)
        let corruptFile = corruptDirectory.appendingPathComponent("training.json")
        let badData = Data("invalid-json".utf8)
        try badData.write(to: corruptFile)
        let corruptStore = TrainingStore(directory: corruptDirectory)
        assert(corruptStore.error != nil)
        corruptStore.start(workout)
        let preserved = try Data(contentsOf: corruptFile)
        assert(preserved == badData, "Corrupt data must not be silently overwritten")
        let catalog = restored.exerciseCatalog
        assert(Set(catalog.map(\.id)).count == catalog.count)
        assert(catalog.allSatisfy { ExerciseLibrary.area(for: $0.id) != nil })
        assert(ExerciseArea.allCases.allSatisfy { area in catalog.contains { ExerciseLibrary.area(for: $0.id) == area } })
        assert(catalog.contains { $0.id == "leg-extension" })
        assert(!restored.data.workouts.flatMap(\.exercises).contains { $0.id == "leg-extension" }, "Browsing catalog must not add exercises to the user's plan")
        let search = ExerciseLibrary.search(catalog, query: "SUMO halter", area: .lower)
        assert(search.map(\.id) == ["sumo-squat"], "Search must ignore accents and combine name/equipment terms")
        assert(ExerciseLibrary.search(catalog, query: "sumô", area: .upper).isEmpty)
        let ids = Set(restored.uniqueExercises.map(\.id))
        assert(ExerciseLibrary.search(catalog, query: "", area: nil, inPlan: ids).count == ids.count)
        assert(!ExerciseLibrary.search(catalog, query: "", area: nil, inPlan: ids).contains { $0.id == "leg-extension" })
        assert(restored.data.weeklyGoal == 4, "Library update must preserve goal")
        print("PASS: week boundaries, unique active days, streak preservation and gaps, session persistence, resume, completion, previous loads, discard and JSON round trip.")
    }
}
