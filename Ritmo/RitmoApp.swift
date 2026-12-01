import SwiftUI

@main struct RitmoApp: App {
    @StateObject private var store = TrainingStore()
    var body: some Scene {
        WindowGroup { RootView().environmentObject(store).environment(\.locale, Locale(identifier: "pt_BR")).preferredColorScheme(.dark).tint(Palette.lime) }
    }
}
enum Palette {
    static let background = Color(red: 0.06, green: 0.075, blue: 0.065)
    static let card = Color(red: 0.12, green: 0.145, blue: 0.12)
    static let lime = Color(red: 0.77, green: 0.96, blue: 0.54)
    static let text = Color(red: 0.94, green: 0.96, blue: 0.91)
    static let secondary = Color(red: 0.66, green: 0.71, blue: 0.65)
}
struct EditorialTitle: View {
    let text: String
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 36
    var body: some View { Text(text).font(.system(size: titleSize, weight: .regular, design: .serif)).tracking(-1).foregroundStyle(Palette.text).frame(maxWidth: .infinity, alignment: .leading) }
}
struct Eyebrow: View {
    let text: String
    var body: some View { Text(text.uppercased()).font(.subheadline).tracking(1.2).foregroundStyle(Palette.secondary) }
}
struct LimeButton: View {
    let title: String
    var icon = "arrow.right"
    var action: () -> Void
    var body: some View {
        Button(action: action) { HStack { Text(title); Spacer(); Image(systemName: icon) }.font(.body.weight(.semibold)).padding(17).foregroundStyle(Palette.background).background(Palette.lime, in: RoundedRectangle(cornerRadius: 15)) }
    }
}
struct RootView: View {
    @EnvironmentObject var store: TrainingStore
    @State private var settings = false
    var body: some View {
        TabView {
            NavigationStack { TodayView().toolbar { profile } }.tabItem { Label("Hoje", systemImage: "house") }
            NavigationStack { PlanView().toolbar { profile } }.tabItem { Label("Plano", systemImage: "calendar") }
            NavigationStack { ExerciseLibraryView().toolbar { profile } }.tabItem { Label("Biblioteca", systemImage: "books.vertical") }
            NavigationStack { HistoryView().toolbar { profile } }.tabItem { Label("Evolução", systemImage: "chart.bar.xaxis") }
        }.foregroundStyle(Palette.text)
            .sheet(isPresented: $settings) { NavigationStack { SettingsView() }.presentationDragIndicator(.visible) }
            .alert("Armazenamento", isPresented: Binding(get: { store.error != nil }, set: { if !$0 { store.error = nil } })) { Button("Entendi") { store.error = nil } } message: { Text(store.error ?? "") }
    }
    @ToolbarContentBuilder private var profile: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) { Button { settings = true } label: { Label("Ajustes", systemImage: "gearshape").labelStyle(.titleAndIcon).font(.body).foregroundStyle(Palette.lime) }.accessibilityLabel("Abrir ajustes") }
    }
}
struct TodayView: View {
    @EnvironmentObject var store: TrainingStore
    @State private var goalSettings = false
    @State private var choosingActivity = false
    private var today: Workout? { store.data.suggestedWorkout(on: Date()) }
    private var tomorrow: Date { TrainingCalendar.calendar.date(byAdding: .day, value: 1, to: Date())! }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 23) {
                Eyebrow(text: Date().formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "pt_BR"))))
                EditorialTitle(text: "Um dia\nde cada vez.")
                WeekStrip()
                NavigationLink { ActivityPicker() } label: { Label("Registrar atividade", systemImage: "plus.circle").font(.body) }
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("Meta semanal").font(.body.weight(.medium))
                        Spacer()
                        Button("Ajustar meta") { goalSettings = true }.font(.subheadline)
                    }
                    Text("\(TrainingCalendar.trainingDays(store.data.history, in: TrainingCalendar.calendar.dateInterval(of: .weekOfYear, for: Date())!).count) de \(store.data.weeklyGoal) dias ativos").font(.body).foregroundStyle(Palette.lime)
                }.padding(18).background(Palette.card, in: RoundedRectangle(cornerRadius: 16))
                Label("\(TrainingCalendar.streak(store.data.history, goal: store.data.weeklyGoal)) semanas de constância", systemImage: "flame").font(.subheadline).foregroundStyle(Palette.lime)
                if let active = store.data.active, let workout = store.data.workouts.first(where: { $0.id == active.workoutID }) {
                    VStack(alignment: .leading, spacing: 13) {
                        Eyebrow(text: "Treino em andamento")
                        Text(active.name).font(.title2)
                        NavigationLink { SessionView(workout: workout) } label: { Label("Retomar treino", systemImage: "play.fill").frame(maxWidth: .infinity).padding().background(Palette.lime, in: RoundedRectangle(cornerRadius: 12)).foregroundStyle(Palette.background) }
                    }.padding(20).background(Palette.card, in: RoundedRectangle(cornerRadius: 20))
                }
                if let tennis = store.data.workouts.first(where: { $0.kind == "tennis" && $0.weekday == TrainingCalendar.calendar.component(.weekday, from: Date()) }) {
                    NavigationLink { WorkoutDetail(workoutID: tennis.id) } label: {
                        Label("Também hoje: " + tennis.name + " · \(tennis.minutes) min", systemImage: "figure.tennis")
                            .font(.body).frame(maxWidth: .infinity, alignment: .leading).padding(18)
                            .background(Palette.card, in: RoundedRectangle(cornerRadius: 16))
                    }.buttonStyle(.plain)
                }
                HStack {
                    Text("Atividade de hoje").font(.headline)
                    Spacer()
                    Button("Trocar atividade") { choosingActivity = true }.font(.subheadline)
                }
                if let w = today {
                    NavigationLink { WorkoutDetail(workoutID: w.id) } label: {
                        VStack(alignment: .leading, spacing: 14) {
                            Eyebrow(text: "Sua escolha de hoje")
                            Text(w.name).font(.system(size: 29, design: .serif)).foregroundStyle(Palette.text)
                            Text(w.kind == "tennis" ? "À noite · 1 hora na quadra" : "\(w.exercises.count) exercícios · cerca de \(w.minutes) min").font(.body).foregroundStyle(Palette.secondary)
                            Label("Ver treino", systemImage: "arrow.right").font(.body.weight(.medium)).foregroundStyle(Palette.lime)
                        }.frame(maxWidth: .infinity, alignment: .leading).padding(23).background(Palette.card, in: RoundedRectangle(cornerRadius: 20))
                    }.buttonStyle(.plain)
                    if !w.exercises.isEmpty {
                        Eyebrow(text: "O que vem pela frente")
                        ForEach(w.exercises.prefix(3)) { e in NavigationLink { ExerciseDetail(exercise: e) } label: { ExerciseRow(exercise: e) }.buttonStyle(.plain) }
                    }
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Espaço para recuperar.").font(.system(size: 28, design: .serif))
                        Text("Hoje é dia de descanso.").foregroundStyle(Palette.secondary)
                        NavigationLink("Consultar meus treinos") { PlanView() }.foregroundStyle(Palette.lime)
                    }.padding(22).background(Palette.card, in: RoundedRectangle(cornerRadius: 20))
                }
                VStack(alignment: .leading, spacing: 8) {
                    Eyebrow(text: "Amanhã")
                    Text(store.data.suggestedWorkout(on: tomorrow)?.name ?? "Descanso").font(.title3)
                    Text("A sequência avança ao registrar o treino concluído.").font(.subheadline).foregroundStyle(Palette.secondary)
                }
            }.padding(24)
        }.background(Palette.background).toolbarBackground(Palette.background, for: .navigationBar)
            .onAppear { store.preserveSuggestion() }
            .sheet(isPresented: $choosingActivity) {
                NavigationStack {
                    List {
                        ForEach(store.data.workouts) { workout in
                            Button { store.chooseActivity(workout); choosingActivity = false } label: {
                                HStack { Text(workout.name); Spacer(); if today?.id == workout.id { Image(systemName: "checkmark") } }
                            }
                        }
                        Button("Descanso") { store.chooseActivity(nil); choosingActivity = false }
                    }.navigationTitle("Atividade de hoje")
                        .toolbar { Button("Cancelar") { choosingActivity = false } }
                }
            }
            .sheet(isPresented: $goalSettings) { NavigationStack { SettingsView() } }
    }
}
struct WeekStrip: View {
    @EnvironmentObject var store: TrainingStore
    var body: some View {
        HStack(spacing: 0) {
            ForEach(TrainingCalendar.weekDays(containing: Date()), id: \.self) { day in
                let done = store.data.history.contains { $0.finishedAt.map { TrainingCalendar.calendar.isDate($0, inSameDayAs: day) } ?? false }
                let today = TrainingCalendar.calendar.isDateInToday(day)
                VStack(spacing: 10) {
                    Text(day.formatted(.dateTime.weekday(.narrow).locale(Locale(identifier: "pt_BR")))).font(.subheadline).foregroundStyle(Palette.secondary)
                    Text(done ? "✓" : day.formatted(.dateTime.day())).font(.subheadline.weight(.medium)).frame(width: 33, height: 33)
                        .background(done ? Palette.lime : Palette.card, in: Circle()).foregroundStyle(done ? Palette.background : Palette.text)
                        .overlay(Circle().stroke(today ? Palette.lime : .clear, lineWidth: 1).padding(-3))
                }.frame(maxWidth: .infinity).accessibilityElement(children: .ignore).accessibilityLabel("\(day.formatted(date: .complete, time: .omitted)), \(done ? "atividade concluída" : "sem atividade registrada")")
            }
        }
    }
}
struct PlanView: View {
    @EnvironmentObject var store: TrainingStore
    private let days = [(2,"Segunda"),(3,"Terça"),(4,"Quarta"),(5,"Quinta"),(6,"Sexta"),(7,"Sábado"),(1,"Domingo")]
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Eyebrow(text: "Seu plano semanal")
                EditorialTitle(text: "Seus treinos.")
                if store.data.planVersion != 2026112302 {
                    Text("O novo plano será aplicado ao concluir ou descartar a sessão em andamento.").font(.body).foregroundStyle(Palette.lime)
                }
                Text("Quatro sessões de segunda a quinta. Segunda também tem tênis; quarta inclui bicicleta após superiores. Os dias podem ser ajustados.").font(.body).foregroundStyle(Palette.secondary)
                Text("Nas primeiras duas semanas, faça 2 séries por exercício de força e termine com 2–3 repetições ainda possíveis. Conforme a recuperação, acrescente a terceira série ao agachamento, ao terra romeno e à ponte com carga; ajuste a ficha com o professor. Aqueça por 3–5 minutos e faça uma série leve de preparação. Nos inferiores, pode aquecer com bicicleta leve. Aumente a carga quando atingir o topo da faixa nas duas séries com boa técnica.").font(.subheadline).foregroundStyle(Palette.secondary)
                ForEach(days, id: \.0) { day in
                    VStack(alignment: .leading, spacing: 10) {
                        Eyebrow(text: day.1)
                        let workouts = store.data.workouts.filter { $0.weekday == day.0 }
                        if workouts.isEmpty { Text("Descanso\(day.0 == 7 ? " ou caminhada leve" : "")").foregroundStyle(Palette.secondary).padding(.bottom, 10) }
                        ForEach(workouts) { w in
                            NavigationLink { WorkoutDetail(workoutID: w.id) } label: {
                                HStack { VStack(alignment: .leading, spacing: 7) { Text(w.name).font(.headline).foregroundStyle(Palette.text); Text(w.kind == "tennis" ? "1 hora · à noite" : "\(w.exercises.count) exercícios · \(w.minutes) min").font(.subheadline).foregroundStyle(Palette.secondary) }; Spacer(); Image(systemName: "arrow.up.right").foregroundStyle(Palette.lime) }.padding(19).background(Palette.card, in: RoundedRectangle(cornerRadius: 16))
                            }.buttonStyle(.plain)
                        }
                    }
                }
                NavigationLink { AboutView() } label: { Label("Sobre o Ritmo", systemImage: "info.circle") }.font(.body).padding(.top, 12)
            }.padding(24)
        }.background(Palette.background)
    }
}
struct ExerciseRow: View {
    let exercise: Exercise
    var body: some View {
        HStack(spacing: 14) { Image(systemName: "figure.strengthtraining.traditional").foregroundStyle(Palette.lime).frame(width: 25); VStack(alignment: .leading, spacing: 5) { Text(exercise.name).font(.body).foregroundStyle(Palette.text); Text("\(exercise.sets) séries · \(exercise.target)").font(.subheadline).foregroundStyle(Palette.secondary) }; Spacer(); Image(systemName: "chevron.right").font(.subheadline).foregroundStyle(Palette.secondary) }.padding(.vertical, 12)
    }
}
struct WorkoutDetail: View {
    @EnvironmentObject var store: TrainingStore
    let workoutID: String
    @State private var editing = false
    @State private var manual = false
    @State private var running = false
    var workout: Workout? { store.data.workouts.first { $0.id == workoutID } }
    var body: some View {
        Group {
            if let w = workout {
                ScrollView {
                    VStack(alignment: .leading, spacing: 21) {
                        EditorialTitle(text: w.name)
                        VStack(alignment: .leading, spacing: 6) {
                            Eyebrow(text: "Foco do treino")
                            Text(w.focus).font(.title3.weight(.semibold)).foregroundStyle(Palette.text)
                            if let info = MuscleGuide.summary(for: w) {
                                MuscleInfoLines(info: info)
                            } else if w.id == "tennis" {
                                Text(MuscleGuide.tennis).font(.subheadline).foregroundStyle(Palette.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(Palette.card, in: RoundedRectangle(cornerRadius: 16))
                        Text("Cerca de \(w.minutes) min\(w.isStrength ? " · descanse 1–2 min entre séries" : "")").foregroundStyle(Palette.secondary).font(.body)
                        if !w.exercises.isEmpty {
                            ForEach(w.exercises) { e in
                                NavigationLink { ExerciseDetail(exercise: e) } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        ExerciseRow(exercise: e)
                                        if let info = MuscleGuide.exercises[e.id] {
                                            Text("Principal: " + info.primary.joined(separator: ", "))
                                                .font(.subheadline).foregroundStyle(Palette.secondary)
                                        }
                                    }
                                }.buttonStyle(.plain)
                                Divider().overlay(Palette.card)
                            }
                            let saved = w.exercises.filter { store.videoURL($0.id) != nil }.count
                            Label("\(saved) de \(w.exercises.filter { $0.id != "easy-cardio" }.count) vídeos salvos no iPhone", systemImage: saved == w.exercises.filter { $0.id != "easy-cardio" }.count ? "checkmark.circle" : "arrow.down.circle").font(.subheadline).foregroundStyle(Palette.secondary)
                        }
                        if w.isStrength {
                            if let active = store.data.active, active.workoutID != w.id {
                                Text("Existe um treino em andamento: \(active.name). Retome ou encerre essa sessão pela tela Hoje antes de iniciar outra.").font(.subheadline).foregroundStyle(Palette.secondary)
                            } else {
                                LimeButton(title: store.data.active == nil ? "Iniciar este treino" : "Retomar este treino") { store.start(w); running = true }
                            }
                        } else { LimeButton(title: "Registrar atividade", icon: "plus") { manual = true } }
                        if w.isStrength { Button("Registrar treino já feito") { manual = true }.font(.body) }
                        Text("Use cargas confortáveis. Pare se houver dor.").font(.subheadline).foregroundStyle(Palette.secondary)
                    }.padding(24)
                }.background(Palette.background)
                .toolbar { if store.data.active?.workoutID != w.id { Button("Editar") { editing = true } } }
                .sheet(isPresented: $editing) { NavigationStack { WorkoutEditor(workout: w) } }
                .sheet(isPresented: $manual) { NavigationStack { ManualActivity(workout: w) } }
                .navigationDestination(isPresented: $running) { SessionView(workout: w) }
            } else { ContentUnavailableView("Treino indisponível", systemImage: "calendar") }
        }.navigationTitle("").navigationBarTitleDisplayMode(.inline)
    }
}
