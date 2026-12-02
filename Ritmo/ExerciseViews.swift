import SwiftUI
import AVKit
import UIKit
import WebKit
import UniformTypeIdentifiers

private struct MuscleFocusCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let info: MuscleInfo

    private static let secondaryHighlight = Palette.lime.opacity(0.52)

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
            : AnyLayout(HStackLayout(spacing: 16))
        return layout {
            VStack(alignment: .leading, spacing: 8) {
                Eyebrow(text: "Foco")
                regionLabel(info.primaryLabels, color: Palette.lime, primary: true)
                if !info.secondaryLabels.isEmpty {
                    regionLabel(info.secondaryLabels, color: Self.secondaryHighlight, primary: false)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 8) {
                figure("Frente", back: false)
                figure("Costas", back: true)
            }
            .accessibilityHidden(true)
        }
        .padding(16)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 16))
    }

    private func regionLabel(_ labels: [String], color: Color, primary: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Image(systemName: "circle.fill").font(.system(size: 7)).foregroundStyle(color)
                .accessibilityHidden(true)
            Text((primary ? "" : "Também: ") + labels.joined(separator: " · "))
                .font(primary ? .headline : .subheadline)
                .foregroundStyle(primary ? Palette.text : Palette.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel((primary ? "Foco principal" : "Também envolvidos") + ": " + labels.joined(separator: ", "))
    }

    private func figure(_ label: String, back: Bool) -> some View {
        VStack(spacing: 4) {
            MuscleFigure(back: back, primary: info.primaryRegions, secondary: info.secondaryRegions,
                         secondaryHighlight: Self.secondaryHighlight)
                .frame(width: 51, height: 94)
            Text(label).font(.caption2).foregroundStyle(Palette.secondary)
        }
    }
}

private struct MuscleFigure: View {
    let back: Bool
    let primary: Set<MuscleRegion>
    let secondary: Set<MuscleRegion>
    let secondaryHighlight: Color

    var body: some View {
        Canvas { context, size in
            let scale = CGAffineTransform(scaleX: size.width / 64, y: size.height / 118)
            let base = Palette.secondary.opacity(0.24)
            for path in Self.silhouette {
                context.fill(path.applying(scale), with: .color(base))
            }
            let parts = back ? Self.backParts : Self.frontParts
            for (regions, paths) in parts {
                let color = !primary.isDisjoint(with: regions) ? Palette.lime : (!secondary.isDisjoint(with: regions) ? secondaryHighlight : .clear)
                for path in paths {
                    context.fill(path.applying(scale), with: .color(color))
                }
            }
        }
    }

    private static let silhouette: [Path] = [
        oval(25, 2, 14, 16),
        polygon([(28, 18), (36, 18), (39, 21), (46, 23), (46, 35), (41, 46),
                 (41, 52), (44, 59), (42, 67), (34, 69), (32, 65), (30, 69),
                 (22, 67), (20, 59), (23, 52), (23, 46), (18, 35), (18, 23), (25, 21)])
    ] + pair(polygon([(19, 23), (15, 25), (12, 31), (10, 44), (7, 50), (3, 65),
                       (4, 69), (8, 69), (11, 63), (17, 51), (18, 45), (23, 34)]))
      + pair(polygon([(22, 63), (31, 65), (30, 83), (28, 94), (27, 108),
                       (28, 114), (26, 116), (17, 116), (16, 113), (19, 107),
                       (17, 95), (18, 86), (17, 76), (18, 68)]))

