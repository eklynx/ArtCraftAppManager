import Foundation

/// Runs every install, update, uninstall and download on its own actor so the work (copying the App,
/// `hdiutil`, checksums) never executes on the main thread and the UI stays responsive (REQ-INS-18).
///
/// Implements `InstallationManaging` by forwarding to `installer`; see that protocol (Install.swift) for
/// the happy path and errors, which are passed through unchanged.
actor InstallWorker: InstallationManaging {
    private let installer: InstallationManaging

    init(installer: InstallationManaging) {
        self.installer = installer
    }

    func install(_ release: Release, app: RegistryApp, to folder: URL, progress: @escaping (Double) -> Void) async throws -> InstalledApp {
        try await installer.install(release, app: app, to: folder, progress: progress)
    }

    func update(_ installed: InstalledApp, app: RegistryApp, to release: Release, progress: @escaping (Double) -> Void) async throws -> InstalledApp {
        try await installer.update(installed, app: app, to: release, progress: progress)
    }

    func uninstall(_ installed: InstalledApp, app: RegistryApp) async throws {
        try await installer.uninstall(installed, app: app)
    }

    func download(_ release: Release, app: RegistryApp, progress: @escaping (Double) -> Void) async throws {
        try await installer.download(release, app: app, progress: progress)
    }
}
