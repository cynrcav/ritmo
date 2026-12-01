import SwiftUI
import UniformTypeIdentifiers
import AVFoundation

@MainActor final class TrainingStore: ObservableObject {
    @Published var data = AppData()
    @Published var error: String?
    @Published var videoRevision = 0
    let directory: URL
    private var file: URL { directory.appendingPathComponent("training.json") }
    init(directory: URL? = nil) {
        self.directory = directory ?? URL.applicationSupportDirectory.appendingPathComponent("Ritmo", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: self.directory, withIntermediateDirectories: true)
            if FileManager.default.fileExists(atPath: file.path) {
                data = try JSONDecoder().decode(AppData.self, from: Data(contentsOf: file))
                if (data.planVersion ?? Int.min) < 2026112302 && data.active == nil {
                    let backup = self.directory.appendingPathComponent("training-before-revised-lower-plan.json")
                    if !FileManager.default.fileExists(atPath: backup.path) {
                        try FileManager.default.copyItem(at: file, to: backup)
                    }
                }
                if (data.planVersion ?? Int.min) < Seed.currentPlanVersion && data.active == nil {
                    let backup = self.directory.appendingPathComponent("training-before-treininhos-plan.json")
                    if !FileManager.default.fileExists(atPath: backup.path) {
                        try FileManager.default.copyItem(at: file, to: backup)
                    }
                }
                if data.planVersion == 2026120101 && data.active == nil {
                    let backup = self.directory.appendingPathComponent("training-before-thursday-adjustment.json")
                    if !FileManager.default.fileExists(atPath: backup.path) {
                        try FileManager.default.copyItem(at: file, to: backup)
                    }
                }
                let mobilityChanged = data.migrateMobility()
                let planChanged = data.migrateFourDayPlan()
                let treininhosChanged = data.migrateTreininhosPlan()
                let thursdayChanged = data.migrateThursdayPlan()
                if mobilityChanged || planChanged || treininhosChanged || thursdayChanged { save() }
            }
        } catch { self.error = "Não foi possível ler os dados salvos. Nenhum arquivo será substituído até você reiniciar e verificar o armazenamento. \(error.localizedDescription)"; readFailed = true }
    }
    private var readFailed = false
    func save() {
        guard !readFailed else { return }
        do { try JSONEncoder().encode(data).write(to: file, options: .atomic) }
        catch { self.error = "Não foi possível salvar: \(error.localizedDescription)" }
    }
    func chooseActivity(_ workout: Workout?, on date: Date = Date()) {
        data.activityChoice = ActivityChoice(date: date, workoutID: workout?.id)
        if let workout, data.trainingSequence.contains(where: { $0.id == workout.id }) {
            data.sequenceChoice = data.activityChoice
        }
        save()
    }
    func preserveSuggestion(on date: Date = Date()) {
        guard data.activityChoice == nil,
              let workout = data.suggestedWorkout(on: date),
              data.trainingSequence.contains(where: { $0.id == workout.id }) else { return }
        chooseActivity(workout, on: date)
    }
    func start(_ workout: Workout) {
        guard data.active == nil else { return }
        var session = Session(workoutID: workout.id, name: workout.name)
        let last = data.history.filter { $0.workoutID == workout.id }.max { ($0.finishedAt ?? .distantPast) < ($1.finishedAt ?? .distantPast) }
        for e in workout.exercises {
            session.entries[e.id] = (0..<e.sets).map { index in
                let previous = last?.entries[e.id]
                return SetEntry(id: "\(e.id)-\(index)", weight: previous.flatMap { index < $0.count ? $0[index].weight : nil } ?? "")
            }
        }
        data.active = session; save()
    }
    func entry(_ id: String, _ index: Int) -> SetEntry {
        guard let entries = data.active?.entries[id], entries.indices.contains(index) else { return SetEntry(id: "missing") }
        return entries[index]
    }
    func updateEntry(_ id: String, _ index: Int, _ edit: (inout SetEntry) -> Void) {
        guard var session = data.active, var entries = session.entries[id], entries.indices.contains(index) else { return }
        edit(&entries[index]); session.entries[id] = entries; data.active = session; save()
    }
    func addSet(_ id: String) {
        guard var session = data.active, var entries = session.entries[id], entries.count < 10 else { return }
        let previousWeight = entries.reversed().first { !$0.weight.isEmpty }?.weight ?? ""
        entries.append(SetEntry(id: "\(id)-\(entries.count)", weight: previousWeight))
        session.entries[id] = entries
        data.active = session
        save()
    }
    func toggle(_ e: Exercise, _ index: Int) {
        let completed = !entry(e.id, index).completed
        updateEntry(e.id, index) { $0.completed = completed }
        if completed && e.restSeconds > 0 { data.restDeadline = Date().addingTimeInterval(Double(e.restSeconds)) }
        save()
    }
    func finish(minutes: Int) {
        guard var session = data.active else { return }
        session.finishedAt = Date(); session.durationMinutes = max(1, minutes)
        data.history.append(session); data.active = nil; data.restDeadline = nil; applyPendingPlan(); save()
    }
    func discard() { data.active = nil; data.restDeadline = nil; applyPendingPlan(); save() }
    private func applyPendingPlan() {
        guard data.planVersion != Seed.currentPlanVersion else { return }
        do {
            if (data.planVersion ?? Int.min) < 2026112302 {
                let previousBackup = directory.appendingPathComponent("training-before-revised-lower-plan.json")
                if FileManager.default.fileExists(atPath: file.path), !FileManager.default.fileExists(atPath: previousBackup.path) {
                    try FileManager.default.copyItem(at: file, to: previousBackup)
                }
            }
            let backup = directory.appendingPathComponent("training-before-treininhos-plan.json")
            if FileManager.default.fileExists(atPath: file.path), !FileManager.default.fileExists(atPath: backup.path) {
                try FileManager.default.copyItem(at: file, to: backup)
            }
            if data.planVersion == 2026120101 {
                let thursdayBackup = directory.appendingPathComponent("training-before-thursday-adjustment.json")
                if FileManager.default.fileExists(atPath: file.path), !FileManager.default.fileExists(atPath: thursdayBackup.path) {
                    try FileManager.default.copyItem(at: file, to: thursdayBackup)
                }
            }
            data.migrateFourDayPlan()
            data.migrateTreininhosPlan()
            data.migrateThursdayPlan()
        } catch { self.error = "Não foi possível criar uma cópia do plano anterior. A atualização será tentada ao reabrir o app. \(error.localizedDescription)" }
    }
    func manual(_ workout: Workout, date: Date, minutes: Int) {
        let s = Session(workoutID: workout.id, name: workout.name, startedAt: date, finishedAt: date, durationMinutes: max(1, minutes))
        data.history.append(s); save()
    }
    func replace(_ workout: Workout) {
        guard let i = data.workouts.firstIndex(where: { $0.id == workout.id }) else { return }
        data.workouts[i] = workout; save()
    }
    func videoURL(_ id: String) -> URL? {
        let url = directory.appendingPathComponent("Videos", isDirectory: true).appendingPathComponent(id + ".mp4")
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }
    func importVideo(_ source: URL, id: String) {
        let access = source.startAccessingSecurityScopedResource()
        defer { if access { source.stopAccessingSecurityScopedResource() } }
        do {
            let folder = directory.appendingPathComponent("Videos", isDirectory: true)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let size = try source.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
            guard size > 0, size <= 30 * 1024 * 1024 else {
                self.error = "Escolha um clipe MP4 de até 30 MB. Prefira demonstrações de 8–15 segundos."
                return
            }
            let contents = try Data(contentsOf: source)
            try contents.write(to: folder.appendingPathComponent(id + ".mp4"), options: .atomic)
            videoRevision += 1
        } catch { self.error = "Não foi possível importar o vídeo: \(error.localizedDescription)" }
    }
    func downloadVideo(_ link: String, id: String) async -> Bool {
        guard let url = URL(string: link.trimmingCharacters(in: .whitespacesAndNewlines)),
              url.scheme?.lowercased() == "https", url.host != nil else {
            error = "Informe um link HTTPS direto para um vídeo MP4."
            return false
        }
        do {
            let (bytes, response) = try await URLSession.shared.bytes(from: url)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                throw VideoDownloadError.invalidResponse
            }
            let limit = 30 * 1024 * 1024
            guard response.expectedContentLength <= Int64(limit) else { throw VideoDownloadError.tooLarge }
            var contents = Data()
            for try await byte in bytes {
                guard contents.count < limit else { throw VideoDownloadError.tooLarge }
                contents.append(byte)
            }
            let temporary = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mp4")
            defer { try? FileManager.default.removeItem(at: temporary) }
            try contents.write(to: temporary)
            guard try await AVURLAsset(url: temporary).load(.isPlayable) else { throw VideoDownloadError.invalidResponse }
            let folder = directory.appendingPathComponent("Videos", isDirectory: true)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try contents.write(to: folder.appendingPathComponent(id + ".mp4"), options: .atomic)
            videoRevision += 1
            return true
        } catch {
            self.error = "Não foi possível baixar: \(error.localizedDescription)"
            return false
        }
    }
    private enum VideoDownloadError: LocalizedError {
        case tooLarge, invalidResponse
        var errorDescription: String? {
            switch self {
            case .tooLarge: return "O vídeo deve ter até 30 MB."
            case .invalidResponse: return "O link não retornou um vídeo compatível. Use o endereço direto do arquivo MP4."
            }
        }
    }
    func removeVideo(_ id: String) {
        guard let url = videoURL(id) else { return }
        do { try FileManager.default.removeItem(at: url); videoRevision += 1 }
        catch { self.error = error.localizedDescription }
    }
    var uniqueExercises: [Exercise] {
        var seen = Set<String>()
        return data.workouts.flatMap(\.exercises).filter { seen.insert($0.id).inserted }
    }
    var exerciseCatalog: [Exercise] {
        var seen = Set<String>()
        return (ExerciseLibrary.all + uniqueExercises).filter { seen.insert($0.id).inserted }
    }
    var videoBytes: Int64 {
        exerciseCatalog.compactMap { videoURL($0.id) }.reduce(0) { sum, url in
            sum + Int64((try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0)
        }
    }
}
