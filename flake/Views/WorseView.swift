import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct PromoConfig: Codable {
    let badge: String
    let title: String
    let subtitle: String
    let url: String
}

struct WorseView: View {
    static let shared = WorseView()
    @ObservedObject var qf = PosterFuncs.shared
    @StateObject private var mgr = Man.shared
    @State public var importing = false
    @State public var whichpop: whichpop?
    @State private var applyactive: applydone? = nil
    @State public var applying = false
    
    // Реклама @farmideveloper по умолчанию
    @State private var promo = PromoConfig(
        badge: "DEV • @farmideveloper",
        title: "FlowJit by @farmideveloper",
        subtitle: "Кастомные обои .tendies, софт и апдейты в Telegram",
        url: "https://t.me"
    )
    
    // Ссылка для удалённой смены рекламы через GitHub
    private let promoURL = "https://githubusercontent.com"
    
    var body: some View {
        NavigationStack {
            Form {
                // ВЕРХНИЙ РЕКЛАМНЫЙ БАННЕР @farmideveloper
                Section {
                    if let link = URL(string: promo.url) {
                        Link(destination: link) {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(promo.badge)
                                        .font(.caption2.bold())
                                        .foregroundStyle(.blue)
                                    Text(promo.title)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    Text(promo.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "arrow.up.right.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(.blue)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                
                // УПРАВЛЕНИЕ ОБОЯМИ
                Section(header: Text("FlowJit • Версия \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")")) {
                    Button("Импорт обоев (.tendies)") {
                        importing = true
                    }
                    
                    Button(mgr.status) {
                        mgr.status = "Применение..."
                        applying = true
                        Task {
                            let doit = await Task.detached(priority: .userInitiated) {
                                await qf.checkimports()
                            }.value
                            mgr.status = "Apply"
                            applying = false
                            applyactive = doit ? .success : .error
                        }
                    }
                    .disabled(qf.imports.isEmpty || applying || mgr.isstatus)
                    .alert(item: $applyactive) { alert in
                        switch alert {
                        case .success:
                            return Alert(
                                title: Text("Успешно применено!"),
                                message: Text("Нажмите кнопку ниже, чтобы открыть PosterBoard и выбрать обои."),
                                dismissButton: .default(
                                    Text("Открыть PosterBoard"),
                                    action: {
                                        if let cls = NSClassFromString("LSApplicationWorkspace") as? NSObject.Type {
                                            let workspace = cls.perform(NSSelectorFromString("defaultWorkspace"))?.takeUnretainedValue() as? NSObject
                                            _ = workspace?.perform(NSSelectorFromString("openApplicationWithBundleID:"), with: "com.apple.PosterBoard")
                                        }
                                    }
                                )
                            )
                        case .error:
                            return Alert(
                                title: Text("Ошибка применения"),
                                message: Text("Не удалось применить обои. Проверьте логи в настройках."),
                                dismissButton: .default(Text("ОК"))
                            )
                        }
                    }
                }
                
                // СПИСОК ИМПОРТИРОВАННЫХ ОБОЕВ
                Section(header: Text("Импортированные обои")) {
                    if qf.imports.isEmpty {
                        Text("Пока пусто :(")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(qf.imports) { item in
                            Text(item.name)
                        }
                        .onDelete { offsets in
                            for i in offsets {
                                qf.deleteimported(qf.imports[i])
                            }
                        }
                    }
                }
                
                // НИЖНИЙ БЛОК ССЫЛОК @farmideveloper
                Section(header: Text("Разработчик @farmideveloper"), footer: Text("Powered by FlowJit • @farmideveloper")) {
                    Link(destination: URL(string: "https://t.me")!) {
                        Label("Telegram-чат (@farmideveloper)", systemImage: "paperplane.fill")
                    }
                    Link(destination: URL(string: "https://github.com/farmi777")!) {
                        Label("GitHub автора (farmi777)", systemImage: "chevron.left.forwardslash.chevron.right")
                    }
                    Link(destination: URL(string: "https://t.me")!) {
                        Label("Купить рекламу / Связь с @farmideveloper", systemImage: "megaphone.fill")
                    }
                }
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.zip, .tendies]) { result in
                qf.importwall(result)
            }
            .onAppear {
                qf.refresh()
            }
            .task {
                await loadRemotePromo()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        whichpop = .settings
                    } label: {
                        Image(systemName: "gear")
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        whichpop = .explore
                    } label: {
                        Image(systemName: "safari")
                    }
                }
            }
            .popover(item: $whichpop) { e in
                switch e {
                case .settings:
                    SettingsView()
                case .explore:
                    WallpaperView()
                }
            }
            .navigationTitle("FlowJit")
        }
    }
    
    private func loadRemotePromo() async {
        guard let url = URL(string: promoURL),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let decoded = try? JSONDecoder().decode(PromoConfig.self, from: data) else { return }
        self.promo = decoded
    }
}

enum applydone: Identifiable {
    case success
    case error
    var id: Self { self }
}

enum whichpop: Identifiable {
    case settings
    case explore
    var id: Self { self }
}

extension UTType {
    static let tendies = UTType(filenameExtension: "tendies", conformingTo: .zip)!
}

#Preview {
    WorseView().preferredColorScheme(.dark)
}
