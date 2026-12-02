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
    var focus: String {
        switch id {
        case "upper": return "Costas e bíceps"
        case "lower-a": return "Quadríceps e glúteos"
        case "upper-b": return "Peito, ombros e tríceps"
        case "lower-b": return "Posteriores de coxa e glúteos"
        case "tennis": return "Tênis em quadra"
        default:
            let areas = ExerciseArea.allCases.filter { area in
                exercises.contains { ExerciseLibrary.area(for: $0.id) == area }
            }
            return areas.isEmpty ? (isStrength ? "Força" : name) : areas.map(\.rawValue).joined(separator: " e ")
        }
    }
}
enum MuscleRegion: Hashable {
    case chest, upperBack, lowerBack, frontShoulder, sideShoulder, rearShoulder
    case biceps, triceps, forearms, abdomen, glutes, frontThigh, backThigh, innerThigh, calves

    var label: String {
        switch self {
        case .chest: return "Peito"
        case .upperBack: return "Costas"
        case .lowerBack: return "Lombar"
        case .frontShoulder, .sideShoulder, .rearShoulder: return "Ombros"
        case .biceps: return "Bíceps"
        case .triceps: return "Tríceps"
        case .forearms: return "Antebraços"
        case .abdomen: return "Abdômen"
        case .glutes: return "Glúteos"
        case .frontThigh: return "Frente da coxa"
        case .backThigh: return "Parte de trás da coxa"
        case .innerThigh: return "Parte interna da coxa"
        case .calves: return "Panturrilhas"
        }
    }

    init?(muscle: String) {
        switch muscle {
        case "peito", "peitoral maior": self = .chest
        case "costas", "latíssimo do dorso", "redondo maior", "trapézio médio", "trapézio superior", "romboides": self = .upperBack
        case "eretores da coluna": self = .lowerBack
        case "deltoide anterior": self = .frontShoulder
        case "ombros", "deltoide lateral", "supraespinhal": self = .sideShoulder
        case "deltoide posterior": self = .rearShoulder
        case "bíceps", "bíceps braquial", "braquial": self = .biceps
        case "tríceps", "tríceps braquial", "ancôneo": self = .triceps
        case "antebraços", "braquiorradial": self = .forearms
        case "core": self = .abdomen
        case "glúteos", "glúteo máximo": self = .glutes
        case "quadríceps": self = .frontThigh
        case "posteriores da coxa": self = .backThigh
        case "adutores": self = .innerThigh
        case "panturrilhas": self = .calves
        default: return nil
        }
    }
}

struct MuscleInfo {
    let primary: [String]
    let secondary: [String]

    var primaryRegions: Set<MuscleRegion> { Set(primary.compactMap(MuscleRegion.init(muscle:))) }
    var secondaryRegions: Set<MuscleRegion> { Set(secondary.compactMap(MuscleRegion.init(muscle:))) }
    var primaryLabels: [String] { labels(for: primary) }
    var secondaryLabels: [String] {
        let primaryNames = Set(primaryLabels)
        return labels(for: secondary).filter { !primaryNames.contains($0) }
    }

