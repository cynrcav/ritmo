import Foundation

struct Exercise: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var sets: Int
    var target: String
    var equipment: String
    var cues: [String]
    var restSeconds: Int = 90
    var video: ExerciseVideo? { ExerciseVideos.catalog[id] }
}
struct Workout: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var weekday: Int // Calendar: Sunday = 1
    var minutes: Int
    var kind: String
    var exercises: [Exercise]
    var isStrength: Bool { kind == "strength" }
}
struct SetEntry: Codable, Identifiable, Equatable {
    var id: String
    var weight: String = ""
    var reps: String = ""
    var completed: Bool = false
}
struct Session: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var workoutID: String
    var name: String
    var startedAt: Date = Date()
    var finishedAt: Date?
    var durationMinutes: Int = 0
    var entries: [String: [SetEntry]] = [:]
}
struct AppData: Codable {
    var workouts: [Workout] = Seed.workouts
    var history: [Session] = []
    var active: Session?
    var weeklyGoal: Int = 4
    var restDeadline: Date?
}
enum TrainingCalendar {
    static var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.locale = Locale(identifier: "pt_BR")
        c.timeZone = .current
        c.firstWeekday = 2
        c.minimumDaysInFirstWeek = 4
        return c
    }
    static func weekDays(containing date: Date) -> [Date] {
        let c = calendar
        let start = c.dateInterval(of: .weekOfYear, for: date)!.start
        return (0..<7).compactMap { c.date(byAdding: .day, value: $0, to: start) }
    }
    static func trainingDays(_ sessions: [Session], in interval: DateInterval) -> Set<Date> {
        Set(sessions.compactMap { session in
            guard let date = session.finishedAt, date >= interval.start, date < interval.end else { return nil }
            return calendar.startOfDay(for: date)
        })
    }
    static func streak(_ sessions: [Session], goal: Int, now: Date = Date()) -> Int {
        let c = calendar
        var week = c.dateInterval(of: .weekOfYear, for: now)!
        var count = 0
        if trainingDays(sessions, in: week).count >= goal { count += 1 }
        // An unfinished current week does not break completed prior weeks.
        for _ in 0..<5200 {
            let previous = c.date(byAdding: .day, value: -1, to: week.start)!
            week = c.dateInterval(of: .weekOfYear, for: previous)!
            guard trainingDays(sessions, in: week).count >= goal else { break }
            count += 1
        }
        return count
    }
}
enum Seed {
    static func e(_ id: String, _ name: String, _ target: String, _ equipment: String, _ cues: [String]) -> Exercise {
        Exercise(id: id, name: name, sets: 2, target: target, equipment: equipment, cues: cues)
    }
    static let row = e("row", "Remada unilateral com apoio", "10–12 por lado", "Halter e banco", ["Apoie uma mão no banco e mantenha o tronco estável.", "Puxe o cotovelo em direção ao quadril, sem girar o corpo."])
    static let press = e("press", "Supino com halteres", "8–12", "Halteres e banco", ["Mantenha os pés apoiados e os ombros confortáveis.", "Desça com controle e empurre sem bater os halteres."])
    static let squat = e("squat", "Agachamento com halter", "8–12", "Halter", ["Segure o halter próximo ao peito.", "Desça com controle, mantendo os pés apoiados."])
    static let calf = e("calf", "Elevação de panturrilhas", "12–15", "Apoio firme; halteres opcionais", ["Use apoio para manter o equilíbrio.", "Suba e desça os calcanhares com controle."])
    static let mobility: [Exercise] = [
        Exercise(id: "ankle-wall", name: "Tornozelo: joelho na parede", sets: 1, target: "6–8 por lado", equipment: "Parede", cues: ["Avance o joelho em direção à parede sem levantar o calcanhar.", "Use uma distância confortável; não force dor."], restSeconds: 0),
        Exercise(id: "hip-90-90", name: "Mobilidade de quadril 90/90", sets: 1, target: "6–8 alternâncias controladas", equipment: "Chão ou colchonete", cues: ["Use as mãos como apoio se precisar.", "Troque os lados devagar, sem forçar os joelhos ou o quadril."], restSeconds: 0),
        Exercise(id: "adductor-rock", name: "Adutores em quatro apoios", sets: 1, target: "6–8 por lado", equipment: "Chão ou colchonete", cues: ["Abra uma perna para o lado e apoie as mãos no chão.", "Desloque o quadril suavemente, somente na amplitude confortável."], restSeconds: 0),
        Exercise(id: "hip-flexor", name: "Flexores do quadril em meio-ajoelhado", sets: 1, target: "20–30 s por lado", equipment: "Colchonete para apoiar o joelho", cues: ["Apoie um joelho e deixe o outro pé à frente.", "Mantenha o tronco estável e não arqueie a lombar para aumentar o alongamento."], restSeconds: 0),
        Exercise(id: "calf-stretch", name: "Alongamento de panturrilha na parede", sets: 1, target: "20–30 s por lado", equipment: "Parede", cues: ["O vídeo demonstra a ponta do pé contra a parede, com o joelho estendido.", "Incline-se apenas até uma tensão suave, sem dor."], restSeconds: 0)
    ]
    static let workouts: [Workout] = [
        Workout(id: "tennis", name: "Tênis", weekday: 2, minutes: 60, kind: "tennis", exercises: []),
        Workout(id: "upper", name: "Superiores + core", weekday: 3, minutes: 40, kind: "strength", exercises: [row, press,
            e("lateral-raise", "Elevação lateral", "10–12", "Halteres leves", ["Eleve os braços apenas em uma amplitude confortável.", "Evite embalo e mantenha os ombros relaxados."]),
            e("curl", "Rosca de bíceps", "10–12", "Halteres", ["Mantenha os cotovelos próximos ao corpo.", "Evite balançar o tronco."]),
            e("side-plank", "Prancha lateral", "15–25 s por lado", "Chão ou colchonete", ["Comece com os joelhos apoiados se necessário.", "Mantenha o cotovelo abaixo do ombro e respire."]),
            e("dead-bug", "Dead bug", "6–8 por lado", "Chão ou colchonete", ["Alterne braço e perna opostos, devagar.", "Use uma amplitude em que consiga manter o tronco estável."])]),
        Workout(id: "lower-a", name: "Inferiores A", weekday: 4, minutes: 40, kind: "strength", exercises: [squat,
            e("rdl", "Terra romeno com halteres", "8–10", "Halteres", ["Leve o quadril para trás com os joelhos levemente flexionados.", "Mantenha os halteres próximos às pernas; não force a profundidade."]),
            e("split-squat", "Afundo parado com apoio", "8–10 por perna", "Apoio firme", ["Comece sem peso e use apoio para equilíbrio.", "Desça com controle e mantenha o pé da frente apoiado."]), calf]),
        Workout(id: "cardio", name: "Cardio + mobilidade", weekday: 5, minutes: 40, kind: "cardio", exercises: [
            Exercise(id: "easy-cardio", name: "Bicicleta ou caminhada", sets: 1, target: "20–30 min leves", equipment: "Bicicleta ou esteira", cues: ["Use um ritmo em que consiga conversar em frases completas."], restSeconds: 0)
        ] + mobility),
        Workout(id: "lower-b", name: "Inferiores B", weekday: 6, minutes: 40, kind: "strength", exercises: [
            e("bridge", "Ponte de glúteos", "10–15", "Chão; halter depois", ["Mantenha os pés apoiados e eleve o quadril com controle.", "Evite arquear a lombar para subir mais."]),
            e("bench-squat", "Agachamento até o banco", "10–12", "Banco firme e halter", ["Encoste no banco suavemente, sem se jogar.", "Mantenha os pés apoiados e levante com controle."]),
            e("side-lunge", "Afundo lateral", "6–8 por lado", "Área livre; sem peso inicialmente", ["Dê um passo lateral e leve o quadril para trás.", "Use uma amplitude confortável e volte com controle."]), calf])
    ]
}

