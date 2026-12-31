import SwiftUI
import PDFKit
import UniformTypeIdentifiers

struct ChatMessage: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var text: String
    var isUser: Bool
    var date: Date = Date()
}

struct ChatConversation: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var messages: [ChatMessage] = []
    var updatedAt: Date = Date()
}

struct ContentView: View {
    @AppStorage("nova.conversations.v2") private var storedConversations = ""
    @State private var conversations: [ChatConversation] = []
    @State private var selectedID: UUID?
    @State private var input = ""
    @State private var showingHistory = false
    @State private var showingSettings = false
    @State private var showingRename = false
    @State private var renameValue = ""
    @State private var showingConnectionNotice = false
    @State private var connectionTitle = "NOVA"
    @State private var connectionMessage = ""
    @State private var isSending = false
    @State private var hasConnectedToAI = false
    @State private var hasConnectionError = false
    @StateObject private var voiceInput = NOVAVoiceInput()
    @State private var showingFileImporter = false
    @State private var attachmentNotice = ""
    @State private var showingAttachmentNotice = false
    @FocusState private var inputFocused: Bool

    private let ink = Color(red: 0.018, green: 0.019, blue: 0.032)
    private let violet = Color(red: 0.60, green: 0.39, blue: 0.98)
    private let lilac = Color(red: 0.78, green: 0.67, blue: 1.0)

    private var selectedConversation: ChatConversation? {
        conversations.first(where: { $0.id == selectedID })
    }
    private var messages: [ChatMessage] { selectedConversation?.messages ?? [] }
    private var isEmpty: Bool { messages.isEmpty }

    var body: some View {
        ZStack {
            background
            VStack(spacing: 0) {
                topBar
                if isEmpty {
                    welcomeScreen
                } else {
                    conversationView
                }
                composer
            }
        }
        .preferredColorScheme(.dark)
        .onAppear(perform: restoreConversations)
        .onChange(of: conversations) { _, _ in persistConversations() }
        .sheet(isPresented: $showingHistory) { historySheet }
        .sheet(isPresented: $showingSettings) { settingsSheet }
        .fileImporter(isPresented: $showingFileImporter, allowedContentTypes: [.pdf, .plainText], allowsMultipleSelection: false, onCompletion: handleFileImport)
        .alert("Файл", isPresented: $showingAttachmentNotice) {
            Button("Понятно", role: .cancel) {}
        } message: { Text(attachmentNotice) }
        .onDisappear { voiceInput.stop() }
        .alert("Название диалога", isPresented: $showingRename) {
            TextField("Название", text: $renameValue)
            Button("Отмена", role: .cancel) {}
            Button("Сохранить") { renameConversation() }
        } message: {
            Text("Придумай короткое название для этого чата.")
        }
        .alert(connectionTitle, isPresented: $showingConnectionNotice) {
            Button("Понятно", role: .cancel) {}
            Button("Настройки") { showingSettings = true }
        } message: {
            Text(connectionMessage)
        }
    }