    private func labels(for muscles: [String]) -> [String] {
        var seen = Set<String>()
        return muscles.map { MuscleRegion(muscle: $0)?.label ?? $0 }
            .filter { seen.insert($0).inserted }
    }
}
enum MuscleGuide {
    static let exercises: [String: MuscleInfo] = [
        "lat-pulldown": MuscleInfo(primary: ["latíssimo do dorso"], secondary: ["bíceps", "redondo maior", "deltoide posterior"]),
        "g4-row": MuscleInfo(primary: ["latíssimo do dorso", "trapézio médio", "romboides"], secondary: ["bíceps", "deltoide posterior"]),
        "g4-lever-row": MuscleInfo(primary: ["latíssimo do dorso", "trapézio médio", "romboides"], secondary: ["bíceps", "deltoide posterior"]),
        "curl": MuscleInfo(primary: ["bíceps braquial"], secondary: ["braquial", "braquiorradial"]),
        "squat": MuscleInfo(primary: ["quadríceps", "glúteo máximo"], secondary: ["adutores", "core", "eretores da coluna"]),
        "split-squat": MuscleInfo(primary: ["quadríceps", "glúteos"], secondary: ["adutores", "core"]),
        "leg-extension": MuscleInfo(primary: ["quadríceps"], secondary: []),
        "hip-thrust": MuscleInfo(primary: ["glúteo máximo"], secondary: ["posteriores da coxa", "adutores"]),
        "g4-chest-press": MuscleInfo(primary: ["peitoral maior"], secondary: ["deltoide anterior", "tríceps"]),
        "shoulder-press": MuscleInfo(primary: ["deltoide anterior", "deltoide lateral"], secondary: ["tríceps", "trapézio superior"]),
        "lateral-raise": MuscleInfo(primary: ["deltoide lateral"], secondary: ["supraespinhal", "trapézio superior"]),
        "triceps-pushdown": MuscleInfo(primary: ["tríceps braquial"], secondary: ["ancôneo"]),
        "bike": MuscleInfo(primary: ["quadríceps"], secondary: ["glúteos", "panturrilhas", "posteriores da coxa"]),
        "rdl": MuscleInfo(primary: ["posteriores da coxa", "glúteo máximo"], secondary: ["eretores da coluna", "adutores", "antebraços"]),
        "sumo-squat": MuscleInfo(primary: ["glúteo máximo", "quadríceps"], secondary: ["adutores", "core"]),
        "calf": MuscleInfo(primary: ["panturrilhas"], secondary: []),
        "rear-delt": MuscleInfo(primary: ["deltoide posterior"], secondary: ["trapézio médio", "romboides"])
    ]
    static let workoutSummaries: [String: MuscleInfo] = [
        "upper": MuscleInfo(primary: ["costas", "bíceps"], secondary: ["antebraços", "deltoide posterior"]),
        "lower-a": MuscleInfo(primary: ["quadríceps", "glúteos"], secondary: ["adutores", "core"]),
        "upper-b": MuscleInfo(primary: ["peito", "ombros", "tríceps"], secondary: ["deltoide anterior"]),
        "lower-b": MuscleInfo(primary: ["posteriores da coxa", "glúteos"], secondary: ["quadríceps", "adutores", "eretores da coluna"])
    ]
    static let tennis = "Atividade de corpo inteiro: demanda pernas e tronco e, conforme os golpes, ombros e braços. A participação varia com o estilo e a intensidade."