struct ExerciseVideo: Equatable {
    let youtubeID: String
    let author: String
    let seconds: Int
    var watchURL: URL { URL(string: "https://www.youtube.com/watch?v=" + youtubeID)! }
}
enum ExerciseVideos {
    static let catalog: [String: ExerciseVideo] = [
        "row": ExerciseVideo(youtubeID: "mQ8Sy2NnXCk", author: "Gustavo Haziel · Atleta Real", seconds: 24),
        "press": ExerciseVideo(youtubeID: "-Q4QcFAn51M", author: "Laércio Refundini", seconds: 25),
        "lateral-raise": ExerciseVideo(youtubeID: "di4CCpLzsY0", author: "Uplift Fitness", seconds: 6),
        "curl": ExerciseVideo(youtubeID: "BXBCnEbnH60", author: "Ricardo Cipolli · animação", seconds: 6),
        "side-plank": ExerciseVideo(youtubeID: "9MUan_PQhtk", author: "Paulo Gularte", seconds: 12),
        "dead-bug": ExerciseVideo(youtubeID: "UvWw8XZ3nzs", author: "Gustavo Haziel · Atleta Real", seconds: 20),
        "squat": ExerciseVideo(youtubeID: "NxBpiM7NJ0A", author: "Manuel Fonseca", seconds: 8),
        "rdl": ExerciseVideo(youtubeID: "hnqu0h37aRA", author: "Thiago · Dr. Exercício", seconds: 13),
        "split-squat": ExerciseVideo(youtubeID: "01TzrAkQ9ho", author: "Xtreme Consultoria Esportiva", seconds: 19),
        "calf": ExerciseVideo(youtubeID: "qYVo2f2ZKRU", author: "Mayara Moraes", seconds: 10),
        "bridge": ExerciseVideo(youtubeID: "fd3ZKI9W_S4", author: "Soul Fitness Vacaria", seconds: 12),
        "bench-squat": ExerciseVideo(youtubeID: "6B04mSVq4qc", author: "Ethos Performance Group", seconds: 13),
        "side-lunge": ExerciseVideo(youtubeID: "Dp6Vpa8wvB8", author: "Treinador Marcos Jesus", seconds: 8),
        "ankle-wall": ExerciseVideo(youtubeID: "1fv_S05F0As", author: "Janaina Borges Personal", seconds: 27),
        "hip-90-90": ExerciseVideo(youtubeID: "Xuhq_NaXATA", author: "Maycon Torres Personal", seconds: 7),
        "adductor-rock": ExerciseVideo(youtubeID: "S2Kjg9X7DzA", author: "Tiago Dutra · TTrainer", seconds: 20),
        "hip-flexor": ExerciseVideo(youtubeID: "jYsfFnmutUg", author: "Ramirez Treinador", seconds: 25),
        "calf-stretch": ExerciseVideo(youtubeID: "LFU_28wl7Oc", author: "Fit Camile · animação", seconds: 7)
    ]
}
extension AppData {
    /// Expand only the original generic mobility slot; preserve user edits and history.
    @discardableResult mutating func migrateMobility() -> Bool {
        guard let i = workouts.firstIndex(where: { $0.id == "cardio" }),
              let slot = workouts[i].exercises.firstIndex(where: { $0.id == "mobility" }) else { return false }
        let existing = Set(workouts[i].exercises.map(\.id))
        let additions = Seed.mobility.filter { !existing.contains($0.id) }
        workouts[i].exercises.replaceSubrange(slot...slot, with: additions)
        if workouts[i].minutes == 30 { workouts[i].minutes = 40 }
        return true
    }
}


