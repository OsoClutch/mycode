import SwiftUI

struct ContentView: View {
    @StateObject private var alarmManager = AlarmManager()
    @StateObject private var questionVM = QuestionViewModel()
    @State private var currentTime = Date()
    @State private var selectedAnswer: Int? = nil
    @State private var canSelectAnswer = true

    let alarmTime = Calendar.current.date(from: DateComponents(hour: 4, minute: 0))!
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 30) {
                // Emergency Stop Button - Always Visible
                Button(action: {
                    alarmManager.emergencyStop()
                    questionVM.reset()
                }) {
                    Text("⚠︎ EMERGENCY STOP")
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(red: 0, green: 1, blue: 0.255))
                }
                .cornerRadius(12)
                .padding(.horizontal)
                .padding(.top, 50)

                Spacer()

                // Current Time Display
                Text(currentTime, style: .time)
                    .font(.system(size: 72, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 0, green: 1, blue: 0.255))

                // Alarm Time
                Text("ALARM: 04:00 AM")
                    .font(.system(size: 20, weight: .semibold, design: .monospaced))
                    .foregroundColor(Color(red: 0, green: 1, blue: 0.255).opacity(0.7))

                // Progress Indicator
                if alarmManager.isAlarmActive {
                    Text("ANSWERS CORRECT: \(questionVM.questionsAnswered) / 2")
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(red: 0, green: 1, blue: 0.255))
                        .padding()
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color(red: 0, green: 1, blue: 0.255), lineWidth: 2)
                        )
                }

                Spacer()

                // Question Section (only visible when alarm is active)
                if alarmManager.isAlarmActive {
                    VStack(spacing: 20) {
                        Text(questionVM.currentQuestion.questionText)
                            .font(.system(size: 22, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(12)

                        // Feedback
                        if !questionVM.showFeedback.isEmpty {
                            Text(questionVM.showFeedback)
                                .font(.system(size: 28, weight: .bold, design: .monospaced))
                                .foregroundColor(questionVM.showFeedback.contains("✓") ?
                                    Color(red: 0, green: 1, blue: 0.255) : .red)
                        }

                        // Answer Buttons
                        VStack(spacing: 15) {
                            ForEach(0..<questionVM.currentQuestion.answers.count, id: \.self) { index in
                                Button(action: {
                                    handleAnswer(index)
                                }) {
                                    Text(questionVM.currentQuestion.answers[index])
                                        .font(.system(size: 20, weight: .semibold, design: .monospaced))
                                        .foregroundColor(selectedAnswer == index ? .black : Color(red: 0, green: 1, blue: 0.255))
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(selectedAnswer == index ? Color(red: 0, green: 1, blue: 0.255) : Color.clear)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color(red: 0, green: 1, blue: 0.255), lineWidth: 3)
                                        )
                                }
                                .cornerRadius(12)
                                .disabled(!canSelectAnswer)
                            }
                        }
                    }
                    .padding(.horizontal)
                } else {
                    // Start Alarm Button
                    Button(action: {
                        alarmManager.startAlarm()
                    }) {
                        Text("START ALARM")
                            .font(.system(size: 28, weight: .bold, design: .monospaced))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 25)
                            .background(Color(red: 0, green: 1, blue: 0.255))
                    }
                    .cornerRadius(12)
                    .padding(.horizontal)
                }

                Spacer()
            }
        }
        .onReceive(timer) { _ in
            currentTime = Date()
            checkAlarmTime()
        }
    }

    private func handleAnswer(_ index: Int) {
        guard canSelectAnswer else { return }

        selectedAnswer = index
        canSelectAnswer = false

        let isCorrect = questionVM.checkAnswer(selectedIndex: index)

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if questionVM.questionsAnswered >= 2 {
                // User answered 2 questions correctly - stop alarm
                alarmManager.stopAlarm()
                questionVM.reset()
            } else {
                // Load next question
                questionVM.loadRandomQuestion()
            }

            selectedAnswer = nil
            canSelectAnswer = true
        }
    }

    private func checkAlarmTime() {
        let calendar = Calendar.current
        let currentHour = calendar.component(.hour, from: currentTime)
        let currentMinute = calendar.component(.minute, from: currentTime)

        if currentHour == 4 && currentMinute == 0 && !alarmManager.isAlarmActive {
            alarmManager.startAlarm()
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
