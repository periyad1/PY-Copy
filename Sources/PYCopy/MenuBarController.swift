import AppKit

/// Menu bar PY-Copy (dwibahasa: Indonesia / English).
final class MenuBarController: NSObject {

    private let statusItem: NSStatusItem
    private let registry: RegistryStore
    private let filter: FilterStore
    private let destination: DestinationStore
    private let auto: AutoSettings
    private let L = L10n.shared
    private let version = "0.1.0"
    private var drives: [DriveInfo] = []
    private lazy var aboutController = AboutWindowController(version: version)

    init(registry: RegistryStore, filter: FilterStore, destination: DestinationStore, auto: AutoSettings) {
        self.registry = registry
        self.filter = filter
        self.destination = destination
        self.auto = auto
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()
        configureButton()
        buildMenu()
    }

    func updateDrives(_ drives: [DriveInfo]) {
        self.drives = drives
        buildMenu()
    }

    private func configureButton() {
        guard let button = statusItem.button else { return }
        button.toolTip = "PY-Copy"
        if var img = NSImage(systemSymbolName: "doc.on.doc", accessibilityDescription: "PY-Copy") {
            let cfg = NSImage.SymbolConfiguration(pointSize: 15, weight: .regular)
            img = img.withSymbolConfiguration(cfg) ?? img
            img.isTemplate = true
            button.image = img
            button.imagePosition = .imageOnly
        } else {
            button.title = "PY"
        }
    }