enum ExerciseArea: String, CaseIterable, Identifiable {
    case upper = "Superiores", lower = "Inferiores", core = "Core", mobility = "Mobilidade", cardio = "Cardio"
    var id: String { rawValue }
}

/// Reference catalog is independent of the user's saved workouts and prescriptions.
enum ExerciseLibrary {
    static func reference(_ id: String, _ name: String, _ equipment: String, _ cues: [String]) -> Exercise {
        Exercise(id: id, name: name, sets: 2, target: "A definir no treino", equipment: equipment, cues: cues)
    }
    static let extra: [Exercise] = [
        reference("sumo-squat", "Agachamento sumô com halter", "Halter; chão firme", ["Variação com os pés mais afastados e o peso entre as pernas.", "A gravação mostra uma versão elevada; esta ficha descreve a versão no chão."]),
        reference("cable-abduction", "Abdução de quadril na polia", "Polia baixa e tornozeleira", ["Movimento da perna para o lado, com o tronco estável.", "É diferente do coice, em que a perna se desloca para trás."]),
        reference("leg-extension", "Cadeira extensora", "Máquina extensora", ["Movimento de extensão dos joelhos na posição sentada.", "Ajuste o equipamento ao seu corpo com orientação presencial."]),
        reference("russian-twist", "Rotação de tronco sentado", "Colchonete; anilha opcional", ["Variação de abdominal com rotação do tronco na posição sentada.", "O trecho final da gravação parece mostrar uma variação deste movimento."]),
        reference("lat-pulldown", "Puxada na polia alta", "Polia alta com assento e apoio", ["Puxada vertical para trabalhar a região das costas.", "O equipamento precisa ter estrutura e apoios apropriados para esse uso."]),
        reference("triceps-pushdown", "Tríceps na polia", "Polia alta e corda ou barra", ["Extensão dos cotovelos, com os braços próximos ao tronco.", "O movimento acontece nos cotovelos, sem embalo do corpo."]),
        reference("shoulder-press", "Desenvolvimento com halteres", "Halteres; banco opcional", ["Movimento de empurrar os halteres acima da cabeça.", "Use uma amplitude confortável para os ombros."]),
        reference("push-up", "Flexão de braços", "Chão ou apoio elevado firme", ["Movimento de empurrar o corpo, mantendo o tronco alinhado.", "Uma superfície elevada pode ser usada como variação de apoio."]),
        reference("leg-curl", "Flexão de joelhos na máquina", "Máquina flexora", ["Movimento de flexão dos joelhos contra a resistência do equipamento.", "A posição sentada ou deitada depende do modelo da máquina."]),
        reference("hip-thrust", "Elevação pélvica com apoio no banco", "Banco firme; carga opcional", ["Extensão do quadril com a parte superior das costas apoiada.", "É uma variação diferente da ponte feita com as costas no chão."]),
        reference("cat-cow", "Mobilidade da coluna em quatro apoios", "Colchonete", ["Alternância suave entre arredondar e estender a coluna.", "Faça o movimento lentamente, em amplitude confortável."]),
        reference("thoracic-rotation", "Rotação torácica deitado de lado", "Colchonete", ["Movimento de abrir o braço e girar a parte superior do tronco.", "Mantenha os joelhos apoiados e use amplitude confortável."])
    ]
    static let all: [Exercise] = Seed.workouts.flatMap(\.exercises).reduce(into: []) { result, item in
        if !result.contains(where: { $0.id == item.id }) { result.append(item) }
    } + extra

