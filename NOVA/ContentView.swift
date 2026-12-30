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
                    Text("DEMO MODE")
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
                Spacer(minLength: 28)
                novaCore
                    .frame(height: 252)
                VStack(spacing: 10) {
                    Text("ТВОЁ ПРОСТРАНСТВО")
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(3.1)
                        .foregroundStyle(lilac.opacity(0.85))
                    Text("Думай шире.\nСоздавай смелее.")
                        .font(.system(size: 32, weight: .medium, design: .rounded))
                        .tracking(-0.9)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.96))
                        .lineSpacing(1)
                    Text("Я NOVA. Твой интеллектуальный спутник\nдля идей, задач и новых открытий.")
                        .font(.system(size: 13, weight: .regular))
                        .lineSpacing(4)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.48))
                }
                .padding(.top, 4)

                VStack(alignment: .leading, spacing: 12) {
                    Text("С ЧЕГО НАЧНЁМ?")
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(2)
                        .foregroundStyle(.white.opacity(0.36))
                        .padding(.leading, 3)
                    HStack(spacing: 9) {
                        promptCard("Придумать идею", subtitle: "Найти новое направление", icon: "sparkles")
                        promptCard("Разобраться", subtitle: "Объяснить сложное просто", icon: "circle.hexagongrid")
                    }
                    HStack(spacing: 9) {
                        promptCard("Создать что-то", subtitle: "Текст, план или концепт", icon: "wand.and.stars")
                        promptCard("Просто поговорить", subtitle: "Обсудить любую тему", icon: "bubble.left.and.bubble.right")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 34)
                .padding(.bottom, 28)
            }
        }
    }

    private var novaCore: some View {
        ZStack {
            Circle()
                .fill(violet.opacity(0.20))
                .frame(width: 208, height: 208)
                .blur(radius: 42)
                .scaleEffect(isBreathing ? 1.16 : 0.91)

            Circle()
                .stroke(LinearGradient(colors: [.white.opacity(0.02), lilac.opacity(0.46), violet.opacity(0.08)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                .frame(width: 210, height: 210)
                .rotationEffect(.degrees(isBreathing ? 18 : -10))

            Circle()
                .trim(from: 0.08, to: 0.78)
                .stroke(LinearGradient(colors: [lilac.opacity(0.85), violet.opacity(0.08)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
                .frame(width: 184, height: 184)
                .rotationEffect(.degrees(isBreathing ? 28 : -12))

            ZStack {
                Circle()
                    .fill(RadialGradient(colors: [Color(red: 0.28, green: 0.22, blue: 0.43),
                                                  Color(red: 0.075, green: 0.065, blue: 0.12),
                                                  Color(red: 0.025, green: 0.025, blue: 0.045)],
                                         center: .init(x: 0.36, y: 0.28), startRadius: 2, endRadius: 112))
                    .frame(width: 148, height: 148)
                    .overlay(Circle().stroke(.white.opacity(0.20), lineWidth: 1))
                    .shadow(color: violet.opacity(0.32), radius: 32, y: 12)
                Circle()
                    .fill(LinearGradient(colors: [.white.opacity(0.16), .clear],
                                         startPoint: .topLeading, endPoint: .center))
                    .frame(width: 148, height: 148)
                    .blur(radius: 2)
                HStack(spacing: 22) {
                    eye
                    eye
                }
                .offset(y: -3)
                Capsule()
                    .fill(lilac.opacity(0.9))
                    .frame(width: 15, height: 3)
                    .blur(radius: 2)
                    .offset(y: 27)
                Circle().fill(.white.opacity(0.9)).frame(width: 4, height: 4)
                    .offset(x: -48, y: -45)
            }
            .offset(y: isBreathing ? -4 : 4)
            .rotationEffect(.degrees(isBreathing ? 1.2 : -1.2))

            Circle().fill(lilac).frame(width: 4, height: 4)
                .shadow(color: lilac, radius: 8)
                .offset(x: 111, y: -40)
            Circle().fill(violet.opacity(0.9)).frame(width: 3, height: 3)
                .shadow(color: violet, radius: 7)
                .offset(x: -106, y: 49)
        }
        .accessibilityLabel("Светящийся персонаж NOVA")
    }

    private var eye: some View {
        Capsule()
            .fill(LinearGradient(colors: [.white, lilac, violet.opacity(0.8)],
                                 startPoint: .top, endPoint: .bottom))
            .frame(width: 13, height: 20)
            .shadow(color: lilac.opacity(0.9), radius: 9)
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
                        .lineLimit(1)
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
                    HStack(spacing: 8) {
                        Circle().fill(violet).frame(width: 5, height: 5)
                        Text("РАЗГОВОР С NOVA")
                            .font(.system(size: 9, weight: .semibold))
                            .tracking(2)
                            .foregroundStyle(.white.opacity(0.35))
                        Spacer()
                    }
                    .padding(.top, 18)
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
