// Spanish C1 Trainer v3.6 – Real Learning Data Version
// SwiftUI prototype focusing on authentic learning analytics

import SwiftUI
import Foundation

@main
struct SpanishC1TrainerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var sessionActive = false
    @State private var performanceData: [SessionStats] = []

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("Spanish C1 Trainer v3.6")
                    .font(.largeTitle.bold())

                Text("Solo datos reales – progreso auténtico.")
                    .foregroundStyle(.secondary)

                Button("Iniciar nueva sesión") {
                    sessionActive = true
                }
                .buttonStyle(.borderedProminent)
                .padding()

                ProgressChart(performanceData: performanceData)
                    .frame(height: 200)
                    .padding()

                Spacer()
            }
            .sheet(isPresented: $sessionActive) {
                ExerciseSessionView(onComplete: { stats in
                    performanceData.append(stats)
                    sessionActive = false
                })
            }
        }
    }
}

struct ExerciseSessionView: View {
    @Environment(\.dismiss) private var dismiss
    let onComplete: (SessionStats) -> Void

    @State private var currentQuestion = 0
    @State private var correctAnswers = 0

    @State private var questions: [Question] = SampleData.questions.shuffled()

    var body: some View {
        VStack(spacing: 20) {
            Text("Pregunta \(currentQuestion + 1) de \(questions.count)")
                .font(.headline)

            Text(questions[currentQuestion].text)
                .font(.title3)
                .padding()

            ForEach(questions[currentQuestion].options.indices, id: \.self) { i in
                Button(questions[currentQuestion].options[i]) {
                    handleAnswer(i)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(.gray.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding()
    }

    func handleAnswer(_ index: Int) {
        let question = questions[currentQuestion]
        if index == question.correctIndex { correctAnswers += 1 }

        if currentQuestion < questions.count - 1 {
            currentQuestion += 1
        } else {
            let stats = SessionStats(
                date: Date(),
                accuracy: Double(correctAnswers) / Double(questions.count) * 100.0
            )
            onComplete(stats)
            dismiss()
        }
    }
}

struct ProgressChart: View {
    let performanceData: [SessionStats]

    var body: some View {
        GeometryReader { geometry in
            Path { path in
                guard performanceData.count > 1 else { return }
                let step = geometry.size.width / CGFloat(performanceData.count - 1)
                for (i, stat) in performanceData.enumerated() {
                    let x = CGFloat(i) * step
                    let y = geometry.size.height * (1 - CGFloat(stat.accuracy / 100))
                    if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
                    else { path.addLine(to: CGPoint(x: x, y: y)) }
                }
            }
            .stroke(.blue, lineWidth: 2)
        }
    }
}

struct Question {
    let text: String
    let options: [String]
    let correctIndex: Int
}

struct SessionStats: Identifiable {
    let id = UUID()
    let date: Date
    let accuracy: Double
}

struct SampleData {
    static let questions: [Question] = [
        Question(text: "Cuando yo ___ a Madrid, ya vivía allí mi hermano.", options: ["fui", "iba", "he ido", "voy"], correctIndex: 0),
        Question(text: "Ojalá que mañana no ___ tanto calor.", options: ["hace", "haga", "hará", "hizo"], correctIndex: 1),
        Question(text: "Si tuviera más tiempo, ___ más a menudo.", options: ["viajaría", "viajo", "viajé", "viajaré"], correctIndex: 0),
        Question(text: "No creo que Marta ___ venir hoy.", options: ["puede", "podría", "pueda", "pudo"], correctIndex: 2)
    ]
}
