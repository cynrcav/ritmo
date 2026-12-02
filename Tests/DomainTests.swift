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
        let decemberWeek = TrainingCalendar.weekDays(containing: date("2026-12-01 12:00"))
        assert(c.isDate(decemberWeek[0], inSameDayAs: date("2026-11-30 12:00")))
        assert(c.isDate(decemberWeek[6], inSameDayAs: date("2026-12-06 12:00")))
        let decemberGrid = TrainingCalendar.monthGridDays(containing: date("2026-12-01 12:00"))
        assert(decemberGrid.count == 35)
        assert(c.isDate(decemberGrid[0], inSameDayAs: date("2026-11-30 12:00")))
        assert(c.isDate(decemberGrid[1], inSameDayAs: date("2026-12-01 12:00")))
        assert(c.isDate(decemberGrid[6], inSameDayAs: date("2026-12-06 12:00")))
        assert(c.isDate(decemberGrid[7], inSameDayAs: date("2026-12-07 12:00")))
        assert(c.isDate(decemberGrid[34], inSameDayAs: date("2027-01-03 12:00")))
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
        store.addSet(e.id)
        assert(store.data.active?.entries[e.id]?.count == e.sets + 1)
        assert(store.data.workouts.first { $0.id == workout.id }?.exercises[0].sets == e.sets, "Extra sets must not change the plan")
        assert(store.entry(e.id, e.sets).weight == "6,5" && !store.entry(e.id, e.sets).completed)
        store.updateEntry(e.id, e.sets) { $0.reps = "12" }
        store.toggle(e, e.sets)
        let reloaded = TrainingStore(directory: tmp)
        assert(reloaded.entry(e.id,0).weight == "6,5" && reloaded.entry(e.id,0).completed)
        assert(reloaded.data.active?.entries[e.id]?.count == e.sets + 1 && reloaded.entry(e.id, e.sets).reps == "12")
        assert(reloaded.data.restDeadline != nil)
        reloaded.finish(minutes: 38)
        assert(reloaded.data.active == nil && reloaded.data.history.count == 1 && reloaded.data.restDeadline == nil)
        assert(reloaded.data.history[0].entries[e.id]?.count == e.sets + 1)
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
        assert(catalog.first { $0.id == "calf" }?.name != nil, "Historic calf entries need a localized name")
        assert(Set(catalog.map(\.id)).count == catalog.count)
        assert(catalog.allSatisfy { ExerciseLibrary.area(for: $0.id) != nil })
        assert(ExerciseArea.allCases.allSatisfy { area in catalog.contains { ExerciseLibrary.area(for: $0.id) == area } })
        assert(catalog.contains { $0.id == "leg-extension" })
        assert(restored.data.workouts.flatMap(\.exercises).contains { $0.id == "leg-extension" })
        let search = ExerciseLibrary.search(catalog, query: "SUMO halter", area: .lower)
        assert(search.map(\.id) == ["sumo-squat"], "Search must ignore accents and combine name/equipment terms")
        assert(ExerciseLibrary.search(catalog, query: "sumô", area: .upper).isEmpty)
        let ids = Set(restored.uniqueExercises.map(\.id))
        assert(ExerciseLibrary.search(catalog, query: "", area: nil, inPlan: ids).count == ids.count)
        assert(ExerciseLibrary.search(catalog, query: "", area: nil, inPlan: ids).contains { $0.id == "sumo-squat" }, "Current lower-body plan includes sumo squat")
        assert(!ExerciseLibrary.search(catalog, query: "", area: nil, inPlan: ids).contains { $0.id == "calf" }, "Exercises outside the plan stay filtered out")
        assert(restored.data.weeklyGoal == 4, "Library update must preserve goal")
        let retrospective = TrainingStore(directory: tmp.appendingPathComponent("retrospective"))
        let tennis = Seed.workouts.first { $0.id == "tennis" }!
        let past = date("2026-11-09 12:00")
        retrospective.start(workout)
        let activeID = retrospective.data.active!.id
        retrospective.manual(tennis, date: past, minutes: 60)
        retrospective.manual(workout, date: past, minutes: 40)
        let persisted = TrainingStore(directory: tmp.appendingPathComponent("retrospective"))
        assert(persisted.data.history.count == 2)
        assert(persisted.data.history.allSatisfy { $0.finishedAt == past && $0.entries.isEmpty })
        assert(persisted.data.active?.id == activeID)
        assert(TrainingCalendar.trainingDays(persisted.data.history, in: boundary).count == 1)
        let flexible = TrainingStore(directory: tmp.appendingPathComponent("flexible"))
        let wednesday = date("2026-11-11 12:00")
        let thursday = date("2026-11-12 12:00"), friday = date("2026-11-13 12:00")
        flexible.preserveSuggestion(on: date("2026-11-09 12:00"))
        assert(flexible.data.suggestedWorkout(on: wednesday)?.id == "upper", "Missed workout stays pending")
        flexible.chooseActivity(workout, on: wednesday)
        assert(flexible.data.suggestedWorkout(on: wednesday)?.id == "upper")
        assert(flexible.data.suggestedWorkout(on: thursday)?.id == "upper", "Choosing alone must not complete a workout")
        flexible.manual(workout, date: wednesday, minutes: 40)
        assert(flexible.data.suggestedWorkout(on: wednesday)?.id == "upper")
        assert(flexible.data.suggestedWorkout(on: thursday)?.id == "lower-a")
        flexible.manual(Seed.workouts.first { $0.id == "lower-a" }!, date: thursday, minutes: 40)
        assert(flexible.data.suggestedWorkout(on: friday) == nil)
        flexible.manual(tennis, date: friday, minutes: 60)
        assert(flexible.data.suggestedWorkout(on: date("2026-11-14 12:00")) == nil)
        assert(flexible.data.suggestedWorkout(on: date("2026-11-16 12:00"))?.id == "upper-b", "Monday offers strength alongside tennis")
        assert(flexible.data.suggestedWorkout(on: date("2026-11-17 12:00"))?.id == "upper-b")
        flexible.chooseActivity(Seed.workouts.first { $0.id == "lower-b" }!, on: friday)
        flexible.chooseActivity(nil, on: date("2026-11-14 12:00"))
        assert(flexible.data.suggestedWorkout(on: date("2026-11-17 12:00"))?.id == "lower-b", "Rest must preserve the pending sequence")
        let flexibleReloaded = TrainingStore(directory: tmp.appendingPathComponent("flexible"))
        assert(flexibleReloaded.data.suggestedWorkout(on: date("2026-11-17 12:00"))?.id == "lower-b")
        var oldJSON = try JSONSerialization.jsonObject(with: JSONEncoder().encode(AppData())) as! [String: Any]
        oldJSON.removeValue(forKey: "activityChoice"); oldJSON.removeValue(forKey: "sequenceChoice")
        let oldData = try JSONDecoder().decode(AppData.self, from: JSONSerialization.data(withJSONObject: oldJSON))
        assert(oldData.suggestedWorkout(on: wednesday)?.id == "upper-b", "Wednesday starts with upper B")
        let strength = Seed.workouts.filter(\.isStrength)
        assert(strength.count == 4)
        assert(strength.allSatisfy { MuscleGuide.summary(for: $0) != nil && $0.exercises.allSatisfy { MuscleGuide.exercises[$0.id] != nil } })
        assert(MuscleGuide.exercises.values.allSatisfy { info in
            (info.primary + info.secondary).allSatisfy { MuscleRegion(muscle: $0) != nil }
        })
        let lateralRaise = MuscleGuide.exercises["lateral-raise"]!
        assert(lateralRaise.primaryLabels == ["Ombros"] && lateralRaise.primaryRegions == [.sideShoulder])
        assert(lateralRaise.secondaryLabels == ["Costas"])
        let shoulderPress = MuscleGuide.exercises["shoulder-press"]!
        assert(shoulderPress.primaryLabels == ["Ombros"] && shoulderPress.primaryRegions == [.frontShoulder, .sideShoulder])
        assert(MuscleGuide.exercises["curl"]?.primaryRegions == [.biceps])
        assert(strength.map(\.weekday) == [2, 3, 4, 5])
        assert(Seed.workouts.filter { $0.weekday == 2 }.count == 2)
        assert(strength.first { $0.id == "upper-b" }!.exercises.last!.id == "bike")
        assert(strength.allSatisfy { Set($0.exercises.map(\.id)).count == $0.exercises.count })
        for w in strength {
            for e in w.exercises where e.id != "bike" {
                assert(ExerciseLibrary.area(for: e.id) == (w.id.hasPrefix("lower") ? .lower : .upper))
            }
        }
        var legacy = AppData()
        legacy.planVersion = nil
        legacy.workouts = Seed.legacyWorkouts
        legacy.weeklyGoal = 3
        legacy.history = previous
        let legacyDirectory = tmp.appendingPathComponent("legacy")
        try FileManager.default.createDirectory(at: legacyDirectory, withIntermediateDirectories: true)
        // Simulate an actual old file without the new version field.
        var legacyJSON = try JSONSerialization.jsonObject(with: JSONEncoder().encode(legacy)) as! [String: Any]
        legacyJSON.removeValue(forKey: "planVersion")
        let legacyBytes = try JSONSerialization.data(withJSONObject: legacyJSON)
        try legacyBytes.write(to: legacyDirectory.appendingPathComponent("training.json"))
        let migrated = TrainingStore(directory: legacyDirectory)
        assert(migrated.data.planVersion == Seed.currentPlanVersion)
        assert(migrated.data.workouts == Seed.workouts)
        assert(migrated.data.history == previous && migrated.data.weeklyGoal == 3)
        let backupBytes = try Data(contentsOf: legacyDirectory.appendingPathComponent("training-before-revised-lower-plan.json"))
        assert(backupBytes == legacyBytes)
        var customized = migrated.data.workouts[0]
        customized.minutes = 17
        migrated.replace(customized)
        assert(TrainingStore(directory: legacyDirectory).data.workouts[0].minutes == 17, "Migration must run only once")
        legacy.active = Session(workoutID: "upper", name: "Old active session")
        assert(!legacy.migrateFourDayPlan(), "Active sessions retain their original exercise list")
        let activeDirectory = tmp.appendingPathComponent("legacy-active")
        try FileManager.default.createDirectory(at: activeDirectory, withIntermediateDirectories: true)
        try JSONEncoder().encode(legacy).write(to: activeDirectory.appendingPathComponent("training.json"))
        let activeStore = TrainingStore(directory: activeDirectory)
        assert(activeStore.data.workouts == Seed.legacyWorkouts && activeStore.data.active != nil)
        activeStore.finish(minutes: 20)
        assert(activeStore.data.planVersion == Seed.currentPlanVersion && activeStore.data.history.count == previous.count + 1)
        assert(FileManager.default.fileExists(atPath: activeDirectory.appendingPathComponent("training-before-revised-lower-plan.json").path))
        for e in strength.flatMap(\.exercises) {
            if e.id != "bike" {
                assert(e.video != nil || ExerciseVideos.externalDemos[e.id] != nil || e.id == "sumo-squat", "Strength plan must have a video, external reference, or an explicitly pending demo")
            }
        }
        var previousPlan = AppData()
        previousPlan.planVersion = 20261123
        previousPlan.history = previous
        assert(previousPlan.migrateFourDayPlan())
        assert(previousPlan.migrateTreininhosPlan())
        assert(previousPlan.migrateThursdayPlan())
        assert(previousPlan.planVersion == Seed.currentPlanVersion)
        assert(previousPlan.history == previous)
        let lowerA = previousPlan.workouts.first { $0.id == "lower-a" }!
        let lowerB = previousPlan.workouts.first { $0.id == "lower-b" }!
        assert(lowerA.exercises.map(\.id) == ["squat", "split-squat", "leg-extension", "hip-thrust"])
        assert(lowerB.exercises.map(\.id) == ["rdl", "hip-thrust", "sumo-squat"])
        assert(lowerA.exercises.allSatisfy { $0.sets == 2 })
        assert(lowerB.exercises.map(\.sets) == [3, 2, 2])
        assert(lowerB.exercises[0].target == "8–12" && lowerB.exercises[0].restSeconds == 120)
        var existingPlan = AppData()
        existingPlan.planVersion = 2026120101
        existingPlan.workouts = Seed.workouts
        existingPlan.workouts[0].minutes = 17
        existingPlan.workouts[4].exercises.insert(Seed.gym("g4-leg-curl"), at: 1)
        existingPlan.history = previous
        assert(existingPlan.migrateThursdayPlan())
        assert(existingPlan.workouts[0].minutes == 17 && existingPlan.history == previous)
        assert(existingPlan.workouts[4].exercises.map(\.id) == ["rdl", "hip-thrust", "sumo-squat"])
        assert(!existingPlan.migrateThursdayPlan(), "Migration runs only once")
        let extensionVideo = ExerciseVideos.catalog["leg-extension"]!
        assert(extensionVideo.youtubeID == "4dQfq6A13LQ")
        assert(extensionVideo.embedURL.contains("start=60") && extensionVideo.embedURL.contains("end=69"))
        assert(extensionVideo.watchURL.absoluteString.contains("t=60s"))
        for video in ExerciseVideos.catalog.values {
            if let end = video.endSeconds { assert(end > video.startSeconds && video.seconds == end - video.startSeconds) }
        }
        print("PASS: week boundaries, unique active days, streak preservation and gaps, session persistence, resume, completion, previous loads, discard and JSON round trip.")
    }
}
