import SwiftUI

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
}

struct ContentView: View {
    @State private var input = ""
    @State private var messages: [ChatMessage] = [
        ChatMessage(text: "Привет. Я NOVA. О чём поговорим?", isUser: false)
    ]
    @State private var showingHistory = false

    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.026, blue: 0.04).ignoresSafeArea()
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: 22) {
                        mascot.padding(.top, 28)
                        VStack(spacing: 6) {
                            Text("NOVA")
                                .font(.system(size: 30, weight: .semibold, design: .rounded))
                                .tracking(5).foregroundStyle(.white)
                            Text("ТВОЙ ИИ. ТВОЁ ПРОСТРАНСТВО.")
                                .font(.system(size: 9, weight: .medium))
                                .tracking(2.2).foregroundStyle(.white.opacity(0.42))
                        }
                        VStack(spacing: 12) {
                            ForEach(messages) { message in
                                HStack {
                                    if message.isUser { Spacer(minLength: 48) }
                                    Text(message.text)
                                        .font(.system(size: 15))
                                        .foregroundStyle(.white.opacity(0.92))
                                        .padding(.horizontal, 16).padding(.vertical, 12)
                                        .background(message.isUser ? Color.purple.opacity(0.24) : Color.white.opacity(0.055))
                                        .clipShape(RoundedRectangle(cornerRadius: 18))
                                    if !message.isUser { Spacer(minLength: 48) }
                                }
                            }
                        }.padding(.horizontal, 20)
                    }.padding(.bottom, 20)
                }
                composer
            }
        }
        .sheet(isPresented: $showingHistory) {
            NavigationStack {
                List(messages) { message in
                    Text(message.text).listRowBackground(Color.white.opacity(0.05))
                }
                .scrollContentBackground(.hidden)
                .background(Color(red: 0.025, green: 0.026, blue: 0.04))
                .navigationTitle("История").toolbarColorScheme(.dark)
            }
        }
    }

    private var header: some View {
        HStack {
            Button { showingHistory = true } label: {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.055), in: Circle())
            }
            Spacer()
            HStack(spacing: 7) {
                Circle().fill(Color(red: 0.68, green: 0.42, blue: 1)).frame(width: 5, height: 5)
                Text("ONLINE").font(.system(size: 9, weight: .semibold))
                    .tracking(1.5).foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(.white.opacity(0.75))
                .frame(width: 42, height: 42)
                .background(.white.opacity(0.055), in: Circle())
        }.padding(.horizontal, 20).padding(.top, 8)
    }

    private var mascot: some View {
        ZStack {
            Circle().fill(Color.purple.opacity(0.13))
                .frame(width: 190, height: 190).blur(radius: 28)
            RoundedRectangle(cornerRadius: 54, style: .continuous)
                .fill(LinearGradient(colors: [
                    Color(red: 0.20, green: 0.19, blue: 0.27),
                    Color(red: 0.045, green: 0.045, blue: 0.07),
                    Color(red: 0.25, green: 0.13, blue: 0.36)
                ], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 126, height: 142)
                .overlay {
                    RoundedRectangle(cornerRadius: 54, style: .continuous)
                        .stroke(.white.opacity(0.16), lineWidth: 1)
                }
                .shadow(color: .purple.opacity(0.25), radius: 25, y: 12)
            HStack(spacing: 23) { eye; eye }.offset(y: -5)
            Ellipse().fill(Color.purple.opacity(0.9))
                .frame(width: 18, height: 5).blur(radius: 1).offset(y: 27)
            Circle().fill(.white.opacity(0.8)).frame(width: 4, height: 4).offset(x: -38, y: -45)
            Circle().fill(Color.purple.opacity(0.8)).frame(width: 5, height: 5).blur(radius: 1).offset(x: 55, y: 44)
        }.frame(height: 190)
    }

    private var eye: some View {
        Capsule().fill(Color(red: 0.78, green: 0.60, blue: 1))
            .frame(width: 17, height: 23).shadow(color: .purple.opacity(0.9), radius: 9)
    }

    private var composer: some View {
        HStack(spacing: 10) {
            TextField("Написать NOVA...", text: $input, axis: .vertical)
                .lineLimit(1...4).font(.system(size: 15)).tint(.purple).foregroundStyle(.white)
                .padding(.horizontal, 16).padding(.vertical, 13)
                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 22))
            Button(action: send) {
                Image(systemName: "arrow.up").font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white).frame(width: 46, height: 46)
                    .background(LinearGradient(colors: [.purple, Color(red: 0.36, green: 0.20, blue: 0.65)], startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
            }
            .disabled(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
        }.padding(.horizontal, 18).padding(.top, 12).padding(.bottom, 12)
            .background(.ultraThinMaterial.opacity(0.35))
    }

    private func send() {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        messages.append(ChatMessage(text: text, isUser: true))
        input = ""
        messages.append(ChatMessage(text: "Я здесь. Для настоящих ответов подключим защищённый AI-сервер.", isUser: false))
    }
}
