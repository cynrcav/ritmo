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
    var body: some View { Text(text).font(.system(size: 36, weight: .regular, design: .serif)).tracking(-1).foregroundStyle(Palette.text).frame(maxWidth: .infinity, alignment: .leading) }
}
struct Eyebrow: View {
    let text: String
    var body: some View { Text(text.uppercased()).font(.caption2).tracking(2).foregroundStyle(Palette.secondary) }
}
struct LimeButton: View {
    let title: String
    var icon = "arrow.right"
    var action: () -> Void
    var body: some View {
        Button(action: action) { HStack { Text(title); Spacer(); Image(systemName: icon) }.font(.subheadline.weight(.semibold)).padding(17).foregroundStyle(Palette.background).background(Palette.lime, in: RoundedRectangle(cornerRadius: 15)) }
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
        ToolbarItem(placement: .topBarTrailing) { Button { settings = true } label: { Label("Ajustes", systemImage: "gearshape").labelStyle(.titleAndIcon).font(.subheadline).foregroundStyle(Palette.lime) }.accessibilityLabel("Abrir ajustes") }
    }
}
struct TodayView: View {
    @EnvironmentObject var store: TrainingStore
    @State private var goalSettings = false
    private var today: Workout? { store.data.workouts.first { $0.weekday == TrainingCalendar.calendar.component(.weekday, from: Date()) } }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 23) {
                Eyebrow(text: Date().formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "pt_BR"))))
                EditorialTitle(text: "Um dia\nde cada vez.")
                WeekStrip()
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("Meta semanal").font(.subheadline.weight(.medium))
                        Spacer()
                        Button("Ajustar meta") { goalSettings = true }.font(.caption)
                    }
                    Text("\(TrainingCalendar.trainingDays(store.data.history, in: TrainingCalendar.calendar.dateInterval(of: .weekOfYear, for: Date())!).count) de \(store.data.weeklyGoal) dias com atividade registrada").font(.subheadline).foregroundStyle(Palette.lime)
                    Text("De segunda a domingo. Tênis, musculação e cardio contam. Duas atividades no mesmo dia contam como um dia. A meta não define os dias do seu plano.").font(.caption).foregroundStyle(Palette.secondary)
                }.padding(18).background(Palette.card, in: RoundedRectangle(cornerRadius: 16))
                Label("\(TrainingCalendar.streak(store.data.history, goal: store.data.weeklyGoal)) semanas de constância", systemImage: "flame").font(.caption).foregroundStyle(Palette.lime)
                if let active = store.data.active, let workout = store.data.workouts.first(where: { $0.id == active.workoutID }) {
                    VStack(alignment: .leading, spacing: 13) {
                        Eyebrow(text: "Treino em andamento")
                        Text(active.name).font(.title2)
                        NavigationLink { SessionView(workout: workout) } label: { Label("Retomar treino", systemImage: "play.fill").frame(maxWidth: .infinity).padding().background(Palette.lime, in: RoundedRectangle(cornerRadius: 12)).foregroundStyle(Palette.background) }
                    }.padding(20).background(Palette.card, in: RoundedRectangle(cornerRadius: 20))
                }
                if let w = today {
                    NavigationLink { WorkoutDetail(workoutID: w.id) } label: {
                        VStack(alignment: .leading, spacing: 14) {
                            Eyebrow(text: "Seu treino de hoje")
                            Text(w.name).font(.system(size: 29, design: .serif)).foregroundStyle(Palette.text)
                            Text(w.kind == "tennis" ? "À noite · 1 hora na quadra" : "\(w.exercises.count) exercícios · cerca de \(w.minutes) min").font(.subheadline).foregroundStyle(Palette.secondary)
                            Label("Ver treino", systemImage: "arrow.right").font(.subheadline.weight(.medium)).foregroundStyle(Palette.lime)
                        }.frame(maxWidth: .infinity, alignment: .leading).padding(23).background(Palette.card, in: RoundedRectangle(cornerRadius: 20))
                    }.buttonStyle(.plain)
                    if !w.exercises.isEmpty {
                        Eyebrow(text: "O que vem pela frente")
                        ForEach(w.exercises.prefix(3)) { e in NavigationLink { ExerciseDetail(exercise: e) } label: { ExerciseRow(exercise: e) }.buttonStyle(.plain) }
                    }
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Espaço para recuperar.").font(.system(size: 28, design: .serif))
                        Text("Hoje não há treino programado. Você pode descansar ou fazer uma caminhada leve, se estiver disposta.").foregroundStyle(Palette.secondary)
                        NavigationLink("Consultar meus treinos") { PlanView() }.foregroundStyle(Palette.lime)
                    }.padding(22).background(Palette.card, in: RoundedRectangle(cornerRadius: 20))
                }
                Text("Seu plano é editável. Se um movimento provocar ou aumentar a dor, interrompa o exercício e procure orientação.").font(.footnote).foregroundStyle(Palette.secondary)
            }.padding(24)
        }.background(Palette.background).toolbarBackground(Palette.background, for: .navigationBar)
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
                    Text(day.formatted(.dateTime.weekday(.narrow).locale(Locale(identifier: "pt_BR")))).font(.caption2).foregroundStyle(Palette.secondary)
                    Text(done ? "✓" : day.formatted(.dateTime.day())).font(.caption.weight(.medium)).frame(width: 33, height: 33)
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
                EditorialTitle(text: "No seu tempo.\nEm qualquer dia.")
                Text("Consulte os exercícios quando quiser. Você também pode iniciar um treino fora do dia programado.").font(.subheadline).foregroundStyle(Palette.secondary)
                ForEach(days, id: \.0) { day in
                    VStack(alignment: .leading, spacing: 10) {
                        Eyebrow(text: day.1)
                        let workouts = store.data.workouts.filter { $0.weekday == day.0 }
                        if workouts.isEmpty { Text("Descanso\(day.0 == 7 ? " ou caminhada leve" : "")").foregroundStyle(Palette.secondary).padding(.bottom, 10) }
                        ForEach(workouts) { w in
                            NavigationLink { WorkoutDetail(workoutID: w.id) } label: {
                                HStack { VStack(alignment: .leading, spacing: 7) { Text(w.name).font(.headline).foregroundStyle(Palette.text); Text(w.kind == "tennis" ? "1 hora · à noite" : "\(w.exercises.count) exercícios · \(w.minutes) min").font(.caption).foregroundStyle(Palette.secondary) }; Spacer(); Image(systemName: "arrow.up.right").foregroundStyle(Palette.lime) }.padding(19).background(Palette.card, in: RoundedRectangle(cornerRadius: 16))
                            }.buttonStyle(.plain)
                        }
                    }
                }
            }.padding(24)
        }.background(Palette.background)
    }
}
struct ExerciseRow: View {
    let exercise: Exercise
    var body: some View {
        HStack(spacing: 14) { Image(systemName: "figure.strengthtraining.traditional").foregroundStyle(Palette.lime).frame(width: 25); VStack(alignment: .leading, spacing: 5) { Text(exercise.name).font(.subheadline).foregroundStyle(Palette.text); Text("\(exercise.sets) séries · \(exercise.target)").font(.caption).foregroundStyle(Palette.secondary) }; Spacer(); Image(systemName: "chevron.right").font(.caption).foregroundStyle(Palette.secondary) }.padding(.vertical, 12)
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
                        Eyebrow(text: "Disponível para consultar sempre")
                        EditorialTitle(text: w.name)
                        Text("Cerca de \(w.minutes) min\(w.isStrength ? " · descanse 1–2 min entre séries" : "")").foregroundStyle(Palette.secondary).font(.subheadline)
                        if !w.exercises.isEmpty {
                            ForEach(w.exercises) { e in NavigationLink { ExerciseDetail(exercise: e) } label: { ExerciseRow(exercise: e) }.buttonStyle(.plain); Divider().overlay(Palette.card) }
                            let saved = w.exercises.filter { store.videoURL($0.id) != nil }.count
                            Label("\(saved) de \(w.exercises.filter { $0.id != "easy-cardio" }.count) vídeos salvos no iPhone", systemImage: saved == w.exercises.filter { $0.id != "easy-cardio" }.count ? "checkmark.circle" : "arrow.down.circle").font(.caption).foregroundStyle(Palette.secondary)
                        }
                        if w.isStrength {
                            if let active = store.data.active, active.workoutID != w.id {
                                Text("Existe um treino em andamento: \(active.name). Retome ou encerre essa sessão pela tela Hoje antes de iniciar outra.").font(.footnote).foregroundStyle(Palette.secondary)
                            } else {
                                LimeButton(title: store.data.active == nil ? "Iniciar este treino" : "Retomar este treino") { store.start(w); running = true }
                            }
                        } else { LimeButton(title: "Registrar atividade", icon: "plus") { manual = true } }
                        Text("Ficha inicial, ajustável à sua experiência. Use uma carga que permita mais 2–3 repetições com controle; não treine por cima de dor.").font(.footnote).foregroundStyle(Palette.secondary)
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
