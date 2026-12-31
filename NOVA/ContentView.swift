import SwiftUI

struct ChatMessage: Identifiable, Codable {
    var id: UUID = UUID()
    let text: String
    let isUser: Bool
    var date: Date = Date()
}

struct ContentView: View {
    @AppStorage("nova.savedMessages") private var savedMessages = ""
    @State private var input = ""
    @State private var messages: [ChatMessage] = []
    @State private var showingHistory = false
    @State private var showingSettings = false
    @State private var isBreathing = false
    @State private var selectedPrompt: String?
    @FocusState private var inputFocused: Bool

    private let ink = Color(red: 0.018, green: 0.019, blue: 0.032)
    private let violet = Color(red: 0.60, green: 0.39, blue: 0.98)
    private let lilac = Color(red: 0.78, green: 0.67, blue: 1.0)

    private var isEmpty: Bool { messages.isEmpty }

    var body: some View {
        ZStack {
            background
            VStack(spacing: 0) {
                topBar
                if isEmpty {
                    welcomeScreen
                } else {
                    conversation
                }
                composer
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            restoreMessages()
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
                isBreathing = true
            }
        }
        .onChange(of: messages.count) { _, _ in persistMessages() }
        .sheet(isPresented: $showingHistory) { historySheet }
        .sheet(isPresented: $showingSettings) { settingsSheet }
    }

    private var background: some View {
        ZStack {
            ink.ignoresSafeArea()
            RadialGradient(colors: [violet.opacity(0.16), .clear],
                           center: .init(x: 0.5, y: 0.31), startRadius: 8, endRadius: 310)
                .ignoresSafeArea()
            LinearGradient(colors: [.white.opacity(0.025), .clear, .black.opacity(0.2)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
        }
    }

    private var topBar: some View {
        HStack {
            Button { showingHistory = true } label: {
                Image(systemName: "clock")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.78))
                    .frame(width: 43, height: 43)
                    .background(.white.opacity(0.055), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.09), lineWidth: 1))
            }
            .accessibilityLabel("История")

            Spacer()

            VStack(spacing: 3) {
                Text("N O V A")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .tracking(3.2)
                    .foregroundStyle(.white.opacity(0.94))
                HStack(spacing: 5) {
                    Circle().fill(Color.orange).frame(width: 5, height: 5)
                    Text("PREVIEW")
                        .font(.system(size: 8, weight: .medium))
                        .tracking(1.7)
                        .foregroundStyle(.white.opacity(0.42))
                }
            }

            Spacer()