    private static let shoulder = pair(oval(12.5, 25, 9, 10))
    private static let forearm = pair(polygon([(11, 47), (16, 49), (10, 62), (6, 62), (8, 52)]))
    private static let frontParts: [([MuscleRegion], [Path])] = [
        ([.chest], pair(polygon([(22, 25), (31, 24), (31, 35), (24, 36), (20, 32)]))),
        ([.frontShoulder, .sideShoulder], shoulder),
        ([.biceps], pair(polygon([(14, 36), (20, 36), (16, 45), (12, 45)]))),
        ([.forearms], forearm),
        ([.abdomen], [polygon([(24, 38), (40, 38), (38, 51), (39, 56), (32, 59), (25, 56), (26, 51)])]),
        ([.frontThigh], pair(polygon([(21, 67), (26, 67), (25, 80), (24, 91), (20, 89), (19, 77)]))),
        ([.innerThigh], pair(polygon([(27, 69), (30, 67), (29, 80), (26, 85)])))
    ]
    private static let backParts: [([MuscleRegion], [Path])] = [
        ([.upperBack], [polygon([(24, 23), (40, 23), (44, 27), (42, 38), (38, 45),
                                 (32, 48), (26, 45), (22, 38), (20, 27)])]),
        ([.lowerBack], [polygon([(26, 46), (32, 49), (38, 46), (38, 55), (32, 58), (26, 55)])]),
        ([.rearShoulder, .sideShoulder], shoulder),
        ([.triceps], pair(polygon([(14, 36), (20, 35), (17, 45), (12, 45)]))),
        ([.forearms], forearm),
        ([.glutes], pair(oval(21, 56, 10, 12))),
        ([.backThigh], pair(polygon([(20, 69), (29, 70), (28, 82), (25, 91), (20, 89), (19, 77)]))),
        ([.calves], pair(oval(19, 94, 8, 14)))
    ]

    private static func pair(_ path: Path) -> [Path] {
        [path, path.applying(CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: 64, ty: 0))]
    }

    private static func oval(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x, y: y, width: width, height: height))
    }

    private static func polygon(_ points: [(CGFloat, CGFloat)]) -> Path {
        Path { path in
            path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
            path.closeSubpath()
        }
    }
}