    private var background: some View {
        ZStack {
            ink.ignoresSafeArea()
            RadialGradient(colors: [violet.opacity(0.17), .clear],
                           center: .init(x: 0.5, y: 0.30), startRadius: 8, endRadius: 330)
                .ignoresSafeArea()
            LinearGradient(colors: [.white.opacity(0.025), .clear, .black.opacity(0.22)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
        }
    }

    private var topBar: some View {
        HStack {
            Button { showingHistory = true } label: {
                Image(systemName: "square.stack")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.82))
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.055), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.09), lineWidth: 1))
            }
            .accessibilityLabel("Диалоги")

            Spacer()

            VStack(spacing: 4) {
                Text("N O V A")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .tracking(3.2)
                    .foregroundStyle(.white.opacity(0.96))
                HStack(spacing: 5) {
                    Circle().fill(hasConnectedToAI ? Color.green : Color.orange).frame(width: 5, height: 5)
                    Text(hasConnectedToAI ? "AI ONLINE" : (hasConnectionError ? "AI ISSUE" : "AI READY"))
                        .font(.system(size: 8, weight: .semibold))
                        .tracking(1.6)
                        .foregroundStyle(.white.opacity(0.43))
                }
            }

            Spacer()

            Menu {
                Button("Новый диалог", systemImage: "square.and.pencil", action: createConversation)
                Button("Настройки", systemImage: "gearshape") { showingSettings = true }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.82))
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.055), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.09), lineWidth: 1))
            }
            .accessibilityLabel("Меню NOVA")
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }

    private var welcomeScreen: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(violet.opacity(0.20))
                        .frame(width: 250, height: 250)
                        .blur(radius: 55)
                    NovaCreatureView()
                        .frame(width: 280, height: 225)
                }
                .frame(height: 228)
                .padding(.top, 7)

                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        Capsule().fill(lilac.opacity(0.75)).frame(width: 18, height: 1)
                        Text("ТВОЁ ПРОСТРАНСТВО")
                            .font(.system(size: 9, weight: .semibold))
                            .tracking(3)
                            .foregroundStyle(lilac.opacity(0.88))
                        Capsule().fill(lilac.opacity(0.75)).frame(width: 18, height: 1)
                    }
                    Text("Думай шире.\nСоздавай смелее.")
                        .font(.system(size: 32, weight: .semibold, design: .rounded))
                        .tracking(-1.2)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.97))
                    Text("Место для идей, решений\nи всего, что хочется воплотить.")
                        .font(.system(size: 13))
                        .lineSpacing(4)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.48))
                }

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
                .padding(.top, 27)
                .padding(.bottom, 25)
            }
        }
    }

    private func promptCard(_ title: String, subtitle: String, icon: String) -> some View {
        Button {
            input = title == "Свободный диалог" ? "" : title + ": "
            inputFocused = true
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(lilac)
                    .frame(width: 32, height: 32)
                    .background(violet.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.92))
                        .lineLimit(2)
                    Text(subtitle)
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.43))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 76, alignment: .leading)
            .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(.white.opacity(0.075), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var conversationView: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 15) {
                    HStack(spacing: 11) {
                        NovaCreatureView(compact: true)
                            .frame(width: 70, height: 70)
                        VStack(alignment: .leading, spacing: 5) {
                            Text("NOVA")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .tracking(2.4)
                                .foregroundStyle(.white.opacity(0.94))
                            HStack(spacing: 6) {
                                Circle().fill(hasConnectedToAI ? Color.green : Color.orange).frame(width: 5, height: 5)
                                Text(hasConnectedToAI ? "НА СВЯЗИ" : "ГОТОВА К ДИАЛОГУ")
                                    .font(.system(size: 8, weight: .semibold))
                                    .tracking(1.1)
                                    .foregroundStyle(.white.opacity(0.48))
                            }
                            Text("Твой интеллектуальный спутник")
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.42))
                            Text(selectedConversation?.title ?? "Новый диалог")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(lilac.opacity(0.72))
                                .lineLimit(1)
                        }
                        Spacer()
                        Menu {
                            Button("Переименовать", systemImage: "pencil") {
                                renameValue = selectedConversation?.title ?? ""
                                showingRename = true
                            }
                            Button("Новый диалог", systemImage: "plus") {
                                createConversation()
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundStyle(.white.opacity(0.65))
                                .frame(width: 38, height: 38)
                                .background(.white.opacity(0.05), in: Circle())
                        }
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 5)

                    ForEach(messages) { message in
                        messageRow(message)
                            .id(message.id)
                    }
                    if isSending {
                        HStack(spacing: 10) {
                            NovaCreatureView(compact: true).frame(width: 34, height: 34)
                            VStack(alignment: .leading, spacing: 5) {
                                Text("NOVA").font(.system(size: 8, weight: .bold)).tracking(1.8).foregroundStyle(lilac.opacity(0.75))
                                HStack(spacing: 7) {
                                    ProgressView().tint(lilac).scaleEffect(0.72)
                                    Text("Формирую ответ…").font(.system(size: 11)).foregroundStyle(.white.opacity(0.48))
                                }
                            }
                            Spacer()
                        }
                        .padding(.leading, 3)
                        .id("nova-thinking")
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .onChange(of: messages.count) { _, _ in
                guard let last = messages.last else { return }
                withAnimation(.easeOut(duration: 0.28)) {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
        }
    }

    private func messageRow(_ message: ChatMessage) -> some View {
        HStack(alignment: .top, spacing: 9) {
            if !message.isUser {
                Image(systemName: "sparkle")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(lilac)
                    .frame(width: 29, height: 29)
                    .background(violet.opacity(0.18), in: Circle())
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
                    .foregroundStyle(.white.opacity(0.92))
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
                Image(systemName: "person.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.5))
                    .frame(width: 29, height: 29)
                    .background(.white.opacity(0.08), in: Circle())
            } else {
                Spacer(minLength: 22)
            }
        }
    }

    private var composer: some View {
        HStack(alignment: .bottom, spacing: 10) {
            HStack(alignment: .bottom, spacing: 8) {
                Button { showingFileImporter = true } label: {
                    Image(systemName: "paperclip")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(lilac.opacity(0.9))
                        .frame(width: 30, height: 42)
                }
                .accessibilityLabel("Прикрепить PDF или TXT")
                TextField("Напиши сообщение…", text: $input, axis: .vertical)
                    .lineLimit(1...5)
                    .font(.system(size: 14))
                    .tint(lilac)
                    .foregroundStyle(.white)
                    .focused($inputFocused)
                    .disabled(isSending)
                    .submitLabel(.send)
                    .onSubmit(send)
                    .padding(.vertical, 12)
                Button {
                    voiceInput.toggle { transcript in
                        input = transcript
                        inputFocused = true
                    }
                } label: {
                    Image(systemName: voiceInput.isRecording ? "stop.circle.fill" : "mic")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(voiceInput.isRecording ? Color.red : lilac.opacity(0.9))
                        .frame(width: 30, height: 42)
                }
                .disabled(isSending)
                .accessibilityLabel(voiceInput.isRecording ? "Остановить запись" : "Голосовой ввод")
            }
            .padding(.horizontal, 13)
            .background(Color(red: 0.075, green: 0.072, blue: 0.105),
                        in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1))

            Button(action: send) {
                Group {
                    if isSending {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 16, weight: .bold))
                    }
                }
                .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(LinearGradient(colors: [Color(red: 0.60, green: 0.40, blue: 0.98),
                                                        Color(red: 0.35, green: 0.20, blue: 0.67)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing),
                                in: Circle())
                    .shadow(color: violet.opacity(0.28), radius: 12, y: 4)
            }
            .disabled(isSending || input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(isSending || input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            .accessibilityLabel("Отправить")
        }
        .padding(.horizontal, 17)
        .padding(.top, 11)
        .padding(.bottom, 10)
        .background(.ultraThinMaterial.opacity(0.55))
    }

    private var historySheet: some View {
        NavigationStack {
            Group {
                if conversations.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "bubble.left.and.bubble.right")
                            .font(.system(size: 30, weight: .light))
                            .foregroundStyle(lilac.opacity(0.7))
                        Text("Пока нет диалогов")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.white.opacity(0.7))
                        Text("Начни новый разговор с NOVA.")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.4))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(ink)
                } else {
                    List {
                        ForEach(conversations.sorted(by: { $0.updatedAt > $1.updatedAt })) { conversation in
                            Button {
                                selectedID = conversation.id
                                showingHistory = false
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "bubble.left")
                                        .foregroundStyle(lilac)
                                        .frame(width: 34, height: 34)
                                        .background(violet.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(conversation.title)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundStyle(.white.opacity(0.92))
                                            .lineLimit(1)
                                        Text(conversation.messages.last?.text ?? "Новый диалог")
                                            .font(.system(size: 11))
                                            .foregroundStyle(.white.opacity(0.4))
                                            .lineLimit(1)
                                    }
                                    Spacer()
                                    if conversation.id == selectedID {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(lilac)
                                    }
                                }
                                .padding(.vertical, 5)
                            }
                            .listRowBackground(Color.white.opacity(0.045))
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) { deleteConversation(conversation.id) } label: {
                                    Label("Удалить", systemImage: "trash")
                                }
                            }
                            .swipeActions(edge: .leading) {
                                Button {
                                    selectedID = conversation.id
                                    renameValue = conversation.title
                                    showingHistory = false
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                        showingRename = true
                                    }
                                } label: {
                                    Label("Название", systemImage: "pencil")
                                }
                                .tint(violet)
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .background(ink)
                }
            }
            .navigationTitle("Диалоги")
            .toolbarColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: createConversation) {
                        Image(systemName: "plus")
                            .foregroundStyle(lilac)
                    }
                }
            }
        }
    }

    private var settingsSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 18))
                            .foregroundStyle(lilac)
                            .frame(width: 42, height: 42)
                            .background(violet.opacity(0.16), in: RoundedRectangle(cornerRadius: 13))
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Интеллект NOVA")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(.white)
                            Text("Состояние подключения")
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.42))
                        }
                    }
                    HStack(spacing: 8) {
                        Circle().fill(hasConnectedToAI ? Color.green : Color.orange).frame(width: 7, height: 7)
                        Text(hasConnectedToAI ? "AI-сервер отвечает" : "Ожидает первого успешного ответа")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(hasConnectedToAI ? .green : .orange)
                    }
                    .padding(13)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.orange.opacity(0.07), in: RoundedRectangle(cornerRadius: 13))
                    Text("Интерфейс и локальное сохранение диалогов работают отдельно от AI-модели. Для настоящих ответов нужен сервер, который безопасно обращается к провайдеру нейросети. Секретный API-ключ нельзя помещать в приложение.")
                        .font(.system(size: 13))
                        .lineSpacing(5)
                        .foregroundStyle(.white.opacity(0.62))
                    Divider().overlay(.white.opacity(0.08))
                    settingsRow("Версия интерфейса", value: "NOVA Preview")
                    settingsRow("Хранение диалогов", value: "На этом устройстве")
                    settingsRow("Платформа", value: "iOS 17 и новее")
                }
                .padding(22)
            }
            .background(ink.ignoresSafeArea())
            .navigationTitle("Настройки")
            .toolbarColorScheme(.dark)
        }
    }

    private func settingsRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.white.opacity(0.55))
            Spacer()
            Text(value).foregroundStyle(.white.opacity(0.85))
        }
        .font(.system(size: 12))
    }

    private func createConversation() {
        let conversation = ChatConversation(title: "Новый диалог")
        conversations.insert(conversation, at: 0)
        selectedID = conversation.id
        showingHistory = false
        input = ""
    }

    private func renameConversation() {
        guard let index = conversations.firstIndex(where: { $0.id == selectedID }) else { return }
        let title = renameValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        conversations[index].title = String(title.prefix(48))
        conversations[index].updatedAt = Date()
    }

    private func deleteConversation(_ id: UUID) {
        conversations.removeAll { $0.id == id }
        if selectedID == id { selectedID = conversations.first?.id }
    }

    private func send() {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isSending else { return }
        if selectedID == nil {
            let conversation = ChatConversation(title: makeTitle(from: text))
            conversations.insert(conversation, at: 0)
            selectedID = conversation.id
        }
        guard let conversationID = selectedID,
              let index = conversations.firstIndex(where: { $0.id == conversationID }) else { return }

        conversations[index].messages.append(ChatMessage(text: text, isUser: true))
        if conversations[index].messages.count == 1 && conversations[index].title == "Новый диалог" {
            conversations[index].title = makeTitle(from: text)
        }
        conversations[index].updatedAt = Date()
        input = ""
        inputFocused = false
        isSending = true
        hasConnectionError = false
        let history = conversations[index].messages.map {
            NOVAChatMessage(role: $0.isUser ? "user" : "assistant", content: $0.text)
        }

        Task {
            defer { isSending = false }
            do {
                let reply = try await NOVAAIService.send(history)
                hasConnectedToAI = true
                hasConnectionError = false
                guard let currentIndex = conversations.firstIndex(where: { $0.id == conversationID }) else { return }
                conversations[currentIndex].messages.append(ChatMessage(text: reply, isUser: false))
                conversations[currentIndex].updatedAt = Date()
            } catch {
                hasConnectedToAI = false
                hasConnectionError = true
                connectionTitle = "NOVA пока не подключена"
                connectionMessage = error.localizedDescription
                showingConnectionNotice = true
            }
        }
    }

    private func handleFileImport(_ result: Result<[URL], Error>) {
        do {
            guard let url = try result.get().first else { return }
            let granted = url.startAccessingSecurityScopedResource()
            defer { if granted { url.stopAccessingSecurityScopedResource() } }
            let extracted: String
            if url.pathExtension.lowercased() == "pdf" {
                guard let document = PDFDocument(url: url), let text = document.string else {
                    throw NSError(domain: "NOVAFile", code: 1, userInfo: [NSLocalizedDescriptionKey: "Не удалось прочитать текст в этом PDF."])
                }
                extracted = text
            } else {
                let data = try Data(contentsOf: url)
                guard let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .utf16) else {
                    throw NSError(domain: "NOVAFile", code: 2, userInfo: [NSLocalizedDescriptionKey: "Файл TXT имеет неподдерживаемую кодировку."])
                }
                extracted = text
            }
            let cleaned = extracted.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleaned.isEmpty else {
                throw NSError(domain: "NOVAFile", code: 3, userInfo: [NSLocalizedDescriptionKey: "В файле не найден текст."])
            }
            let limited = String(cleaned.prefix(24_000))
            let attachment = "Проанализируй содержимое прикреплённого файла «\(url.lastPathComponent)»:\n\n\(limited)"
            input = input.isEmpty ? attachment : input + "\n\n" + attachment
            inputFocused = true
        } catch {
            attachmentNotice = error.localizedDescription
            showingAttachmentNotice = true
        }
    }

    private func makeTitle(from text: String) -> String {
        let clean = text.replacingOccurrences(of: "\n", with: " ")
        return String(clean.prefix(34)) + (clean.count > 34 ? "…" : "")
    }

    private func persistConversations() {
        guard let data = try? JSONEncoder().encode(conversations) else { return }
        storedConversations = data.base64EncodedString()
    }

    private func restoreConversations() {
        guard !storedConversations.isEmpty,
              let data = Data(base64Encoded: storedConversations),
              let decoded = try? JSONDecoder().decode([ChatConversation].self, from: data) else { return }
        conversations = decoded
        if selectedID == nil || !decoded.contains(where: { $0.id == selectedID }) {
            selectedID = decoded.first?.id
        }
    }
}