    static func summary(for workout: Workout) -> MuscleInfo? {
        guard !workout.exercises.isEmpty else { return nil }
        if let standard = Seed.workouts.first(where: { $0.id == workout.id }),
           standard.exercises.map(\.id) == workout.exercises.map(\.id),
           let summary = workoutSummaries[workout.id] { return summary }
        let mapped = workout.exercises.compactMap { exercises[$0.id] }
        guard mapped.count == workout.exercises.count else { return nil }
        return MuscleInfo(primary: Array(Set(mapped.flatMap(\.primary))).sorted(),
                          secondary: Array(Set(mapped.flatMap(\.secondary))).sorted())
    }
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
struct ActivityChoice: Codable {
    var date: Date
    var workoutID: String? // nil represents an explicit rest day.
}
struct AppData: Codable {
    var workouts: [Workout] = Seed.workouts
    var planVersion: Int? = Seed.currentPlanVersion
    var history: [Session] = []
    var active: Session?
    var weeklyGoal: Int = 4
    var restDeadline: Date?
    var activityChoice: ActivityChoice?
    var sequenceChoice: ActivityChoice?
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
    static func monthGridDays(containing date: Date) -> [Date] {
        let c = calendar
        let month = c.dateInterval(of: .month, for: date)!
        let start = c.dateInterval(of: .weekOfYear, for: month.start)!.start
        let lastDay = c.date(byAdding: .day, value: -1, to: month.end)!
        let end = c.dateInterval(of: .weekOfYear, for: lastDay)!.end
        var days: [Date] = []
        var day = start
        while day < end {
            days.append(day)
            day = c.date(byAdding: .day, value: 1, to: day)!
        }
        return days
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
    static let currentPlanVersion = 2026120102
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
    static let legacyWorkouts: [Workout] = [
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
    static let gymExercises: [Exercise] = [
        e("lat-pulldown", "Puxada alta na G4", "8–12", "Life Fitness G4 · polia alta", ["Peça orientação para ajustar o assento e o apoio das coxas.", "Puxe à frente do corpo, sem embalo; não leve a barra atrás da cabeça."]),
        e("g4-row", "Remada baixa na polia da G4", "8–12", "Life Fitness G4 · polia baixa e apoio dos pés", ["Confirme com o professor a altura da polia e o acessório de pegada.", "Sente-se com os pés apoiados e puxe em direção ao abdômen sem embalo."]),
        e("g4-lever-row", "Remada sentada articulada na G4", "10–15", "Life Fitness G4 · braços articulados", ["Peça ao professor para posicionar os braços articulados para a remada.", "Sente-se de frente para o encosto, com o peito apoiado, e puxe os cotovelos para trás sem embalo."]),
        e("rear-delt", "Crucifixo inverso com apoio", "10–15", "Halteres e banco inclinado firme", ["Confirme se o banco permite apoiar o peito com segurança.", "Abra os braços com controle, sem encolher os ombros.", "Se o banco não permitir esse apoio, peça uma variação na G4 ao professor."]),
        e("curl", "Rosca de bíceps com halteres", "10–15", "Halteres", ["Mantenha os cotovelos próximos ao corpo.", "Suba e desça sem balançar o tronco."]),
        e("squat", "Agachamento com halter junto ao peito", "8–12", "Halter", ["Segure o halter próximo ao peito e mantenha os pés apoiados.", "Desça com controle em uma amplitude confortável."]),
        e("leg-extension", "Cadeira extensora na G4", "10–15", "Life Fitness G4 · acessório frontal de pernas", ["Peça ao professor para ajustar o eixo ao joelho e o rolo acima dos tornozelos.", "Estenda os joelhos e retorne devagar, sem bater os pesos."]),
        e("bridge", "Ponte de glúteos no chão com carga", "10–15", "Colchonete; halter sobre o quadril quando necessário", ["Mantenha os pés apoiados e eleve o quadril com controle.", "Não arqueie a lombar; proteja o contato do halter com o quadril."]),
        e("hip-thrust", "Elevação pélvica com apoio no banco", "8–12", "Banco firme e halter", ["Apoie as escápulas em um banco firme e mantenha os pés apoiados.", "Eleve o quadril com controle, sem arquear a lombar; use proteção para o halter."]),
        e("sumo-squat", "Agachamento sumô com halter", "10–15", "Halter; chão firme", ["Use uma base confortável com os pés afastados e o peso entre as pernas.", "Desça e suba com controle, sem forçar a amplitude."]),
        e("calf", "Panturrilha em pé com apoio", "12–20", "Apoio firme; halter opcional", ["Segure um apoio para manter o equilíbrio.", "Suba e desça os calcanhares com controle."]),
        e("g4-chest-press", "Supino sentado na G4", "8–12", "Life Fitness G4 · braços de empurrar", ["Peça ao professor o ajuste de supino, assento e encosto.", "Empurre e retorne com controle, em amplitude confortável para os ombros."]),
        e("shoulder-press", "Desenvolvimento com halteres", "8–12", "Halteres; banco com encosto opcional", ["Empurre os halteres acima da cabeça sem arquear a lombar.", "Use carga leve e amplitude confortável para os ombros."]),
        e("lateral-raise", "Elevação lateral com halteres", "10–15", "Halteres leves", ["Eleve os braços com controle em amplitude confortável.", "Evite embalo e não encolha os ombros."]),
        e("triceps-pushdown", "Tríceps na polia alta", "10–15", "G4 · polia alta e acessório adequado", ["Confirme o acessório e a montagem com o professor.", "Estenda os cotovelos com os braços próximos ao tronco, sem embalo."]),
        e("rdl", "Terra romeno com halteres", "8–12", "Halteres", ["Aprenda o movimento com o professor antes de aumentar a carga.", "Leve o quadril para trás com joelhos levemente flexionados e halteres próximos às pernas.", "Não force a profundidade; interrompa se a dor posterior voltar."]),
        e("split-squat", "Agachamento dividido com apoio", "8–12 por perna", "Apoio firme; halter opcional", ["Mantenha os dois pés no chão em posição afastada, um à frente do outro.", "Use uma mão como apoio e desça com controle; comece sem peso."]),
        e("cable-abduction", "Abdução de quadril na polia baixa", "12–20 por perna", "G4 · polia baixa e tornozeleira", ["Confirme a tornozeleira e a montagem com o professor; use apoio firme.", "Afaste a perna para o lado sem inclinar o tronco ou girar o quadril.", "Se não houver tornozeleira adequada, faça abdução deitada de lado, com orientação do professor."]),
        e("g4-leg-curl", "Flexão de joelho em pé na G4", "10–15 por perna", "Life Fitness G4 · acessório frontal de pernas", ["Confirme com o professor a montagem para flexão de joelho em pé.", "Dobre um joelho contra o rolo sem mover o quadril; retorne com controle."]),
        Exercise(id: "bike", name: "Bicicleta ergométrica", sets: 1, target: "10 min; até 15 min conforme recuperação", equipment: "Bicicleta ergométrica", cues: ["Faça depois dos exercícios de superiores, sentado e em ritmo constante.", "Resistência leve a moderada: consiga conversar; sem tiros ou carga alta.", "Comece com 10 minutos e aumente apenas se recuperar bem para inferiores no dia seguinte."], restSeconds: 0)
    ].map { exercise in
        var result = exercise
        if ExerciseLibrary.lowerIDs.contains(exercise.id) { result.restSeconds = 120 }
        return result
    }
    static func gym(_ id: String) -> Exercise { gymExercises.first { $0.id == id }! }
    static func programmed(_ id: String, _ target: String, _ rest: Int, sets: Int = 2, warmup: String? = nil, notes: [String] = []) -> Exercise {
        var exercise = gym(id)
        exercise.sets = sets
        exercise.target = target
        exercise.restSeconds = rest
        exercise.cues.append("Use uma carga que permita terminar cada série com 2–3 repetições em reserva.")
        exercise.cues.append("Ao completar o topo da faixa em todas as séries com técnica estável, aumente a menor carga disponível e volte ao início da faixa.")
        if id == "hip-thrust" {
            exercise.cues.append("Após 3–4 semanas, se estiver recuperando bem, considere acrescentar uma terceira série neste exercício.")
        }
        if let warmup { exercise.cues.insert(warmup, at: 0) }
        exercise.cues += notes
        return exercise
    }
    static let workouts: [Workout] = [
        Workout(id: "upper", name: "Superiores A · costas e bíceps", weekday: 2, minutes: 45, kind: "strength", exercises: [
            programmed("lat-pulldown", "8–12", 90, warmup: "Antes do treino: 5–7 min de aquecimento geral e 1–2 séries leves de preparação antes do primeiro exercício de cada grupo; elas não contam como séries de trabalho."),
            programmed("g4-row", "8–12", 90),
            programmed("g4-lever-row", "10–15", 90),
            programmed("curl", "10–15", 60)
        ]),
        Workout(id: "tennis", name: "Tênis", weekday: 2, minutes: 60, kind: "tennis", exercises: []),
        Workout(id: "lower-a", name: "Inferiores A · quadríceps e glúteos", weekday: 3, minutes: 50, kind: "strength", exercises: [
            programmed("squat", "8–12", 120, warmup: "Antes do treino: 5–7 min de aquecimento geral e 1–2 séries leves de preparação antes do primeiro exercício de cada grupo; elas não contam como séries de trabalho.", notes: ["Se o tênis de segunda foi intenso e suas pernas ainda estiverem fatigadas, reduza a carga ou faça 1 série por exercício."]),
            programmed("split-squat", "8–10 por perna", 120, notes: ["Comece sem carga se necessário e use o banco como apoio."]),
            programmed("leg-extension", "10–15", 75),
            programmed("hip-thrust", "8–12", 120, notes: ["Após 3–4 semanas, se estiver recuperando bem, considere acrescentar uma terceira série neste exercício."])
        ]),
        Workout(id: "upper-b", name: "Superiores B · peito, ombros e tríceps", weekday: 4, minutes: 50, kind: "strength", exercises: [
            programmed("g4-chest-press", "8–12", 90, warmup: "Antes do treino: 5–7 min de aquecimento geral e 1–2 séries leves de preparação antes do primeiro exercício de cada grupo; elas não contam como séries de trabalho."),
            programmed("shoulder-press", "8–12", 90),
            programmed("lateral-raise", "12–15", 60),
            programmed("triceps-pushdown", "10–15", 60),
            gym("bike")
        ]),
        Workout(id: "lower-b", name: "Inferiores B · posteriores e glúteos", weekday: 5, minutes: 50, kind: "strength", exercises: [
            programmed("rdl", "8–12", 120, sets: 3, warmup: "Antes do treino: 5–7 min de aquecimento geral e 1–2 séries leves de preparação antes do primeiro exercício de cada grupo; elas não contam como séries de trabalho.", notes: ["Faça 3 séries com carga leve a moderada e amplitude confortável; não force a sensação de alongamento."]),
            programmed("hip-thrust", "8–12", 120, notes: ["Após 3–4 semanas, se estiver recuperando bem, considere acrescentar uma terceira série neste exercício."]),
            programmed("sumo-squat", "10–15", 90)
        ])
    ]

}

struct ExternalExerciseDemo {
    let url: URL
    let note: String
}
struct ExerciseVideo: Equatable {
    let youtubeID: String
    let author: String
    let seconds: Int?
    var startSeconds: Int = 0
    var endSeconds: Int? = nil
    var published: String? = nil
    var note: String? = nil
    var formatLabel: String { seconds.map { "YouTube · cerca de \($0) s" } ?? "YouTube" }
    var embedURL: String {
        var value = "https://www.youtube.com/embed/" + youtubeID + "?playsinline=1&rel=0"
        if startSeconds > 0 { value += "&start=\(startSeconds)" }
        if let endSeconds { value += "&end=\(endSeconds)" }
        return value
    }
    var watchURL: URL { URL(string: "https://www.youtube.com/watch?v=" + youtubeID + (startSeconds > 0 ? "&t=\(startSeconds)s" : ""))! }
}
enum ExerciseVideos {
    static let g4IDs: Set<String> = ["lat-pulldown", "g4-row", "g4-lever-row", "g4-chest-press", "leg-extension", "g4-leg-curl"]
    static func pendingMessage(for id: String) -> String {
        if g4IDs.contains(id) { return "Vídeo da G4 pendente: ainda não foi confirmada uma demonstração curta deste exercício no mesmo modelo." }
        return "Demonstração curta desta variação ainda pendente de conferência."
    }
    static let g4GuideURL = URL(string: "https://www.lifefitness.com.au/sb-assets/292045577297161/x/c0b513725c/gs4-wall-chart.pdf")!
    static let externalDemos: [String: ExternalExerciseDemo] = [
        "lat-pulldown": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/machine-pulldown")!, note: "Referência externa. Confirme o ajuste do assento e do apoio de coxas na G4."),
        "g4-row": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/machine-seated-cable-row")!, note: "Referência de remada baixa em máquina/cabo; confirme o acessório e a montagem da G4."),
        "curl": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/dumbbell-curl")!, note: "Referência externa de rosca com halteres."),
        "squat": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/dumbbell-goblet-squat")!, note: "Referência externa de agachamento goblet."),
        "split-squat": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/split-squat")!, note: "A demonstração é sem carga e sem apoio; use o banco como apoio, conforme sua ficha."),
        "leg-extension": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/machine-leg-extension")!, note: "Referência externa de extensora; ajuste a máquina ao seu corpo com orientação presencial."),
        "hip-thrust": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/dumbbell-hip-thrust")!, note: "Referência externa de elevação pélvica com banco e halter; use um banco estável."),
        "g4-chest-press": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/machine-chest-press")!, note: "Referência geral de supino em máquina; ajuste a G4 com orientação presencial."),
        "shoulder-press": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/dumbbell-seated-overhead-press")!, note: "Referência externa de desenvolvimento sentado com halteres."),
        "lateral-raise": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/dumbbell-lateral-raise")!, note: "Referência externa de elevação lateral com halteres."),
        "triceps-pushdown": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/cable-bar-pushdown")!, note: "A demonstração usa barra; confirme o acessório e a montagem da G4."),
        "rdl": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/dumbbell-romanian-deadlift")!, note: "Referência externa de levantamento romeno com halteres."),
        "g4-leg-curl": ExternalExerciseDemo(url: URL(string: "https://musclewiki.com/exercise/machine-seated-leg-curl")!, note: "A referência mostra uma flexora sentada; sua ficha usa flexão em pé na G4. Peça ao professor para demonstrar a montagem correta.")
    ]
    static let catalog: [String: ExerciseVideo] = [
        "shoulder-press": ExerciseVideo(youtubeID: "jraV0LeBqN4", author: "Dudu Personal Fit", seconds: 19, published: "2025-08-14", note: "Demonstração sentada com halteres e encosto."),
        "g4-lever-row": ExerciseVideo(youtubeID: "4dQfq6A13LQ", author: "US Fitness Products · Life Fitness G4", seconds: 19, startSeconds: 19, endSeconds: 38, published: "2025-06-05", note: "Remada nos braços articulados da própria G4. Esta variação substitui a remada na polia baixa da ficha anterior."),
        "rear-delt": ExerciseVideo(youtubeID: "BVN_szsXXHo", author: "Academia Vida Fit BG", seconds: 7, published: "2025-04-26", note: "Demonstração com peito apoiado em banco inclinado. Confirme o ajuste do seu banco com o professor."),
        "split-squat": ExerciseVideo(youtubeID: "mVZHMkIX59k", author: "Jé Freitas Trainer", seconds: 13, published: "2024-11-01", note: "Demonstração no chão com apoio das mãos. Comece sem carga; este clipe é de 2024."),
        "cable-abduction": ExerciseVideo(youtubeID: "Q7PT_5k4q9I", author: "Panobianco Academia · Fast Fit", seconds: 44, startSeconds: 19, endSeconds: 63, published: "2025-08-02", note: "Trecho com montagem, postura e movimento em polia baixa de outro modelo. Confirme a tornozeleira e a montagem da G4 com o professor."),
        "leg-extension": ExerciseVideo(youtubeID: "4dQfq6A13LQ", author: "US Fitness Products · Life Fitness G4", seconds: 9, startSeconds: 60, endSeconds: 69, published: "2025-06-05", note: "Trecho do tutorial da própria G4. O player abre no exercício; o link externo abre o vídeo completo nesse ponto."),
        "g4-leg-curl": ExerciseVideo(youtubeID: "4dQfq6A13LQ", author: "US Fitness Products · Life Fitness G4", seconds: 22, startSeconds: 78, endSeconds: 100, published: "2025-06-05", note: "Trecho do tutorial da própria G4. O player abre no exercício; o link externo abre o vídeo completo nesse ponto."),
        "g4-chest-press": ExerciseVideo(youtubeID: "4dQfq6A13LQ", author: "US Fitness Products · Life Fitness G4", seconds: 22, startSeconds: 38, endSeconds: 60, published: "2025-06-05", note: "Trecho do tutorial da própria G4. O player abre no exercício; o link externo abre o vídeo completo nesse ponto."),
        "lat-pulldown": ExerciseVideo(youtubeID: "4dQfq6A13LQ", author: "US Fitness Products · Life Fitness G4", seconds: 16, startSeconds: 218, endSeconds: 234, published: "2025-06-05", note: "Trecho do tutorial da própria G4. O player abre no exercício; o link externo abre o vídeo completo nesse ponto."),
        "triceps-pushdown": ExerciseVideo(youtubeID: "oNfGj0QtT9Q", author: "BlueFit · Leandro Twin", seconds: 11, published: "2025-05-08", note: "Referência com corda em outra polia; os ajustes da G4 devem ser mostrados pelo professor."),
        "row": ExerciseVideo(youtubeID: "mQ8Sy2NnXCk", author: "Gustavo Haziel · Atleta Real", seconds: 24),
        "press": ExerciseVideo(youtubeID: "-Q4QcFAn51M", author: "Laércio Refundini", seconds: 25),
        "lateral-raise": ExerciseVideo(youtubeID: "8nrZTYVGJC4", author: "Renato Dutra", seconds: 14, published: "2025-01-30", note: "Demonstração em pé com halteres."),
        "curl": ExerciseVideo(youtubeID: "V8FilyofgxY", author: "Dudu Personal Fit", seconds: 16, published: "2025-04-26", note: "Demonstração com halteres."),
        "side-plank": ExerciseVideo(youtubeID: "9MUan_PQhtk", author: "Paulo Gularte", seconds: 12),
        "dead-bug": ExerciseVideo(youtubeID: "UvWw8XZ3nzs", author: "Gustavo Haziel · Atleta Real", seconds: 20),
        "squat": ExerciseVideo(youtubeID: "K2Erw1hNijw", author: "DUIN Sports Club", seconds: 53, published: "2025-05-29", note: "O vídeo usa apoio sob os calcanhares; sua ficha é no chão, com os pés apoiados. Peça ao professor para conferir a execução."),
        "rdl": ExerciseVideo(youtubeID: "3womIwZWNUo", author: "Marombaniacos · animação", seconds: 30, published: "2025-07-28", note: "Demonstração animada com halteres."),
        "calf": ExerciseVideo(youtubeID: "0oOlvqnoF3g", author: "Lift Together", seconds: 43, published: "2025-08-25", note: "O vídeo usa uma base elevada; comece no chão com apoio firme, como indica sua ficha."),
        "bridge": ExerciseVideo(youtubeID: "R1OXPHRqehw", author: "Cleveland Clinic · Katie Lawton", seconds: 36, published: "2025-08-01", note: "Demonstração sem carga. O halter é uma progressão a ajustar com o professor."),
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
        reference("g4-row", "Remada na polia baixa da G4", "G4 · polia baixa e apoio dos pés", ["Variação da ficha anterior; confirme montagem e apoios com o professor."]),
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
    static let all: [Exercise] = (Seed.workouts.flatMap(\.exercises) + Seed.legacyWorkouts.flatMap(\.exercises) + extra).reduce(into: []) { result, item in
        if !result.contains(where: { $0.id == item.id }) { result.append(item) }
    }

    static let lowerIDs = ["squat", "rdl", "split-squat", "calf", "bridge", "bench-squat", "side-lunge", "sumo-squat", "cable-abduction", "leg-extension", "leg-curl", "g4-leg-curl", "hip-thrust"]
    static func area(for id: String) -> ExerciseArea? {
        if ["row", "press", "lateral-raise", "curl", "lat-pulldown", "triceps-pushdown", "shoulder-press", "push-up", "g4-row", "g4-lever-row", "g4-chest-press", "rear-delt"].contains(id) { return .upper }
        if lowerIDs.contains(id) { return .lower }
        if ["side-plank", "dead-bug", "russian-twist"].contains(id) { return .core }
        if ["ankle-wall", "hip-90-90", "adductor-rock", "hip-flexor", "calf-stretch", "cat-cow", "thoracic-rotation"].contains(id) { return .mobility }
        return ["easy-cardio", "bike"].contains(id) ? .cardio : nil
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

// Suggestions advance only through completed activities, using their actual dates.
extension AppData {
    var trainingSequence: [Workout] {
        ["upper", "lower-a", "upper-b", "lower-b"].compactMap { id in workouts.first { $0.id == id } }
    }
    func suggestedWorkout(on date: Date) -> Workout? {
        let calendar = TrainingCalendar.calendar
        let day = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: day)!
        let choice = activityChoice.flatMap { $0.date < end ? $0 : nil }
        if let choice, calendar.isDate(choice.date, inSameDayAs: date) {
            return workouts.first { $0.id == choice.workoutID }
        }
        let weekday = calendar.component(.weekday, from: date)
        if !workouts.contains(where: { $0.weekday == weekday && $0.isStrength }) { return nil }
        let sequence = trainingSequence
        let ids = Set(sequence.map(\.id))
        let completed = history.enumerated().filter {
            ids.contains($0.element.workoutID) && ($0.element.finishedAt.map { $0 < end } ?? false)
        }.max { lhs, rhs in
            let a = lhs.element.finishedAt!, b = rhs.element.finishedAt!
            return a == b ? lhs.offset < rhs.offset : a < b
        }?.element
        let pending = sequenceChoice.flatMap { $0.date < end ? $0 : nil } ?? choice
        if let choice = pending, let id = choice.workoutID, ids.contains(id),
           completed?.finishedAt.map({ $0 >= calendar.startOfDay(for: choice.date) }) != true {
            return sequence.first { $0.id == id }
        }
        if let completed, let index = sequence.firstIndex(where: { $0.id == completed.workoutID }) {
            // Keep today's completed workout on the card; tomorrow advances the sequence.
            return calendar.isDate(completed.finishedAt!, inSameDayAs: date)
                ? sequence[index] : sequence[(index + 1) % sequence.count]
        }
        return workouts.first { $0.weekday == weekday && $0.isStrength }
    }
}

// Apply the explicitly requested four-day plan once; keep all recorded sessions and videos.
extension AppData {
    @discardableResult mutating func migrateFourDayPlan() -> Bool {
        guard (planVersion ?? Int.min) < 2026112302, active == nil else { return false }
        let planIDs = Set(["upper", "lower-a", "cardio", "lower-b", "upper-b", "tennis"])
        let custom = workouts.filter { !planIDs.contains($0.id) }
        workouts = Seed.workouts + custom
        activityChoice = nil
        sequenceChoice = nil
        planVersion = 2026112302
        return true
    }

    /// Replace only the four built-in workout cards from the current plan version onward.
    @discardableResult mutating func migrateTreininhosPlan() -> Bool {
        guard planVersion == 2026112302, active == nil else { return false }
        let planIDs = Set(["upper", "lower-a", "lower-b", "upper-b", "tennis"])
        let custom = workouts.filter { !planIDs.contains($0.id) }
        workouts = Seed.workouts + custom
        activityChoice = nil
        sequenceChoice = nil
        planVersion = 2026120101
        return true
    }

    /// Adjust Thursday's built-in session without replacing other user edits or history.
    @discardableResult mutating func migrateThursdayPlan() -> Bool {
        guard planVersion == 2026120101, active == nil else { return false }
        if let index = workouts.firstIndex(where: { $0.id == "lower-b" }) {
            workouts[index].exercises.removeAll { $0.id == "g4-leg-curl" }
            if let exerciseIndex = workouts[index].exercises.firstIndex(where: { $0.id == "rdl" }) {
                workouts[index].exercises[exerciseIndex].sets = 3
                let note = "Faça 3 séries com carga leve a moderada e amplitude confortável; não force a sensação de alongamento."
                if !workouts[index].exercises[exerciseIndex].cues.contains(note) {
                    workouts[index].exercises[exerciseIndex].cues.append(note)
                }
            }
        }
        planVersion = Seed.currentPlanVersion
        return true
    }
}