struct LocalVideo: View {
    let url: URL
    @State private var player: AVPlayer
    init(url: URL) { self.url = url; _player = State(initialValue: AVPlayer(url: url)) }
    var body: some View {
        VideoPlayer(player: player).frame(height: 220).clipShape(RoundedRectangle(cornerRadius: 18))
            .onDisappear { player.pause() }
            .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)) { note in
                guard let item = note.object as? AVPlayerItem, item === player.currentItem else { return }
                player.seek(to: .zero); player.play()
            }
    }
}
struct ExerciseDetail: View {
    @EnvironmentObject var store: TrainingStore
    let exercise: Exercise
    var isReference = false
    @State private var importing = false
    @State private var showOnlineVideo = false
    @State private var downloadLink = ""
    @State private var downloading = false
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                EditorialTitle(text: exercise.name)
                if let url = store.videoURL(exercise.id) {
                    LocalVideo(url: url).id("\(exercise.id)-\(store.videoRevision)")
                } else if let video = exercise.video {
                    if showOnlineVideo {
                        YouTubeVideo(video: video)
                            .frame(height: 240)
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                    } else {
                        Button { showOnlineVideo = true } label: {
                            VStack(spacing: 14) {
                                Image(systemName: "play.circle.fill").font(.system(size: 44))
                                Text("Ver demonstração").font(.headline)
                            }.frame(maxWidth: .infinity).padding(30)
                                .foregroundStyle(Palette.lime)
                                .background(Palette.card, in: RoundedRectangle(cornerRadius: 18))
                        }.buttonStyle(.plain)
                    }
                } else if let demo = ExerciseVideos.externalDemos[exercise.id] {
                    Link(destination: demo.url) {
                        VStack(spacing: 14) {
                            Image(systemName: "play.circle.fill").font(.system(size: 44))
                            Text("Ver demonstração").font(.headline)
                        }.frame(maxWidth: .infinity).padding(30)
                            .foregroundStyle(Palette.lime)
                            .background(Palette.card, in: RoundedRectangle(cornerRadius: 18))
                    }.buttonStyle(.plain)
                }
                let muscleInfo = MuscleGuide.exercises[exercise.id]
                if let muscleInfo { MuscleFocusCard(info: muscleInfo) }
                let planned: Exercise? = isReference ? store.uniqueExercises.first(where: { $0.id == exercise.id }) : exercise
                if let planned {
                    HStack {
                        stat("\(planned.sets)", exercise.id == "bike" ? "etapa" : "séries")
                        Spacer()
                        stat(planned.target, "repetições / tempo")
                    }
                    .padding(20)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: 16))
                }
                if muscleInfo != nil || exercise.video != nil || ExerciseVideos.externalDemos[exercise.id] != nil || ExerciseVideos.g4IDs.contains(exercise.id) || !["easy-cardio", "bike"].contains(exercise.id) {
                    DisclosureGroup("Mais opções") {
                        VStack(alignment: .leading, spacing: 16) {
                            if let muscleInfo {
                                Text("Músculos: " + muscleInfo.primary.joined(separator: ", "))
                                if !muscleInfo.secondary.isEmpty {
                                    Text("Também envolvidos: " + muscleInfo.secondary.joined(separator: ", "))
                                }
                            }
                            if let video = exercise.video {
                                Link("Abrir no YouTube", destination: video.watchURL)
                                if let note = video.note { Text(note) }
                            }
                            if let demo = ExerciseVideos.externalDemos[exercise.id] {
                                if exercise.video != nil { Link("Ver no MuscleWiki", destination: demo.url) }
                                Text(demo.note)
                            }
                            if ExerciseVideos.g4IDs.contains(exercise.id) {
                                Link("Guia da G4", destination: ExerciseVideos.g4GuideURL)
                            }
                            Text(exercise.equipment)
                            ForEach(exercise.cues, id: \.self) { cue in Text(cue) }
                            if !["easy-cardio", "bike"].contains(exercise.id) {
                                Button(store.videoURL(exercise.id) == nil ? "Importar vídeo" : "Trocar vídeo") { importing = true }
                                TextField("Link direto para MP4", text: $downloadLink)
                                    .textContentType(.URL).keyboardType(.URL)
                                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                                Button(downloading ? "Baixando…" : "Baixar MP4") {
                                    downloading = true
                                    Task {
                                        if await store.downloadVideo(downloadLink, id: exercise.id) { downloadLink = "" }
                                        downloading = false
                                    }
                                }.disabled(downloading || downloadLink.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                        }.padding(.top, 12)
                    }
                    .font(.subheadline)
                    .foregroundStyle(Palette.secondary)
                }
            }.padding(24)
        }.background(Palette.background).navigationBarTitleDisplayMode(.inline)
            .fileImporter(isPresented: $importing, allowedContentTypes: [.mpeg4Movie], allowsMultipleSelection: false) { result in
                switch result { case .success(let urls): if let url = urls.first { store.importVideo(url, id: exercise.id) }; case .failure(let error): store.error = error.localizedDescription }
            }
    }
    func stat(_ value: String, _ label: String) -> some View { VStack(alignment: .leading, spacing: 6) { Text(value).font(.title3); Text(label).font(.subheadline).foregroundStyle(Palette.secondary) } }
}
struct SessionView: View {
    @EnvironmentObject var store: TrainingStore
    @Environment(\.dismiss) var dismiss
    let workout: Workout
    @State private var finish = false
    @State private var discard = false
    @State private var minutes = 40
    private var completed: Int { store.data.active?.entries.values.flatMap { $0 }.filter(\.completed).count ?? 0 }
    private var total: Int { store.data.active?.entries.values.reduce(0) { $0 + $1.count } ?? 0 }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Eyebrow(text: "Treino em andamento")
                EditorialTitle(text: workout.name)
                Text("\(completed) de \(total) séries concluídas").font(.body).foregroundStyle(Palette.secondary)
                RestTimer()
                ForEach(workout.exercises) { e in
                    let setCount = store.data.active?.entries[e.id]?.count ?? e.sets
                    VStack(alignment: .leading, spacing: 15) {
                        NavigationLink { ExerciseDetail(exercise: e) } label: { ExerciseRow(exercise: e, setCount: setCount) }.buttonStyle(.plain)
                        HStack { Text(e.id == "bike" ? "Etapa" : "Série").frame(width: 40); if e.id != "bike" { Text("kg").frame(maxWidth: .infinity) }; Text(e.id == "bike" ? "Minutos" : "Reps / s").frame(maxWidth: .infinity); Text("Feito").frame(width: 44) }.font(.subheadline).foregroundStyle(Palette.secondary)
                        ForEach(0..<setCount, id: \.self) { i in
                            HStack {
                                Text("\(i+1)").frame(width: 40)
                                if e.id != "bike" {
                                TextField("—", text: Binding(get: { store.entry(e.id,i).weight }, set: { v in store.updateEntry(e.id,i) { $0.weight = v } })).keyboardType(.decimalPad).multilineTextAlignment(.center).textFieldStyle(.roundedBorder).accessibilityLabel("Peso, \(e.name), série \(i+1)")
                                }
                                TextField("—", text: Binding(get: { store.entry(e.id,i).reps }, set: { v in store.updateEntry(e.id,i) { $0.reps = v } })).keyboardType(.numberPad).multilineTextAlignment(.center).textFieldStyle(.roundedBorder).accessibilityLabel(e.id == "bike" ? "Minutos de bicicleta" : "Repetições ou segundos, \(e.name), série \(i+1)")
                                Button { store.toggle(e,i) } label: { Image(systemName: store.entry(e.id,i).completed ? "checkmark.circle.fill" : "circle").font(.title2).foregroundStyle(store.entry(e.id,i).completed ? Palette.lime : Palette.secondary).frame(width: 44, height: 44) }.accessibilityLabel("\(store.entry(e.id,i).completed ? "Desmarcar" : "Concluir") série \(i+1) de \(e.name)")
                            }
                        }
                        if e.id != "bike" && setCount < 10 {
                            Button { store.addSet(e.id) } label: {
                                Label("Adicionar série", systemImage: "plus.circle")
                            }
                            .font(.subheadline)
                            .foregroundStyle(Palette.lime)
                            .accessibilityLabel("Adicionar série a \(e.name)")
                        }
                    }.padding(16).background(Palette.card, in: RoundedRectangle(cornerRadius: 18))
                }
                LimeButton(title: "Finalizar treino", icon: "checkmark") {
                    if let started = store.data.active?.startedAt { minutes = max(1, Int(Date().timeIntervalSince(started)/60)) }
                    finish = true
                }.disabled(completed == 0)
                if completed == 0 { Text("Conclua ao menos uma série para registrar esta sessão.").font(.subheadline).foregroundStyle(Palette.secondary) }
                Button("Descartar sessão", role: .destructive) { discard = true }.frame(maxWidth: .infinity)
            }.padding(24)
        }.background(Palette.background).navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)
            .toolbar { ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Concluir") { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) } } }
            .sheet(isPresented: $finish) {
                NavigationStack {
                    Form {
                        Section("Resumo") { Text("\(completed) de \(total) séries concluídas"); Stepper("Duração: \(minutes) min", value: $minutes, in: 1...300) }
                        if completed < total { Text("Você pode salvar uma sessão parcial. Só as séries marcadas serão consideradas concluídas.") }
                        Button("Salvar treino") { store.finish(minutes: minutes); finish = false; dismiss() }
                    }.navigationTitle("Finalizar treino").toolbar { Button("Cancelar") { finish = false } }
                }.presentationDetents([.medium])
            }
            .confirmationDialog("Descartar esta sessão e seus registros?", isPresented: $discard, titleVisibility: .visible) { Button("Descartar sessão", role: .destructive) { store.discard(); dismiss() } }
    }
}
struct RestTimer: View {
    @EnvironmentObject var store: TrainingStore
    var body: some View {
        if let deadline = store.data.restDeadline {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let remaining = max(0, Int(ceil(deadline.timeIntervalSince(context.date))))
                HStack { Image(systemName: "timer"); Text(remaining > 0 ? "Descanso · \(remaining)s" : "Descanso concluído").monospacedDigit(); Spacer(); Button("Fechar") { store.data.restDeadline = nil; store.save() }.font(.subheadline) }.font(.body).padding(15).background(Palette.card, in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }
}
struct ManualActivity: View {
    @EnvironmentObject var store: TrainingStore
    @Environment(\.dismiss) var dismiss
    let workout: Workout
    @State var date = Date()
    @State private var minutes = 60
    var body: some View {
        Form {
            Section(workout.name) { DatePicker("Quando", selection: $date, in: ...Date(), displayedComponents: [.date]); Stepper("Duração: \(minutes) min", value: $minutes, in: 1...300) }
            if workout.isStrength { Text("Registra data e duração, sem preencher séries ou cargas.").font(.subheadline) }
            Button("Salvar atividade") { store.manual(workout, date: date, minutes: minutes); dismiss() }
        }.navigationTitle("Registrar atividade").onAppear { minutes = workout.minutes }.toolbar { Button("Cancelar") { dismiss() } }
    }
}
struct WorkoutEditor: View {
    @EnvironmentObject var store: TrainingStore
    @Environment(\.dismiss) var dismiss
    @State var workout: Workout
    var body: some View {
        Form {
            Section("Organização") {
                TextField("Nome", text: $workout.name)
                Picker("Dia", selection: $workout.weekday) { Text("Segunda").tag(2); Text("Terça").tag(3); Text("Quarta").tag(4); Text("Quinta").tag(5); Text("Sexta").tag(6); Text("Sábado").tag(7); Text("Domingo").tag(1) }
                Stepper("Previsão: \(workout.minutes) min", value: $workout.minutes, in: 10...120, step: 5)
            }
            ForEach(Array(workout.exercises.indices), id: \.self) { index in
                ExerciseEditor(exercise: $workout.exercises[index], catalog: store.exerciseCatalog)
            }
            Text("Para evitar registros duplicados, cada exercício deve aparecer uma única vez no mesmo treino.").font(.subheadline)
        }.navigationTitle("Editar treino").toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
            ToolbarItem(placement: .confirmationAction) { Button("Salvar") { store.replace(workout); dismiss() }.disabled(workout.name.trimmingCharacters(in: .whitespaces).isEmpty || Set(workout.exercises.map(\.id)).count != workout.exercises.count) }
        }
    }
}

struct ExerciseEditor: View {
    @Binding var exercise: Exercise
    let catalog: [Exercise]
    var body: some View {
        Section(exercise.name) {
            Stepper("\(exercise.sets) séries", value: $exercise.sets, in: 1...5)
            TextField("Repetições ou tempo", text: $exercise.target)
            Stepper("Descanso: \(exercise.restSeconds)s", value: $exercise.restSeconds, in: 0...300, step: 15)
            Picker("Exercício", selection: $exercise.id) {
                ForEach(catalog) { candidate in Text(candidate.name).tag(candidate.id) }
            }.onChange(of: exercise.id) { _, id in
                if let chosen = catalog.first(where: { $0.id == id }) {
                    exercise.name = chosen.name; exercise.equipment = chosen.equipment; exercise.cues = chosen.cues; exercise.target = chosen.target; exercise.restSeconds = chosen.restSeconds
                }
            }
        }
    }
}

/// Official embedded player. No media extraction, hidden controls or automatic playback.
struct YouTubeVideo: UIViewRepresentable {
    let video: ExerciseVideo
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = .all
        let view = WKWebView(frame: .zero, configuration: config)
        view.isOpaque = false
        view.backgroundColor = .black
        view.scrollView.isScrollEnabled = false
        let identifier = Bundle.main.bundleIdentifier ?? "com.cynara.ritmo"
        let origin = URL(string: "https://" + identifier)!
        let html = """
        <!doctype html><html><head><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="referrer" content="strict-origin-when-cross-origin"><style>html,body{margin:0;width:100%;height:100%;background:#000}iframe{width:100%;height:100%;border:0}</style></head><body><iframe src="\(video.embedURL.replacingOccurrences(of: "&", with: "&amp;"))" title="Demonstração do exercício" allow="fullscreen; encrypted-media; picture-in-picture" allowfullscreen referrerpolicy="strict-origin-when-cross-origin"></iframe></body></html>
        """
        view.loadHTMLString(html, baseURL: origin)
        return view
    }
    func updateUIView(_ view: WKWebView, context: Context) {}
    static func dismantleUIView(_ view: WKWebView, coordinator: ()) {
        view.stopLoading()
        view.loadHTMLString("", baseURL: nil)
    }
}