    static func area(for id: String) -> ExerciseArea? {
        if ["row", "press", "lateral-raise", "curl", "lat-pulldown", "triceps-pushdown", "shoulder-press", "push-up"].contains(id) { return .upper }
        if ["squat", "rdl", "split-squat", "calf", "bridge", "bench-squat", "side-lunge", "sumo-squat", "cable-abduction", "leg-extension", "leg-curl", "hip-thrust"].contains(id) { return .lower }
        if ["side-plank", "dead-bug", "russian-twist"].contains(id) { return .core }
        if ["ankle-wall", "hip-90-90", "adductor-rock", "hip-flexor", "calf-stretch", "cat-cow", "thoracic-rotation"].contains(id) { return .mobility }
        return id == "easy-cardio" ? .cardio : nil
    }
    static func search(_ exercises: [Exercise], query: String, area: ExerciseArea?, inPlan: Set<String>? = nil) -> [Exercise] {
        let terms = query.split(whereSeparator: \.isWhitespace).map(String.init)
        return exercises.filter { e in
            (area == nil || self.area(for: e.id) == area) &&
            (inPlan == nil || inPlan!.contains(e.id)) &&
            terms.allSatisfy { term in
                [e.name, e.equipment, self.area(for: e.id)?.rawValue ?? ""].joined(separator: " ")
                    .range(of: term, options: [.caseInsensitive, .diacriticInsensitive]) != nil
            }
        }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
