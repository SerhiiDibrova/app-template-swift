package com.bootstrap.logging
import Foundation

public enum LogLevel: String {
    case info = "INFO"
    case warning = "WARNING"
    case error = "ERROR"
}

public struct LogEntry {
    public let timestamp: Date
    public let level: LogLevel
    public let message: String
    public let metadata: [String: Any]?
    
    public init(timestamp: Date, level: LogLevel, message: String, metadata: [String: Any]? = nil) {
        self.timestamp = timestamp
        self.level = level
        self.message = message
        self.metadata = metadata
    }
}

public protocol Logger {
    func logInfo(_ message: String, metadata: [String: Any]?)
    func logWarning(_ message: String, metadata: [String: Any]?)
    func logError(_ message: String, metadata: [String: Any]?)
    func dumpBuffer() -> [LogEntry]
}

public final class SystemLogger: Logger {
    private let bufferEnabled: Bool
    private let logToFileFlag: Bool
    private var maxBufferSize: Int
    private let logFileURL: URL?
    private var buffer: [LogEntry] = []
    private let queue: DispatchQueue
    public var onWriteError: ((Error) -> Void)?
    public var onInitError: ((Error) -> Void)?
    
    public init(bufferEnabled: Bool = true, logToFile: Bool = false, logFileName: String? = nil, maxBufferSize: Int = 1000) {
        self.bufferEnabled = bufferEnabled
        self.logToFileFlag = logToFile
        self.maxBufferSize = max(0, maxBufferSize)
        self.queue = DispatchQueue(label: "com.bootstrap.logger", qos: .utility)
        
        if logToFile {
            if let url = SystemLogger.computeLogFileURL(fileName: logFileName) {
                self.logFileURL = url
                if !FileManager.default.fileExists(atPath: url.path) {
                    do {
                        FileManager.default.createFile(atPath: url.path, contents: nil, attributes: nil)
                    } catch {
                        self.onInitError?(error)
                    }
                }
            } else {
                self.logFileURL = nil
                // Report missing URL if desired
            }
        } else {
            self.logFileURL = nil
        }
    }
    
    public func logInfo(_ message: String, metadata: [String: Any]?) {
        log(level: .info, message: message, metadata: metadata)
    }
    
    public func logWarning(_ message: String, metadata: [String: Any]?) {
        log(level: .warning, message: message, metadata: metadata)
    }
    
    public func logError(_ message: String, metadata: [String: Any]?) {
        log(level: .error, message: message, metadata: metadata)
    }
    
    public func dumpBuffer() -> [LogEntry] {
        var result: [LogEntry] = []
        queue.sync {
            result = self.buffer
        }
        return result
    }
    
    private func log(level: LogLevel, message: String, metadata: [String: Any]?) {
        let sanitizedMessage = sanitizeMessage(message)
        let sanitizedMetadata = sanitize(metadata)
        let entry = LogEntry(timestamp: Date(), level: level, message: sanitizedMessage, metadata: sanitizedMetadata)
        if bufferEnabled {
            queue.async { [weak self] in
                guard let self = self else { return }
                self.appendToBuffer(entry)
            }
        }
        if logToFileFlag {
            queue.async { [weak self] in
                guard let self = self else { return }
                self.writeToFile(entry)
            }
        }
    }
    
    private func appendToBuffer(_ entry: LogEntry) {
        if maxBufferSize == 0 {
            return
        }
        buffer.append(entry)
        if buffer.count > maxBufferSize {
            let excess = buffer.count - maxBufferSize
            if excess > 0 {
                buffer.removeFirst(excess)
            }
        }
    }
    
    private func writeToFile(_ entry: LogEntry) {
        guard let url = logFileURL else { return }
        let line = formatLine(entry)
        if let data = (line + "\n").data(using: .utf8) {
            do {
                if FileManager.default.fileExists(atPath: url.path) {
                    let handle = try FileHandle(forWritingTo: url)
                    defer { handle.closeFile() }
                    handle.seekToEndOfFile()
                    handle.write(data)
                } else {
                    try data.write(to: url, options: .atomic)
                }
            } catch {
                onWriteError?(error)
            }
        }
    }
    
    private func formatLine(_ entry: LogEntry) -> String {
        let dateStr = formatDate(entry.timestamp)
        var metaStr = ""
        if let m = entry.metadata {
            let pretty = prettyPrint(m)
            if !pretty.isEmpty {
                metaStr = " \(pretty)"
            }
        }
        return "[\(dateStr)] [\(entry.level.rawValue)] \(entry.message)\(metaStr)"
    }
    
    private func formatDate(_ date: Date) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        df.timeZone = TimeZone.current
        return df.string(from: date)
    }
    
    private func prettyPrint(_ dict: [String: Any]) -> String {
        if let json = try? JSONSerialization.data(withJSONObject: dict, options: [.prettyPrinted]),
           let str = String(data: json, encoding: .utf8) {
            return str.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let parts = dict.map { "\($0.key): \(String(describing: $0.value))" }
        return "{ " + parts.joined(separator: ", ") + " }"
    }
    
    private func sanitize(_ dict: [String: Any]?) -> [String: Any]? {
        guard let dict = dict else { return nil }
        return sanitizeDict(dict)
    }
    
    private func sanitizeDict(_ dict: [String: Any]) -> [String: Any] {
        var result: [String: Any] = [:]
        for (key, value) in dict {
            if isSensitiveKey(key) {
                result[key] = "***REDACTED***"
            } else {
                result[key] = sanitizeValue(value)
            }
        }
        return result
    }
    
    private func sanitizeValue(_ value: Any) -> Any {
        if let d = value as? [String: Any] {
            return sanitizeDict(d)
        }
        if let a = value as? [Any] {
            return a.map { sanitizeValue($0) }
        }
        if let s = value as? String {
            return s
        }
        if let n = value as? NSNumber {
            return n
        }
        return String(describing: value)
    }
    
    private func isSensitiveKey(_ key: String) -> Bool {
        let lower = key.lowercased()
        let sensitive = ["password", "pwd", "secret", "token", "apikey", "api_key", "license", "connectionstring", "credential"]
        for s in sensitive {
            if lower.contains(s) {
                return true
            }
        }
        return false
    }
    
    private func sanitizeMessage(_ message: String) -> String {
        // Redact common sensitive patterns within the message using a lightweight regex
        let pattern = "(?i)(password|pwd|secret|token|apikey|api_key|license|connectionstring|credential)\\s*[:=]\\s*[^,\\s]+"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else {
            return message
        }
        let range = NSRange(location: 0, length: message.utf16.count)
        let redacted = regex.stringByReplacingMatches(in: message, options: [], range: range, withTemplate: "$1: ***REDACTED***")
        return redacted
    }
    
    private static func computeLogFileURL(fileName: String?) -> URL? {
        guard let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        let finalName = (fileName?.isEmpty == false) ? fileName! : "bootstrap.log"
        return dir.appendingPathComponent(finalName)
    }
}

public final class NullLogger: Logger {
    public init() {}
    
    public func logInfo(_ message: String, metadata: [String: Any]?) {}
    
    public func logWarning(_ message: String, metadata: [String: Any]?) {}
    
    public func logError(_ message: String, metadata: [String: Any]?) {}
    
    public func dumpBuffer() -> [LogEntry] { return [] }
}