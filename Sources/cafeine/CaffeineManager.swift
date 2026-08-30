import Foundation
import Darwin

enum CafeineState {
    case on
    case off
}

final class CaffeineManager {
    private let supportDirectory: URL
    private let pidFilePath: URL
    private let syncLock = NSLock()

    init() {
        let home = FileManager.default.homeDirectoryForCurrentUser
        self.supportDirectory = home.appendingPathComponent("Library/Application Support/cafeine", isDirectory: true)
        self.pidFilePath = self.supportDirectory.appendingPathComponent("caffeinate.pid")
        try? FileManager.default.createDirectory(at: supportDirectory, withIntermediateDirectories: true)
    }

    func state() -> CafeineState {
        let running = runningPIDs()
        if !running.isEmpty {
            return .on
        }
        // No caffeinate process is actually running. If a PID is recorded it is stale
        // (killed externally, or the number was recycled for an unrelated process),
        // so drop the pidfile to avoid a false "on" later.
        if readPID() != nil {
            deletePIDFile()
        }
        return .off
    }

    func start() throws {
        syncLock.lock()
        defer { syncLock.unlock() }
        guard state() == .off else {
            return
        }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
        process.arguments = ["-dim"]
        try process.run()
        writePID(process.processIdentifier)
    }

    func stop() {
        syncLock.lock()
        defer { syncLock.unlock() }
        if let pid = readPID(), isPIDAlive(pid) {
            terminate(pid)
        }
        deletePIDFile()
        for pid in runningPIDs() {
            terminate(pid)
        }
    }

    // MARK: - Helpers

    private func readPID() -> Int32? {
        guard let data = try? Data(contentsOf: pidFilePath),
              let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty else {
            return nil
        }
        return Int32(text)
    }

    private func writePID(_ pid: Int32) {
        try? String(pid).write(to: pidFilePath, atomically: true, encoding: .utf8)
    }

    private func deletePIDFile() {
        if FileManager.default.fileExists(atPath: pidFilePath.path) {
            try? FileManager.default.removeItem(at: pidFilePath)
        }
    }

    private func isPIDAlive(_ pid: Int32) -> Bool {
        return kill(pid, 0) == 0
    }

    private func runningPIDs() -> [Int32] {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        process.arguments = ["-x", "caffeinate"]
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        do {
            try process.run()
        } catch {
            return []
        }
        let output = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        process.waitUntilExit()
        return output
            .split(whereSeparator: { $0 == "\n" || $0 == " " })
            .compactMap { Int32($0) }
    }

    private func terminate(_ pid: Int32) {
        if isPIDAlive(pid) {
            _ = kill(pid, SIGTERM)
        }
    }
}
