import SwiftUI

struct ChatMessage: Identifiable, Codable {
    var id: UUID = UUID()
    let text: String
    let isUser: Bool
    let date: Date = Date()
}

struct ContentView: View {
    @AppStorage("nova.savedMessages") private var savedMessages = ""
    @State private var input = ""
    @State private var messages: [ChatMessage] = [
        ChatMessage(text: "Привет. Я NOVA. Пока я работаю в демонстрационном режиме — скоро здесь появится настоящее подключение к ИИ.", isUser: false)
    ]
    @State private var showingHistory = false
    @State private var showingSettings = false
    @State private var mascotIsFloating = false
    @FocusState private var inputFocused: Bool

    private let background = Color(red: 0.025, green: 0.026, blue: 0.04)
    private let violet = Color(red: 0.68, green: 0.42, blue: 1)

    var body: some View {
        ZStack {
            background.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 24) {
                            mascot
                                .padding(.top, 24)
                            brand
                            if messages.count == 1 {
                                welcomeHint
                            }
                            LazyVStack(spacing: 12) {
                                ForEach(messages) { message in
                                    messageBubble(message)
                                        .id(message.id)
                                }
                            }
                            .padding(.horizontal, 18)
                        }
                        .padding(.bottom, 22)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: messages.count) { _, _ in
                        guard let last = messages.last else { return }
                        withAnimation(.easeOut(duration: 0.25)) {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
                composer
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            restoreMessages()
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                mascotIsFloating = true
            }
        }
        .onChange(of: messages.count) { _, _ in persistMessages() }
        .sheet(isPresented: $showingHistory) { historySheet }
        .sheet(isPresented: $showingSettings) { settingsSheet }
    }

    private var header: some View {
        HStack {
            Button { showingHistory = true } label: {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(.white.opacity(0.82))
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.055), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.07), lineWidth: 1))
            }
            .accessibilityLabel("История чата")

            Spacer()
            HStack(spacing: 7) {
                Circle().fill(Color.orange).frame(width: 6, height: 6)
                    .shadow(color: .orange.opacity(0.7), radius: 5)
                Text("DEMO MODE")
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.58))
            }
            Spacer()
            Button { showingSettings = true } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(.white.opacity(0.82))
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.055), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.07), lineWidth: 1))
            }
            .accessibilityLabel("Настройки")
        }
        .padding(.horizontal, 19)
        .padding(.top, 7)
        .padding(.bottom, 4)
    }

    private var mascot: some View {
        ZStack {
            Circle()
                .fill(violet.opacity(0.14))
                .frame(width: 188, height: 188)
                .blur(radius: 28)
                .scaleEffect(mascotIsFloating ? 1.12 : 0.94)

            RoundedRectangle(cornerRadius: 53, style: .continuous)
                .fill(LinearGradient(
                    colors: [
                        Color(red: 0.22, green: 0.20, blue: 0.30),
                        Color(red: 0.045, green: 0.045, blue: 0.075),
                        Color(red: 0.25, green: 0.13, blue: 0.36)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: 126, height: 140)
                .overlay {
                    RoundedRectangle(cornerRadius: 53, style: .continuous)
                        .stroke(.white.opacity(0.17), lineWidth: 1)
                }
                .overlay(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 30)
                        .fill(.white.opacity(0.07))
                        .frame(width: 45, height: 13)
                        .blur(radius: 7)
                        .rotationEffect(.degrees(-28))
                        .offset(x: 18, y: 17)
                }
                .shadow(color: violet.opacity(0.24), radius: 26, y: 14)

            HStack(spacing: 23) { eye; eye }
                .offset(y: -5)
            Ellipse()
                .fill(violet.opacity(0.95))
                .frame(width: 18, height: 5)
                .blur(radius: 1)
                .offset(y: 27)
            Circle().fill(.white.opacity(0.85))
                .frame(width: 4, height: 4)
                .offset(x: -38, y: -45)
            Circle().fill(violet.opacity(0.9))
                .frame(width: 5, height: 5)
                .blur(radius: 1)
                .offset(x: 55, y: 44)
        }
        .frame(height: 190)
        .offset(y: mascotIsFloating ? -5 : 5)
        .accessibilityLabel("Персонаж NOVA")
    }

    private var eye: some View {
        Capsule()
            .fill(Color(red: 0.80, green: 0.64, blue: 1))
            .frame(width: 17, height: 23)
            .shadow(color: violet.opacity(0.9), radius: 9)
    }

    private var brand: some View {
        VStack(spacing: 7) {
            Text("NOVA")
                .font(.system(size: 31, weight: .semibold, design: .rounded))
                .tracking(5)
                .foregroundStyle(.white)
            Text("ТВОЙ ИИ. ТВОЁ ПРОСТРАНСТВО.")
                .font(.system(size: 9, weight: .medium))
                .tracking(2.1)
                .foregroundStyle(.white.opacity(0.43))
        }
    }

    private var welcomeHint: some View {
        VStack(spacing: 8) {
            Text("ТВОЙ ЛИЧНЫЙ AI-ПРОСТРАНСТВО")
                .font(.system(size: 9, weight: .semibold))
                .tracking(1.4)
                .foregroundStyle(violet.opacity(0.85))
            Text("История сохраняется на этом устройстве.")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.45))
        }
        .padding(.top, 5)
    }

    private func messageBubble(_ message: ChatMessage) -> some View {
        HStack {
            if message.isUser { Spacer(minLength: 48) }
            VStack(alignment: .leading, spacing: 5) {
                Text(message.isUser ? "ТЫ" : "NOVA")
                    .font(.system(size: 8, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(message.isUser ? violet : .white.opacity(0.38))
                Text(message.text)
                    .font(.system(size: 15))
                    .foregroundStyle(.white.opacity(0.93))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 12)
            .background(
                message.isUser ? violet.opacity(0.19) : .white.opacity(0.055),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(.white.opacity(message.isUser ? 0.08 : 0.045), lineWidth: 1)
            }
            if !message.isUser { Spacer(minLength: 48) }
        }
    }

    private var composer: some View {
        HStack(alignment: .bottom, spacing: 10) {
            TextField("Написать NOVA...", text: $input, axis: .vertical)
                .lineLimit(1...5)
                .font(.system(size: 15))
                .tint(violet)
                .foregroundStyle(.white)
                .focused($inputFocused)
                .submitLabel(.send)
                .onSubmit(send)
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
                .background(.white.opacity(0.065), in: RoundedRectangle(cornerRadius: 22))
                .overlay {
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(.white.opacity(0.07), lineWidth: 1)
                }

            Button(action: send) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 47, height: 47)
                    .background(
                        LinearGradient(colors: [violet, Color(red: 0.36, green: 0.20, blue: 0.65)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: Circle()
                    )
                    .shadow(color: violet.opacity(0.25), radius: 12, y: 5)
            }
            .disabled(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.4 : 1)
            .accessibilityLabel("Отправить сообщение")
        }
        .padding(.horizontal, 17)
        .padding(.top, 11)
        .padding(.bottom, 10)
        .background(.ultraThinMaterial.opacity(0.4))
    }

    private var historySheet: some View {
        NavigationStack {
            List {
                ForEach(messages) { message in
                    VStack(alignment: .leading, spacing: 5) {
                        Text(message.isUser ? "ТЫ" : "NOVA")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(1)
                            .foregroundStyle(violet)
                        Text(message.text)
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    .listRowBackground(Color.white.opacity(0.045))
                }
                .onDelete { offsets in
                    messages.remove(atOffsets: offsets)
                    persistMessages()
                }
            }
            .scrollContentBackground(.hidden)
            .background(background)
            .navigationTitle("История")
            .toolbarColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Очистить") {
                        messages = []
                        persistMessages()
                    }
                    .foregroundStyle(violet)
                }
            }
        }
    }

    private var settingsSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Label("Подключение ИИ", systemImage: "sparkles")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                Text("Сейчас NOVA работает в демонстрационном режиме. Для настоящих ответов нужен защищённый сервер с подключённой AI-моделью. API-ключ нельзя хранить внутри приложения.")
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.68))
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    Circle().fill(.orange).frame(width: 7, height: 7)
                    Text("AI-сервер ещё не подключён")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.orange)
                }
                Spacer()
            }
            .padding(22)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(background.ignoresSafeArea())
            .navigationTitle("Настройки")
            .toolbarColorScheme(.dark)
        }
    }

    private func send() {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        messages.append(ChatMessage(text: text, isUser: true))
        input = ""
        inputFocused = false
        messages.append(ChatMessage(
            text: "Я получила твоё сообщение. Сейчас я в демонстрационном режиме — настоящее подключение к нейросети ещё настраивается.",
            isUser: false
        ))
        persistMessages()
    }

    private func persistMessages() {
        guard let data = try? JSONEncoder().encode(messages) else { return }
        savedMessages = data.base64EncodedString()
    }

    private func restoreMessages() {
        guard !savedMessages.isEmpty,
              let data = Data(base64Encoded: savedMessages),
              let decoded = try? JSONDecoder().decode([ChatMessage].self, from: data),
              !decoded.isEmpty else { return }
        messages = decoded
    }
}
