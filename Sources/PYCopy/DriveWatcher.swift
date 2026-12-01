import AppKit
import DiskArbitration

/// Informasi satu volume eksternal yang ter-mount.
struct DriveInfo: Equatable {
    let bsdName: String        // kunci cadangan (mis. "disk4s1" atau path)
    let volumeUUID: String?    // identitas tahan-lama untuk allowlist (Fase 2)
    let name: String           // nama volume
    let mountPath: String      // lokasi mount (kunci utama add/remove)
}

/// Fase 1 (revisi) — pantau drive eksternal via notifikasi mount/unmount NSWorkspace.
/// Notifikasi mount menembak SETELAH volume benar-benar siap, jadi colok/cabut
/// terdeteksi langsung tanpa perlu restart. DiskArbitration hanya dipakai untuk
/// mengambil Volume UUID dari path volume (sinkron, tanpa run loop).
final class DriveWatcher {

    private var session: DASession?
    private(set) var drives: [DriveInfo] = []

    var onChange: (() -> Void)?
    var onAppear: ((DriveInfo) -> Void)?
    var onDisappear: ((DriveInfo) -> Void)?

    func start() {
        session = DASessionCreate(kCFAllocatorDefault)

        let nc = NSWorkspace.shared.notificationCenter
        nc.addObserver(self, selector: #selector(volumeMounted(_:)),
                       name: NSWorkspace.didMountNotification, object: nil)
        nc.addObserver(self, selector: #selector(volumeUnmounted(_:)),
                       name: NSWorkspace.didUnmountNotification, object: nil)

        enumerateExisting()
    }

    func stop() {
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        session = nil
    }

    // MARK: - Events

    private func enumerateExisting() {
        let keys: [URLResourceKey] = [.volumeNameKey, .volumeIsInternalKey, .volumeIsLocalKey]
        let urls = FileManager.default.mountedVolumeURLs(
            includingResourceValuesForKeys: keys, options: [.skipHiddenVolumes]) ?? []
        for url in urls { addVolume(at: url, notifyAppear: false) }
    }

    @objc private func volumeMounted(_ note: Notification) {
        guard let url = note.userInfo?[NSWorkspace.volumeURLUserInfoKey] as? URL else { return }
        addVolume(at: url, notifyAppear: true)
    }

    @objc private func volumeUnmounted(_ note: Notification) {
        guard let url = note.userInfo?[NSWorkspace.volumeURLUserInfoKey] as? URL else { return }
        let path = url.path
        guard let idx = drives.firstIndex(where: { $0.mountPath == path }) else { return }
        let removed = drives.remove(at: idx)
        onChange?()
        onDisappear?(removed)
    }

    // MARK: - Helpers

    private func addVolume(at url: URL, notifyAppear: Bool) {
        guard let info = makeInfo(volumeURL: url) else { return }
        if let idx = drives.firstIndex(where: { $0.mountPath == info.mountPath }) {
            drives[idx] = info
            onChange?()
        } else {
            drives.append(info)
            onChange?()
            if notifyAppear { onAppear?(info) }
        }
    }

    private func makeInfo(volumeURL url: URL) -> DriveInfo? {
        // Lewati volume sistem & non-eksternal.
        if url.path == "/" { return nil }
        let keys: Set<URLResourceKey> = [.volumeIsInternalKey, .volumeIsLocalKey, .volumeNameKey]
        let vals = try? url.resourceValues(forKeys: keys)
        if vals?.volumeIsInternal == true { return nil }   // disk internal
        if vals?.volumeIsLocal == false { return nil }     // volume jaringan

        // Volume UUID & BSD name via DiskArbitration.
        var uuid: String? = nil
        var bsd = url.path
        if let session = session,
           let disk = DADiskCreateFromVolumePath(kCFAllocatorDefault, session, url as CFURL) {
            if let c = DADiskGetBSDName(disk) { bsd = String(cString: c) }
            if let desc = DADiskCopyDescription(disk) as NSDictionary?,
               let value = desc[kDADiskDescriptionVolumeUUIDKey] {
                let cf = value as CFTypeRef
                if CFGetTypeID(cf) == CFUUIDGetTypeID() {
                    uuid = CFUUIDCreateString(kCFAllocatorDefault, (cf as! CFUUID)) as String
                }
            }
        }

        let name = (vals?.volumeName).flatMap { $0 } ?? url.lastPathComponent
        return DriveInfo(bsdName: bsd, volumeUUID: uuid, name: name, mountPath: url.path)
    }
}