    private func buildMenu() {
        let menu = NSMenu()
        menu.autoenablesItems = false

        addDisabled(menu, "PY-Copy \(version)")
        menu.addItem(.separator())

        addDisabled(menu, L.t("drives.header"))
        if drives.isEmpty {
            addDisabled(menu, L.t("drives.none"))
        } else {
            for d in drives { menu.addItem(driveItem(d)) }
        }
        menu.addItem(registeredSubmenu())
        menu.addItem(.separator())

        menu.addItem(typesSubmenu())
        menu.addItem(.separator())

        destinationSection(into: menu)
        menu.addItem(.separator())

        menu.addItem(makeItem(L.t("copyNow"), #selector(copyNow), "c"))
        menu.addItem(makeItem(L.t("scan"), #selector(scanDrive), "s"))
        menu.addItem(.separator())
        menu.addItem(automationSubmenu())
        menu.addItem(languageSubmenu())
        menu.addItem(.separator())
        menu.addItem(makeItem(L.t("about"), #selector(about), ""))
        menu.addItem(makeItem(L.t("quit"), #selector(quit), "q"))

        statusItem.menu = menu
    }

    // MARK: - Drive items

    private func driveItem(_ d: DriveInfo) -> NSMenuItem {
        guard let uuid = d.volumeUUID else {
            let item = NSMenuItem(title: L.t("drive.noUUID", d.name), action: nil, keyEquivalent: "")
            item.isEnabled = false
            item.toolTip = "Mount: \(d.mountPath)\nBSD: \(d.bsdName)"
            return item
        }
        let short = String(uuid.prefix(8))
        let registered = registry.isRegistered(uuid)
        let suffix = registered ? L.t("drive.excluded") : ""
        let item = NSMenuItem(title: "\(d.name) — \(short)…\(suffix)",
                              action: #selector(toggleRegister(_:)), keyEquivalent: "")
        item.target = self
        item.representedObject = uuid
        item.state = registered ? .on : .off
        item.toolTip = L.t("drive.tooltip", uuid, d.mountPath, d.bsdName)
        return item
    }

    private func registeredSubmenu() -> NSMenuItem {
        let regItem = NSMenuItem(title: L.t("registered.title", registry.entries.count),
                                 action: nil, keyEquivalent: "")
        regItem.isEnabled = true
        let sub = NSMenu()
        sub.autoenablesItems = false
        if registry.entries.isEmpty {
            addDisabled(sub, L.t("empty"))
        } else {
            for (uuid, name) in registry.entries.sorted(by: { $0.value.lowercased() < $1.value.lowercased() }) {
                let it = NSMenuItem(title: "\(name) — \(String(uuid.prefix(8)))…",
                                    action: #selector(removeRegistered(_:)), keyEquivalent: "")
                it.target = self
                it.representedObject = uuid
                it.state = .on
                it.toolTip = L.t("registered.tooltip", uuid)
                sub.addItem(it)
            }
        }
        regItem.submenu = sub
        return regItem
    }

    // MARK: - Types submenu

    private func typesSubmenu() -> NSMenuItem {
        let parent = NSMenuItem(title: L.t("types.title", filter.selected.count),
                                action: nil, keyEquivalent: "")
        parent.isEnabled = true
        let sub = NSMenu()
        sub.autoenablesItems = false

        for cat in FilterCatalog.presets {
            let allOn = cat.exts.allSatisfy { filter.isSelected($0) }
            let catItem = NSMenuItem(title: cat.name, action: nil, keyEquivalent: "")
            catItem.isEnabled = true
            catItem.state = allOn ? .on : .off

            let catSub = NSMenu()
            catSub.autoenablesItems = false

            let selectAll = NSMenuItem(title: L.t("types.selectAll", cat.name),
                                       action: #selector(togglePreset(_:)), keyEquivalent: "")
            selectAll.target = self
            selectAll.representedObject = cat.name
            selectAll.state = allOn ? .on : .off
            catSub.addItem(selectAll)
            catSub.addItem(.separator())

            for ext in cat.exts {
                let it = NSMenuItem(title: ".\(ext)", action: #selector(toggleExt(_:)), keyEquivalent: "")
                it.target = self
                it.representedObject = ext
                it.state = filter.isSelected(ext) ? .on : .off
                catSub.addItem(it)
            }
            catItem.submenu = catSub
            sub.addItem(catItem)
        }

        sub.addItem(.separator())

        let customParent = NSMenuItem(title: L.t("custom.title", filter.custom.count),
                                      action: nil, keyEquivalent: "")
        customParent.isEnabled = true
        let customSub = NSMenu()
        customSub.autoenablesItems = false
        let addItem = NSMenuItem(title: L.t("custom.add"), action: #selector(addCustomExt), keyEquivalent: "")
        addItem.target = self
        customSub.addItem(addItem)
        if !filter.custom.isEmpty {
            customSub.addItem(.separator())
            for ext in filter.custom.sorted() {
                let it = NSMenuItem(title: ".\(ext)", action: #selector(toggleExt(_:)), keyEquivalent: "")
                it.target = self
                it.representedObject = ext
                it.state = filter.isSelected(ext) ? .on : .off
                customSub.addItem(it)
            }
            customSub.addItem(.separator())
            let clearC = NSMenuItem(title: L.t("custom.clear"), action: #selector(clearCustom), keyEquivalent: "")
            clearC.target = self
            customSub.addItem(clearC)
        }
        customParent.submenu = customSub
        sub.addItem(customParent)

        sub.addItem(.separator())
        let clear = NSMenuItem(title: L.t("types.clear"), action: #selector(clearAllTypes), keyEquivalent: "")
        clear.target = self
        sub.addItem(clear)

        parent.submenu = sub
        return parent
    }

    // MARK: - Destination section

    private func destinationSection(into menu: NSMenu) {
        if let url = destination.url {
            addDisabled(menu, L.t("dest.set", url.path))
            menu.addItem(makeItem(L.t("dest.change"), #selector(chooseDestination), ""))
            menu.addItem(makeItem(L.t("dest.open"), #selector(openDestination), ""))
            menu.addItem(makeItem(L.t("dest.clear"), #selector(clearDestination), ""))
        } else {
            addDisabled(menu, L.t("dest.none"))
            menu.addItem(makeItem(L.t("dest.choose"), #selector(chooseDestination), ""))
        }
        menu.addItem(structureSubmenu())
    }

    private func structureSubmenu() -> NSMenuItem {
        let parent = NSMenuItem(title: L.t("struct.title"), action: nil, keyEquivalent: "")
        parent.isEnabled = true
        let sub = NSMenu()
        sub.autoenablesItems = false

        let a = NSMenuItem(title: L.t("struct.typeDate"), action: #selector(setOrderTypeThenDate), keyEquivalent: "")
        a.target = self
        a.state = destination.order == .typeThenDate ? .on : .off
        sub.addItem(a)

        let b = NSMenuItem(title: L.t("struct.dateType"), action: #selector(setOrderDateThenType), keyEquivalent: "")
        b.target = self
        b.state = destination.order == .dateThenType ? .on : .off
        sub.addItem(b)

        parent.submenu = sub
        return parent
    }

    // MARK: - Automation submenu

    private func automationSubmenu() -> NSMenuItem {
        let parent = NSMenuItem(title: L.t("automation"), action: nil, keyEquivalent: "")
        parent.isEnabled = true
        let sub = NSMenu()
        sub.autoenablesItems = false

        let autoItem = NSMenuItem(title: L.t("auto.toggle"), action: #selector(toggleAutoCopy), keyEquivalent: "")
        autoItem.target = self
        autoItem.state = auto.enabled ? .on : .off
        sub.addItem(autoItem)

        let limitParent = NSMenuItem(title: L.t("limit.title", limitLabel()), action: nil, keyEquivalent: "")
        limitParent.isEnabled = true
        let limitSub = NSMenu()
        limitSub.autoenablesItems = false
        let gb: Int64 = 1 << 30
        let presets: [(String, Int64)] = [
            (L.t("limit.none"), 0), ("1 GB", gb), ("5 GB", 5*gb), ("10 GB", 10*gb), ("50 GB", 50*gb)
        ]
        for (label, val) in presets {
            let it = NSMenuItem(title: label, action: #selector(setLimit(_:)), keyEquivalent: "")
            it.target = self
            it.representedObject = NSNumber(value: val)
            it.state = (auto.maxBytes == val) ? .on : .off
            limitSub.addItem(it)
        }
        limitSub.addItem(.separator())
        let custom = NSMenuItem(title: L.t("limit.custom"), action: #selector(setCustomLimit), keyEquivalent: "")
        custom.target = self
        limitSub.addItem(custom)
        limitParent.submenu = limitSub
        sub.addItem(limitParent)

        if LoginItem.isAvailable {
            let login = NSMenuItem(title: L.t("login"), action: #selector(toggleLogin), keyEquivalent: "")
            login.target = self
            login.state = LoginItem.isEnabled ? .on : .off
            sub.addItem(login)
        }

        parent.submenu = sub
        return parent
    }

    private func languageSubmenu() -> NSMenuItem {
        let parent = NSMenuItem(title: L.t("language"), action: nil, keyEquivalent: "")
        parent.isEnabled = true
        let sub = NSMenu()
        sub.autoenablesItems = false

        let idItem = NSMenuItem(title: L.t("lang.id"), action: #selector(setLangID), keyEquivalent: "")
        idItem.target = self
        idItem.state = L.lang == .id ? .on : .off
        sub.addItem(idItem)

        let enItem = NSMenuItem(title: L.t("lang.en"), action: #selector(setLangEN), keyEquivalent: "")
        enItem.target = self
        enItem.state = L.lang == .en ? .on : .off
        sub.addItem(enItem)

        parent.submenu = sub
        return parent
    }

    private func limitLabel() -> String {
        auto.maxBytes == 0 ? L.t("limit.none") : ByteFormat.string(auto.maxBytes)
    }

    // MARK: - Helpers

    private func addDisabled(_ menu: NSMenu, _ title: String) {
        let i = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        i.isEnabled = false
        menu.addItem(i)
    }

    private func makeItem(_ title: String, _ action: Selector, _ key: String) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.target = self
        item.isEnabled = true
        return item
    }

    // MARK: - Actions: registry

    @objc private func toggleRegister(_ sender: NSMenuItem) {
        guard let uuid = sender.representedObject as? String else { return }
        let name = drives.first(where: { $0.volumeUUID == uuid })?.name ?? uuid
        registry.toggle(uuid, name: name)
        buildMenu()
    }

    @objc private func removeRegistered(_ sender: NSMenuItem) {
        guard let uuid = sender.representedObject as? String else { return }
        registry.remove(uuid)
        buildMenu()
    }

    // MARK: - Actions: filters

    @objc private func toggleExt(_ sender: NSMenuItem) {
        guard let ext = sender.representedObject as? String else { return }
        filter.toggle(ext)
        buildMenu()
    }

    @objc private func togglePreset(_ sender: NSMenuItem) {
        guard let name = sender.representedObject as? String,
              let cat = FilterCatalog.presets.first(where: { $0.name == name }) else { return }
        let allOn = cat.exts.allSatisfy { filter.isSelected($0) }
        filter.setSelected(cat.exts, !allOn)
        buildMenu()
    }

    @objc private func addCustomExt() {
        let alert = NSAlert()
        alert.messageText = L.t("custom.prompt.title")
        alert.informativeText = L.t("custom.prompt.info")
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 220, height: 24))
        alert.accessoryView = field
        alert.addButton(withTitle: L.t("btn.add"))
        alert.addButton(withTitle: L.t("confirm.cancel"))
        NSApp.activate(ignoringOtherApps: true)
        alert.window.initialFirstResponder = field
        if alert.runModal() == .alertFirstButtonReturn {
            filter.addCustom(field.stringValue)
            buildMenu()
        }
    }

    @objc private func clearCustom() { filter.clearAllCustom(); buildMenu() }
    @objc private func clearAllTypes() { filter.clearAll(); buildMenu() }

    // MARK: - Actions: destination

    @objc private func chooseDestination() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        NSApp.activate(ignoringOtherApps: true)
        if panel.runModal() == .OK, let url = panel.url {
            destination.setDestination(url)
            buildMenu()
        }
    }

    @objc private func openDestination() {
        guard let url = destination.url else { return }
        NSWorkspace.shared.open(url)
    }

    @objc private func clearDestination() {
        destination.clear()
        buildMenu()
    }

    @objc private func setOrderTypeThenDate() { destination.order = .typeThenDate; buildMenu() }
    @objc private func setOrderDateThenType() { destination.order = .dateThenType; buildMenu() }

    // MARK: - Actions: automation

    @objc private func toggleAutoCopy() { auto.enabled.toggle(); buildMenu() }

    @objc private func setLimit(_ sender: NSMenuItem) {
        if let n = sender.representedObject as? NSNumber {
            auto.maxBytes = n.int64Value
            buildMenu()
        }
    }

    @objc private func setCustomLimit() {
        let alert = NSAlert()
        alert.messageText = L.t("limit.prompt.title")
        alert.informativeText = L.t("limit.prompt.info")
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 120, height: 24))
        alert.accessoryView = field
        alert.addButton(withTitle: L.t("btn.save"))
        alert.addButton(withTitle: L.t("confirm.cancel"))
        NSApp.activate(ignoringOtherApps: true)
        alert.window.initialFirstResponder = field
        if alert.runModal() == .alertFirstButtonReturn {
            let gb = Double(field.stringValue.replacingOccurrences(of: ",", with: ".")) ?? 0
            auto.maxBytes = Int64(max(0, gb) * Double(1 << 30))
            buildMenu()
        }
    }

    @objc private func toggleLogin() { LoginItem.set(!LoginItem.isEnabled); buildMenu() }

    @objc private func setLangID() { L.lang = .id; buildMenu() }
    @objc private func setLangEN() { L.lang = .en; buildMenu() }

    // MARK: - Actions: scan & copy

    @objc private func scanDrive() {
        guard !filter.selected.isEmpty else {
            showAlert(L.t("scan.titleWord"), L.t("scan.needType")); return
        }
        let targets = eligibleDrives()
        guard !targets.isEmpty else {
            showAlert(L.t("scan.titleWord"), L.t("scan.noDrive")); return
        }
        let exts = filter.selected
        DispatchQueue.global(qos: .userInitiated).async {
            var lines: [String] = []
            var grandCount = 0
            var grandBytes: Int64 = 0
            for d in targets {
                let entries = Scanner.scan(mountPath: d.mountPath, exts: exts)
                let bytes = entries.reduce(Int64(0)) { $0 + $1.size }
                grandCount += entries.count
                grandBytes += bytes
                lines.append(self.L.t("scan.line", d.name, entries.count, ByteFormat.string(bytes)))
            }
            lines.append("")
            lines.append(self.L.t("scan.total", grandCount, ByteFormat.string(grandBytes)))
            let summary = lines.joined(separator: "\n")
            DispatchQueue.main.async { self.showAlert(self.L.t("scan.resultTitle"), summary) }
        }
    }

    @objc private func copyNow() {
        guard !filter.selected.isEmpty else {
            showAlert(L.t("copy.titleWord"), L.t("scan.needType")); return
        }
        guard let destRoot = destination.url else {
            showAlert(L.t("copy.titleWord"), L.t("copy.needDest")); return
        }
        let targets = eligibleDrives()
        guard !targets.isEmpty else {
            showAlert(L.t("copy.titleWord"), L.t("copy.noDrive")); return
        }
        let exts = filter.selected
        let order = destination.order
        DispatchQueue.global(qos: .userInitiated).async {
            var all: [FileEntry] = []
            for d in targets { all += Scanner.scan(mountPath: d.mountPath, exts: exts) }
            let bytes = all.reduce(Int64(0)) { $0 + $1.size }
            let count = all.count
            DispatchQueue.main.async {
                guard count > 0 else { self.showAlert(self.L.t("copy.titleWord"), self.L.t("copy.nothing")); return }
                guard self.confirm(self.L.t("copy.confirm", count, ByteFormat.string(bytes), destRoot.path)) else { return }
                self.performCopy(all, to: destRoot, order: order)
            }
        }
    }

    @objc private func about() {
        aboutController.show()
    }

    @objc private func quit() { NSApp.terminate(nil) }

    // MARK: - Copy helpers

    private func eligibleDrives() -> [DriveInfo] {
        drives.filter { d in
            if let uuid = d.volumeUUID { return !registry.isRegistered(uuid) }
            return true
        }
    }

    private func performCopy(_ entries: [FileEntry], to destRoot: URL, order: FolderOrder) {
        let engine = CopyEngine()
        engine.resolveConflict = { [weak self] fileName in
            var result: (ConflictChoice, Bool) = (.skip, false)
            DispatchQueue.main.sync {
                result = self?.askConflict(fileName) ?? (.skip, false)
            }
            return result
        }
        DispatchQueue.global(qos: .userInitiated).async {
            var stats = CopyStats()
            self.destination.withAccess { _ in
                stats = engine.copy(entries: entries, to: destRoot, order: order)
            }
            DispatchQueue.main.async {
                self.showAlert(self.L.t("copy.doneTitle"), self.summaryText(stats))
            }
        }
    }

    private func askConflict(_ fileName: String) -> (ConflictChoice, Bool) {
        let alert = NSAlert()
        alert.messageText = L.t("conflict.title")
        alert.informativeText = L.t("conflict.info", fileName)
        alert.addButton(withTitle: L.t("conflict.replace"))
        alert.addButton(withTitle: L.t("conflict.rename"))
        alert.addButton(withTitle: L.t("conflict.skip"))
        let check = NSButton(checkboxWithTitle: L.t("conflict.applyAll"), target: nil, action: nil)
        alert.accessoryView = check
        NSApp.activate(ignoringOtherApps: true)
        let resp = alert.runModal()
        let applyAll = (check.state == .on)
        let choice: ConflictChoice
        switch resp {
        case .alertFirstButtonReturn:  choice = .replace
        case .alertSecondButtonReturn: choice = .rename
        default:                       choice = .skip
        }
        return (choice, applyAll)
    }

    private func confirm(_ message: String) -> Bool {
        let alert = NSAlert()
        alert.messageText = L.t("confirm.title")
        alert.informativeText = message
        alert.addButton(withTitle: L.t("confirm.proceed"))
        alert.addButton(withTitle: L.t("confirm.cancel"))
        NSApp.activate(ignoringOtherApps: true)
        return alert.runModal() == .alertFirstButtonReturn
    }

    private func summaryText(_ s: CopyStats) -> String {
        [
            "\(L.t("sum.new")): \(s.copied)",
            "\(L.t("sum.replace")): \(s.replaced)",
            "\(L.t("sum.rename")): \(s.renamed)",
            "\(L.t("sum.skipIdentical")): \(s.skippedIdentical)",
            "\(L.t("sum.skipChosen")): \(s.skipped)",
            "\(L.t("sum.failed")): \(s.failed)",
            "",
            "\(L.t("sum.total")): \(ByteFormat.string(s.bytesCopied))"
        ].joined(separator: "\n")
    }

    private func showAlert(_ title: String, _ message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .informational
        alert.addButton(withTitle: L.t("ok"))
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}