struct ExerciseLibraryView: View {
    @EnvironmentObject var store: TrainingStore
    @State private var query = ""
    @State private var area: ExerciseArea?
    @State private var onlyInPlan = false
    private var planIDs: Set<String> { Set(store.uniqueExercises.map(\.id)) }
    private var results: [Exercise] {
        ExerciseLibrary.search(store.exerciseCatalog, query: query, area: area, inPlan: onlyInPlan ? planIDs : nil)
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                EditorialTitle(text: "Exercícios.")
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)], spacing: 8) {
                    categoryButton("Todos", value: nil)
                    ForEach(ExerciseArea.allCases) { item in categoryButton(item.rawValue, value: item) }
                }
                Picker("Catálogo", selection: $onlyInPlan) {
                    Text("Todos").tag(false)
                    Text("Meu plano").tag(true)
                }.pickerStyle(.segmented)
                Text("\(results.count) exercícios").font(.subheadline).foregroundStyle(Palette.secondary)
                if results.isEmpty {
                    ContentUnavailableView("Nenhum exercício encontrado", systemImage: "magnifyingglass", description: Text("Tente outro nome, equipamento ou área."))
                    Button("Limpar busca e filtros") { query = ""; area = nil; onlyInPlan = false }
                }
                LazyVStack(spacing: 0) {
                    ForEach(results) { exercise in
                        NavigationLink { ExerciseDetail(exercise: exercise, isReference: true) } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(exercise.name).font(.headline).foregroundStyle(Palette.text)
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.subheadline).foregroundStyle(Palette.secondary)
                                }
                                Text(exercise.equipment).font(.subheadline).foregroundStyle(Palette.secondary)
                                HStack(spacing: 12) {
                                    if planIDs.contains(exercise.id) { Text("No meu plano").foregroundStyle(Palette.lime) }
                                    if exercise.video != nil || ExerciseVideos.externalDemos[exercise.id] != nil || store.videoURL(exercise.id) != nil { Label("Com demonstração", systemImage: "play.circle").foregroundStyle(Palette.lime) }
                                    else if !["easy-cardio", "bike"].contains(exercise.id) { Text("Vídeo pendente").foregroundStyle(Palette.secondary) }
                                }.font(.subheadline)
                            }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 18).contentShape(Rectangle())
                        }.buttonStyle(.plain)
                        Divider().overlay(Palette.card)
                    }
                }
            }.padding(24)
        }.background(Palette.background)
            .navigationTitle("Biblioteca").navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Nome ou equipamento")
    }
    private func categoryButton(_ title: String, value: ExerciseArea?) -> some View {
        let selected = area == value
        return Button { area = value } label: {
            Text(title).font(.body.weight(.medium))
                .frame(maxWidth: .infinity, minHeight: 44).padding(.horizontal, 8).padding(.vertical, 4)
                .foregroundStyle(selected ? Palette.background : Palette.text)
                .background(selected ? Palette.lime : Palette.card, in: RoundedRectangle(cornerRadius: 13))
        }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
    }

}

struct ActivityPicker: View {
    @EnvironmentObject var store: TrainingStore
    var date = Date()
    var body: some View {
        List(store.data.workouts) { workout in
            NavigationLink { ManualActivity(workout: workout, date: min(date, Date())) } label: {
                Label(workout.name, systemImage: workout.kind == "tennis" ? "figure.tennis" : "figure.strengthtraining.traditional")
            }
        }.navigationTitle("Registrar atividade")
    }
}
