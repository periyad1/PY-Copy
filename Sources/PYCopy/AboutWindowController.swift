import AppKit

/// Jendela About khusus: ikon, versi, penulis, link GitHub utama, dan QRIS.
final class AboutWindowController {

    private var window: NSWindow?
    private let version: String
    private let githubURL = "https://github.com/periyad1/PY-Copy"
    private let L = L10n.shared

    init(version: String) { self.version = version }

    func show() {
        if window == nil { window = build() }
        NSApp.activate(ignoringOtherApps: true)
        window?.center()
        window?.makeKeyAndOrderFront(nil)
    }

    private func build() -> NSWindow {
        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .centerX
        stack.spacing = 8
        stack.edgeInsets = NSEdgeInsets(top: 22, left: 28, bottom: 22, right: 28)
        stack.translatesAutoresizingMaskIntoConstraints = false

        let iconView = NSImageView()
        iconView.image = appIcon()
        iconView.imageScaling = .scaleProportionallyUpOrDown
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.widthAnchor.constraint(equalToConstant: 88).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 88).isActive = true
        stack.addArrangedSubview(iconView)

        stack.addArrangedSubview(label("PY-Copy", size: 22, weight: .bold))
        stack.addArrangedSubview(label(L.t("about.version", version), size: 12, color: .secondaryLabelColor))
        stack.setCustomSpacing(4, after: stack.arrangedSubviews.last!)
        stack.addArrangedSubview(label(L.t("about.desc"), size: 12, color: .secondaryLabelColor))
        stack.addArrangedSubview(label(L.t("about.author"), size: 13))

        let gh = NSButton(title: "github.com/periyad1/PY-Copy", target: self, action: #selector(openGitHub))
        gh.isBordered = false
        gh.bezelStyle = .inline
        gh.attributedTitle = NSAttributedString(
            string: "github.com/periyad1/PY-Copy",
            attributes: [
                .foregroundColor: NSColor.linkColor,
                .underlineStyle: NSUnderlineStyle.single.rawValue,
                .font: NSFont.systemFont(ofSize: 13)
            ])
        stack.addArrangedSubview(gh)

        let sep = NSBox()
        sep.boxType = .separator
        sep.translatesAutoresizingMaskIntoConstraints = false
        sep.widthAnchor.constraint(equalToConstant: 240).isActive = true
        stack.addArrangedSubview(sep)

        stack.addArrangedSubview(label(L.t("about.support"), size: 12, color: .secondaryLabelColor))

        let qrisView = NSImageView()
        qrisView.image = qrisImage()
        qrisView.imageScaling = .scaleProportionallyUpOrDown
        qrisView.translatesAutoresizingMaskIntoConstraints = false
        qrisView.widthAnchor.constraint(equalToConstant: 220).isActive = true
        qrisView.heightAnchor.constraint(equalToConstant: 205).isActive = true
        stack.addArrangedSubview(qrisView)

        let container = NSView()
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            stack.topAnchor.constraint(equalTo: container.topAnchor),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])

        let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 360, height: 580),
                           styleMask: [.titled, .closable],
                           backing: .buffered, defer: false)
        win.title = L.t("about")
        win.contentView = container
        win.isReleasedWhenClosed = false
        return win
    }

    private func appIcon() -> NSImage? {
        if let icns = Bundle.main.url(forResource: "AppIcon", withExtension: "icns"),
           let img = NSImage(contentsOf: icns) { return img }
        return NSApp.applicationIconImage
    }

    private func qrisImage() -> NSImage? {
        if let u = Bundle.main.url(forResource: "qris-pycopy", withExtension: "png") {
            return NSImage(contentsOf: u)
        }
        return nil
    }

    private func label(_ s: String, size: CGFloat, weight: NSFont.Weight = .regular,
                       color: NSColor = .labelColor) -> NSTextField {
        let t = NSTextField(labelWithString: s)
        t.font = NSFont.systemFont(ofSize: size, weight: weight)
        t.textColor = color
        t.alignment = .center
        return t
    }

    @objc private func openGitHub() {
        if let u = URL(string: githubURL) { NSWorkspace.shared.open(u) }
    }
}
