import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {

    private var menuBar: MenuBarController?
    private let registry = RegistryStore()
    private let filter = FilterStore()
    private let destination = DestinationStore()
    private let auto = AutoSettings()
    private let driveWatcher = DriveWatcher()

    private var processing: Set<String> = []   // drive yang sedang/baru diproses auto-copy
    private var armed = false                   // true setelah fase startup (hindari auto-copy drive lama)

    func applicationDidFinishLaunching(_ notification: Notification) {
        Notifier.requestAuth()

        let mb = MenuBarController(registry: registry, filter: filter,
                                   destination: destination, auto: auto)
        menuBar = mb

        driveWatcher.onChange = { [weak self] in
            guard let self = self else { return }
            self.menuBar?.updateDrives(self.driveWatcher.drives)
        }
        driveWatcher.onAppear = { [weak self] drive in
            self?.handleAutoCopy(for: drive)
        }
        driveWatcher.onDisappear = { [weak self] drive in
            let key = drive.volumeUUID ?? drive.bsdName
            self?.processing.remove(key)
        }
        driveWatcher.start()

        // Jangan auto-copy drive yang sudah tercolok saat app baru dibuka.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            self?.armed = true
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        driveWatcher.stop()
    }

    // MARK: - Auto-copy (Fase 6)

    private func handleAutoCopy(for drive: DriveInfo) {
        guard auto.enabled, armed else { return }
        if let uuid = drive.volumeUUID, registry.isRegistered(uuid) { return }   // dikecualikan

        let key = drive.volumeUUID ?? drive.bsdName
        guard !processing.contains(key) else { return }

        let exts = filter.selected
        guard !exts.isEmpty, let destRoot = destination.url else { return }
        processing.insert(key)

        let order = destination.order
        let maxBytes = auto.maxBytes
        let name = drive.name
        let mountPath = drive.mountPath

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            let entries = Scanner.scan(mountPath: mountPath, exts: exts)
            let bytes = entries.reduce(Int64(0)) { $0 + $1.size }

            if entries.isEmpty {
                DispatchQueue.main.async { self.processing.remove(key) }
                return
            }

            // Gerbang ukuran: tahan bila melebihi batas.
            if maxBytes > 0 && bytes > maxBytes {
                DispatchQueue.main.async {
                    Notifier.post(L10n.shared.t("auto.held.title"),
                                  L10n.shared.t("auto.held.body", name, entries.count,
                                                ByteFormat.string(bytes), ByteFormat.string(maxBytes)))
                    self.processing.remove(key)
                }
                return
            }

            let engine = CopyEngine()
            engine.defaultChoice = .rename   // auto: jangan menimpa, simpan dua-duanya
            var stats = CopyStats()
            self.destination.withAccess { _ in
                stats = engine.copy(entries: entries, to: destRoot, order: order)
            }

            DispatchQueue.main.async {
                Notifier.post(L10n.shared.t("auto.done.title"),
                              L10n.shared.t("auto.done.body", name, stats.copied, stats.renamed,
                                            stats.skippedIdentical, stats.failed))
                self.processing.remove(key)
            }
        }
    }
}
