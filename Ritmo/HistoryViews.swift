import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var store: TrainingStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var month = TrainingCalendar.calendar.dateInterval(of: .month, for: Date())!.start
    @State private var selected = Date()
    @State private var today = Date()
    @State private var deleting: UUID?
    private var interval: DateInterval { TrainingCalendar.calendar.dateInterval(of: .month, for: month)! }
    private var currentWeek: [Date] { TrainingCalendar.weekDays(containing: today) }
    private var currentWeekDays: Set<Date> {
        TrainingCalendar.trainingDays(store.data.history, in: TrainingCalendar.calendar.dateInterval(of: .weekOfYear, for: today)!)
    }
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
                currentWeekCard
                HStack {
                    Button { move(-1) } label: { Image(systemName: "chevron.left").frame(width: 40, height: 44) }.accessibilityLabel("Mês anterior")
                    Spacer(); Text(month.formatted(.dateTime.month(.wide).year().locale(Locale(identifier: "pt_BR")))).font(.system(size: 23, design: .serif)); Spacer()
                    Button { move(1) } label: { Image(systemName: "chevron.right").frame(width: 40, height: 44) }.accessibilityLabel("Próximo mês")
                }
                calendarGrid
                Eyebrow(text: selected.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "pt_BR"))))
                if selectedSessions.isEmpty {
                    Text("Nenhuma atividade neste dia.").font(.body).foregroundStyle(Palette.secondary)
                }
                if TrainingCalendar.calendar.startOfDay(for: selected) <= Date() {
                    NavigationLink { ActivityPicker(date: selected) } label: { Label("Registrar neste dia", systemImage: "plus.circle").font(.body) }
                }
                ForEach(selectedSessions) { session in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack { Text(session.name).font(.title3); Spacer(); Button { deleting = session.id } label: { Image(systemName: "trash").foregroundStyle(Palette.secondary) }.accessibilityLabel("Excluir registro de \(session.name)") }
                        Text("\(session.durationMinutes) min").font(.subheadline).foregroundStyle(Palette.lime)
                        ForEach(session.entries.keys.sorted(), id: \.self) { key in
                            let entries = session.entries[key] ?? []
                            let completedEntries = entries.filter(\.completed)
                            let name = store.exerciseCatalog.first { $0.id == key }?.name ?? key
                            if !completedEntries.isEmpty {
                                Text("\(name) · \(completedEntries.count) \(completedEntries.count == 1 ? "série" : "séries")").font(.body)
                                ForEach(completedEntries.filter { !$0.weight.isEmpty || !$0.reps.isEmpty }) { e in
                                    Text(entrySummary(e)).font(.subheadline).foregroundStyle(Palette.secondary)
                                }
                            }
                        }
                    }.padding(20).frame(maxWidth: .infinity, alignment: .leading).background(Palette.card, in: RoundedRectangle(cornerRadius: 18))
                }

            }.padding(24)
        }.background(Palette.background)
            .onAppear { today = Date() }
            .onChange(of: scenePhase) { _, phase in if phase == .active { today = Date() } }
            .confirmationDialog("Excluir este registro?", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }), titleVisibility: .visible) { Button("Excluir", role: .destructive) { if let id = deleting { store.data.history.removeAll { $0.id == id }; store.save() }; deleting = nil } }
    }
    private var currentWeekCard: some View {
        let c = TrainingCalendar.calendar
        let week = currentWeek
        let days = currentWeekDays
        let locale = Locale(identifier: "pt_BR")
        return VStack(alignment: .leading, spacing: 12) {
            Text("Semana atual").font(.headline)
            Text("\(week[0].formatted(.dateTime.day().month(.abbreviated).locale(locale))) – \(week[6].formatted(.dateTime.day().month(.abbreviated).locale(locale)))")
                .font(.subheadline).foregroundStyle(Palette.secondary)
            HStack(spacing: 4) {
                ForEach(week, id: \.self) { day in
                    let done = days.contains(c.startOfDay(for: day))
                    Button {
                        month = c.dateInterval(of: .month, for: day)!.start
                        selected = day
                    } label: {
                        VStack(spacing: 5) {
                            Text(day.formatted(.dateTime.weekday(.narrow).locale(locale))).font(.caption)
                            Text("\(c.component(.day, from: day))").font(.subheadline.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(done ? Palette.lime : Palette.background, in: RoundedRectangle(cornerRadius: 10))
                        .foregroundStyle(done ? Palette.background : Palette.text)
                    }
                    .accessibilityLabel("\(day.formatted(date: .complete, time: .omitted)), \(done ? "atividade concluída" : "sem registro")")
                }
            }
            Text("\(days.count) de \(store.data.weeklyGoal) dias da meta nesta semana")
                .font(.subheadline).foregroundStyle(Palette.secondary)
        }
        .padding(16)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 18))
    }
    var calendarGrid: some View {
        let c = TrainingCalendar.calendar
        let offset = (c.component(.weekday, from: month) + 5) % 7
        let count = c.range(of: .day, in: .month, for: month)!.count
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7), spacing: 10) {
            ForEach(Array(["S","T","Q","Q","S","S","D"].enumerated()), id: \.offset) { _, label in Text(label).font(.subheadline).foregroundStyle(Palette.secondary) }
            ForEach(0..<offset, id: \.self) { _ in Color.clear.frame(height: 36) }
            ForEach(1...count, id: \.self) { day in
                let date = c.date(byAdding: .day, value: day-1, to: month)!
                let done = sessions.contains { s in s.finishedAt.map { c.isDate($0, inSameDayAs: date) } ?? false }
                Button { selected = date } label: {
                    Text("\(day)").font(.subheadline).frame(width: 32, height: 32).background(done ? Palette.lime : Palette.card, in: Circle()).foregroundStyle(done ? Palette.background : Palette.text).overlay(Circle().stroke(c.isDate(selected, inSameDayAs: date) ? Palette.text : .clear, lineWidth: 1).padding(-3)).frame(maxWidth: .infinity, minHeight: 44)
                }.accessibilityLabel("\(date.formatted(date: .complete, time: .omitted)), \(done ? "atividade concluída" : "sem registro")")
            }
        }
    }
    func move(_ amount: Int) { month = TrainingCalendar.calendar.date(byAdding: .month, value: amount, to: month)!; selected = month }
    private func entrySummary(_ entry: SetEntry) -> String {
        let values = [entry.weight.isEmpty ? nil : "\(entry.weight) kg", entry.reps.isEmpty ? nil : "\(entry.reps) reps / s"].compactMap { $0 }
        return values.isEmpty ? "Série concluída" : values.joined(separator: " · ")
    }
    func metric(_ value: String, _ label: String) -> some View { VStack(alignment: .leading, spacing: 6) { Text(value).font(.system(size: 28, design: .serif)); Text(label).font(.subheadline).foregroundStyle(Palette.secondary) } }
}
struct SettingsView: View {
    @EnvironmentObject var store: TrainingStore
    @Environment(\.dismiss) var dismiss
    var body: some View {
        Form {
            Section {
                Stepper("\(store.data.weeklyGoal) dias por semana", value: Binding(get: { store.data.weeklyGoal }, set: { store.data.weeklyGoal = $0; store.save() }), in: 1...7)
            } header: { Text("Meta semanal") } footer: { Text("Cada dia com atividade conta uma vez.") }
            Section("Armazenamento") {
                NavigationLink { VideoStorageView() } label: {
                    LabeledContent("Vídeos offline", value: ByteCountFormatter.string(fromByteCount: store.videoBytes, countStyle: .file))
                }
            }
        }.font(.body).navigationTitle("Ajustes").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Concluir") { dismiss() } }
    }
}

