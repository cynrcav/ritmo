import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var store: TrainingStore
    @State private var month = TrainingCalendar.calendar.dateInterval(of: .month, for: Date())!.start
    @State private var selected = Date()
    @State private var deleting: UUID?
    private var interval: DateInterval { TrainingCalendar.calendar.dateInterval(of: .month, for: month)! }
    private var sessions: [Session] { store.data.history.filter { s in s.finishedAt.map { $0 >= interval.start && $0 < interval.end } ?? false } }
    private var selectedSessions: [Session] { store.data.history.filter { s in s.finishedAt.map { TrainingCalendar.calendar.isDate($0, inSameDayAs: selected) } ?? false } }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Eyebrow(text: "Sua constância")
                EditorialTitle(text: "Cada treino\nconta.")
                HStack {
                    metric("\(sessions.count)", "sessões")
                    Spacer(); metric("\(sessions.reduce(0) { $0 + $1.durationMinutes })", "minutos")
                    Spacer(); metric("\(TrainingCalendar.trainingDays(store.data.history, in: interval).count)", "dias ativos")
                }.padding(.vertical, 8)
                HStack {
                    Button { move(-1) } label: { Image(systemName: "chevron.left").frame(width: 40, height: 44) }.accessibilityLabel("Mês anterior")
                    Spacer(); Text(month.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "pt_BR")))).font(.system(size: 23, design: .serif)); Spacer()
                    Button { move(1) } label: { Image(systemName: "chevron.right").frame(width: 40, height: 44) }.accessibilityLabel("Próximo mês")
                }
                calendarGrid
                Text("● Atividade concluída   ○ Sem registro").font(.caption).foregroundStyle(Palette.secondary)
                Eyebrow(text: selected.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "pt_BR"))))
                if selectedSessions.isEmpty {
                    Text("Nenhuma atividade registrada neste dia. Descansar também faz parte do plano.").font(.subheadline).foregroundStyle(Palette.secondary)
                }
                ForEach(selectedSessions) { session in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack { Text(session.name).font(.title3); Spacer(); Button { deleting = session.id } label: { Image(systemName: "trash").foregroundStyle(Palette.secondary) }.accessibilityLabel("Excluir registro de \(session.name)") }
                        Text("\(session.durationMinutes) min · atividade concluída").font(.caption).foregroundStyle(Palette.lime)
                        ForEach(session.entries.keys.sorted(), id: \.self) { key in
                            let entries = session.entries[key] ?? []
                            let name = (store.uniqueExercises + Seed.workouts.flatMap(\.exercises)).first { $0.id == key }?.name ?? key
                            if entries.contains(where: \.completed) {
                                Text(name).font(.subheadline)
                                ForEach(entries.filter(\.completed)) { e in Text("\(e.weight.isEmpty ? "Sem carga registrada" : e.weight + " kg") · \(e.reps.isEmpty ? "sem reps registradas" : e.reps + " reps / s")").font(.caption).foregroundStyle(Palette.secondary) }
                            }
                        }
                    }.padding(20).frame(maxWidth: .infinity, alignment: .leading).background(Palette.card, in: RoundedRectangle(cornerRadius: 18))
                }
                Text("A sequência conta semanas com pelo menos \(store.data.weeklyGoal) dias ativos. Várias atividades no mesmo dia contam como um dia; a semana atual ainda em aberto não interrompe a sequência.").font(.footnote).foregroundStyle(Palette.secondary)
            }.padding(24)
        }.background(Palette.background)
            .confirmationDialog("Excluir este registro?", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }), titleVisibility: .visible) { Button("Excluir", role: .destructive) { if let id = deleting { store.data.history.removeAll { $0.id == id }; store.save() }; deleting = nil } }
    }
    var calendarGrid: some View {
        let c = TrainingCalendar.calendar
        let offset = (c.component(.weekday, from: month) + 5) % 7
        let count = c.range(of: .day, in: .month, for: month)!.count
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 10) {
            ForEach(Array(["S","T","Q","Q","S","S","D"].enumerated()), id: \.offset) { _, label in Text(label).font(.caption2).foregroundStyle(Palette.secondary) }
            ForEach(0..<offset, id: \.self) { _ in Color.clear.frame(height: 36) }
            ForEach(1...count, id: \.self) { day in
                let date = c.date(byAdding: .day, value: day-1, to: month)!
                let done = sessions.contains { s in s.finishedAt.map { c.isDate($0, inSameDayAs: date) } ?? false }
                Button { selected = date } label: {
                    Text("\(day)").font(.caption).frame(width: 32, height: 32).background(done ? Palette.lime : Palette.card, in: Circle()).foregroundStyle(done ? Palette.background : Palette.text).overlay(Circle().stroke(c.isDate(selected, inSameDayAs: date) ? Palette.text : .clear, lineWidth: 1).padding(-3)).frame(maxWidth: .infinity, minHeight: 44)
                }.accessibilityLabel("\(date.formatted(date: .complete, time: .omitted)), \(done ? "atividade concluída" : "sem registro")")
            }
        }
    }
    func move(_ amount: Int) { month = TrainingCalendar.calendar.date(byAdding: .month, value: amount, to: month)!; selected = month }
    func metric(_ value: String, _ label: String) -> some View { VStack(alignment: .leading, spacing: 6) { Text(value).font(.system(size: 28, design: .serif)); Text(label).font(.caption).foregroundStyle(Palette.secondary) } }
}
struct SettingsView: View {
    @EnvironmentObject var store: TrainingStore
    @Environment(\.dismiss) var dismiss
    var body: some View {
        Form {
            Section("Meta semanal de constância") {
                Stepper("Meta: \(store.data.weeklyGoal) dias ativos por semana", value: Binding(get: { store.data.weeklyGoal }, set: { store.data.weeklyGoal = $0; store.save() }), in: 1...7)
                Text("É a quantidade de dias diferentes com atividade registrada, de segunda a domingo. Tênis, musculação e cardio contam; duas atividades no mesmo dia contam como um dia. A meta inicial de 4 dias é ajustável e não determina os dias do plano. Alterar a meta recalcula a sequência usando a nova meta.").font(.footnote)
            }
            Section("Vídeos no iPhone") {
                Text("\(store.exerciseCatalog.filter { store.videoURL($0.id) != nil }.count) vídeos · \(ByteCountFormatter.string(fromByteCount: store.videoBytes, countStyle: .file))")
                Text("Importe arquivos MP4 autorizados pela tela de cada exercício. Eles permanecem no armazenamento do app e não exigem internet para assistir. Ao desinstalar o app, os dados locais são removidos.").font(.footnote)
                ForEach(store.exerciseCatalog.filter { store.videoURL($0.id) != nil }) { e in
                    HStack { Text(e.name); Spacer(); Button(role: .destructive) { store.removeVideo(e.id) } label: { Image(systemName: "trash") }.accessibilityLabel("Remover vídeo de \(e.name)") }
                }
            }
            Section("Seu plano") {
                Text("Tênis como prioridade; força e hipertrofia de pernas e glúteos como complemento. Ficha inicial com três sessões de musculação.")
                Text("Halteres, bancos, bicicleta, esteira e espaço no chão. As funções da estação de musculação ainda precisam ser confirmadas.").font(.footnote)
                Text("Dor posterior da perna relatada: não ignorar sintomas nem aumentar carga em movimentos dolorosos. A ficha precisa de ajuste presencial de técnica e cargas.").font(.footnote)
            }
            Section("Referências") {
                Link("Força para tênis · StrengthLog", destination: URL(string: "https://www.strengthlog.com/strength-training-for-tennis/")!)
                Link("Aquecimento · USTA", destination: URL(string: "https://www.usta.com/en/home/improve/tips-and-instruction/national/dynamic-warm-up-and-flexibility-training.html")!)
                Text("A seleção e a divisão desta ficha são adaptações ao seu contexto, não uma prescrição individual dessas fontes.").font(.footnote)
            }
            Section("Privacidade") { Text("Plano, histórico e arquivos importados ficam no iPhone. A reprodução online usa o player do YouTube e se conecta ao Google. Não há sincronização entre aparelhos nesta versão.").font(.footnote) }
        }.navigationTitle("Ajustes").toolbar { Button("Concluir") { dismiss() } }
    }
}