            Button { showingSettings = true } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.78))
                    .frame(width: 43, height: 43)
                    .background(.white.opacity(0.055), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.09), lineWidth: 1))
            }
            .accessibilityLabel("Настройки")
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }

    private var welcomeScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                novaCore
                    .frame(height: 214)
                    .padding(.top, 8)

                VStack(spacing: 11) {
                    HStack(spacing: 7) {
                        Capsule().fill(lilac.opacity(0.8)).frame(width: 17, height: 1)
                        Text("ТВОЁ ПРОСТРАНСТВО")
                            .font(.system(size: 9, weight: .semibold))
                            .tracking(3.0)
                            .foregroundStyle(lilac.opacity(0.88))
                        Capsule().fill(lilac.opacity(0.8)).frame(width: 17, height: 1)
                    }
                    Text("Думай шире.\nСоздавай смелее.")
                        .font(.system(size: 31, weight: .semibold, design: .rounded))
                        .tracking(-1.15)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.97))
                        .lineSpacing(0)
                    Text("Твой AI-спутник для идей, решений\nи всего, что хочется воплотить.")
                        .font(.system(size: 13, weight: .regular))
                        .lineSpacing(4)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.48))
                }
                .padding(.top, 0)

                VStack(alignment: .leading, spacing: 11) {
                    HStack {
                        Text("НАЧАТЬ С")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(2.2)
                            .foregroundStyle(.white.opacity(0.38))
                        Spacer()
                        Text("ВЫБЕРИ НАПРАВЛЕНИЕ")
                            .font(.system(size: 8, weight: .medium))
                            .tracking(1.1)
                            .foregroundStyle(lilac.opacity(0.58))
                    }
                    HStack(spacing: 10) {
                        promptCard("Идеи и вдохновение", subtitle: "Найти свежий взгляд", icon: "sparkles")
                        promptCard("Объяснить сложное", subtitle: "Разложить по полочкам", icon: "circle.hexagongrid")
                    }
                    HStack(spacing: 10) {
                        promptCard("Создать проект", subtitle: "Текст, план, концепция", icon: "wand.and.stars")
                        promptCard("Свободный диалог", subtitle: "Обсудить что угодно", icon: "bubble.left.and.bubble.right")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 25)
                .padding(.bottom, 24)
            }
        }
    }

    private var novaCore: some View {
        ZStack {
            Circle()
                .fill(violet.opacity(0.20))
                .frame(width: 250, height: 250)
                .blur(radius: 52)
            NovaCreatureView()
                .frame(width: 270, height: 214)
        }
        .accessibilityLabel("Живой трёхмерный персонаж NOVA")
    }

    private func promptCard(_ title: String, subtitle: String, icon: String) -> some View {
        Button {
            input = title == "Просто поговорить" ? "Давай поговорим." : title + ": "
            inputFocused = true
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(lilac)
                    .frame(width: 31, height: 31)
                    .background(violet.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                        .lineLimit(2)
                    Text(subtitle)
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.42))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
            .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.white.opacity(0.075), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var conversation: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 16) {
                    HStack(spacing: 12) {
                        NovaCreatureView(compact: true)
                            .frame(width: 76, height: 76)
                        VStack(alignment: .leading, spacing: 5) {
                            Text("NOVA")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .tracking(2.4)
                                .foregroundStyle(.white.opacity(0.94))
                            HStack(spacing: 6) {
                                Circle().fill(violet).frame(width: 5, height: 5)
                                Text("Я СЛУШАЮ")
                                    .font(.system(size: 9, weight: .semibold))
                                    .tracking(1.8)
                                    .foregroundStyle(lilac.opacity(0.82))
                            }
                            Text("Твой интеллектуальный спутник")
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.42))
                        }
                        Spacer()
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 4)
                    ForEach(messages) { message in
                        messageRow(message)
                            .id(message.id)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .onChange(of: messages.count) { _, _ in
                guard let last = messages.last else { return }
                withAnimation(.easeOut(duration: 0.3)) {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
        }
    }

    private func messageRow(_ message: ChatMessage) -> some View {
        HStack(alignment: .top, spacing: 10) {
            if !message.isUser {
                ZStack {
                    Circle().fill(violet.opacity(0.18))
                    Circle().stroke(lilac.opacity(0.25), lineWidth: 1)
                    Image(systemName: "sparkle")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(lilac)
                }
                .frame(width: 29, height: 29)
            } else {
                Spacer(minLength: 38)
            }

            VStack(alignment: .leading, spacing: 7) {
                Text(message.isUser ? "ТЫ" : "NOVA")
                    .font(.system(size: 8, weight: .bold))
                    .tracking(1.8)
                    .foregroundStyle(message.isUser ? lilac : .white.opacity(0.4))
                Text(message.text)
                    .font(.system(size: 14))
                    .lineSpacing(4)
                    .foregroundStyle(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(message.isUser ? violet.opacity(0.17) : .white.opacity(0.045),
                        in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(message.isUser ? violet.opacity(0.22) : .white.opacity(0.065), lineWidth: 1))

            if message.isUser {
                Circle()
                    .fill(.white.opacity(0.08))
                    .overlay(Image(systemName: "person.fill").font(.system(size: 11)).foregroundStyle(.white.opacity(0.5)))
                    .frame(width: 29, height: 29)
            } else {
                Spacer(minLength: 22)
            }
        }
    }

    private var composer: some View {
        HStack(alignment: .bottom, spacing: 10) {
            HStack(alignment: .bottom, spacing: 9) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.42))
                    .padding(.bottom, 12)
                TextField("Спроси о чём угодно…", text: $input, axis: .vertical)
                    .lineLimit(1...5)
                    .font(.system(size: 14))
                    .tint(lilac)
                    .foregroundStyle(.white)
                    .focused($inputFocused)
                    .submitLabel(.send)
                    .onSubmit(send)
                    .padding(.vertical, 12)
            }
            .padding(.horizontal, 13)
            .background(Color(red: 0.075, green: 0.072, blue: 0.105),
                        in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1))

            Button(action: send) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 47, height: 47)
                    .background(LinearGradient(colors: [Color(red: 0.60, green: 0.40, blue: 0.98),
                                                        Color(red: 0.35, green: 0.20, blue: 0.67)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing),
                                in: Circle())
                    .shadow(color: violet.opacity(0.28), radius: 12, y: 4)
            }
            .disabled(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            .accessibilityLabel("Отправить")
        }
        .padding(.horizontal, 17)
        .padding(.top, 12)
        .padding(.bottom, 10)
        .background(.ultraThinMaterial.opacity(0.55))
    }

    private var historySheet: some View {
        NavigationStack {
            List {
                ForEach(messages) { message in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(message.isUser ? "ТЫ" : "NOVA")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(1.4)
                            .foregroundStyle(lilac)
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
            .background(ink)
            .navigationTitle("История")
            .toolbarColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Очистить") {
                        messages = []
                        persistMessages()
                    }
                    .foregroundStyle(lilac)
                }
            }
        }
    }

    private var settingsSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 10) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(lilac)
                    Text("Подключение ИИ")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                }
                Text("NOVA пока работает в демонстрационном режиме. Для настоящих ответов нужен защищённый сервер с подключённой AI-моделью. API-ключ нельзя хранить внутри приложения.")
                    .font(.system(size: 14))
                    .lineSpacing(4)
                    .foregroundStyle(.white.opacity(0.65))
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
            .background(ink.ignoresSafeArea())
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
              let decoded = try? JSONDecoder().decode([ChatMessage].self, from: data) else { return }
        messages = decoded
    }
}