struct VideoStorageView: View {
    @EnvironmentObject var store: TrainingStore
    private var saved: [Exercise] { store.exerciseCatalog.filter { store.videoURL($0.id) != nil } }
    var body: some View {
        List {
            Section {
                LabeledContent("No iPhone", value: "\(saved.count) vídeos")
                LabeledContent("Espaço usado", value: ByteCountFormatter.string(fromByteCount: store.videoBytes, countStyle: .file))
            } footer: { Text("Importe ou baixe um MP4 na página do exercício.") }
            if !saved.isEmpty {
                Section("Arquivos salvos") {
                    ForEach(saved) { exercise in
                        HStack {
                            Text(exercise.name)
                            Spacer()
                            Button(role: .destructive) { store.removeVideo(exercise.id) } label: { Image(systemName: "trash").frame(minWidth: 44, minHeight: 44) }
                                .accessibilityLabel("Remover vídeo de \(exercise.name)")
                        }
                    }
                }
            }
        }.navigationTitle("Vídeos offline").navigationBarTitleDisplayMode(.inline)
    }
}

struct AboutView: View {
    var body: some View {
        List {
            Section("O plano") {
                Text("Tênis, força e hipertrofia de pernas e glúteos.")
                Text("A ficha é uma adaptação inicial. Ajuste técnica e cargas com orientação presencial.")
            }
            Section("Referências") {
                Link("Força para tênis · StrengthLog", destination: URL(string: "https://www.strengthlog.com/strength-training-for-tennis/")!)
                Link("Aquecimento · USTA", destination: URL(string: "https://www.usta.com/en/home/improve/tips-and-instruction/national/dynamic-warm-up-and-flexibility-training.html")!)
                Text("Referências de contexto; essas fontes não prescreveram sua ficha.").foregroundStyle(Palette.secondary)
            }
            Section("Privacidade") {
                Text("Seus registros e vídeos importados ficam no iPhone, sem sincronização. Desinstalar o app remove esses dados.")
                Text("Vídeos online usam o YouTube e se conectam ao Google.")
            }
        }.font(.body).navigationTitle("Sobre o Ritmo").navigationBarTitleDisplayMode(.inline)
    }
}
