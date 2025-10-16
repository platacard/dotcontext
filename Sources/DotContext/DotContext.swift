import Darwin
import Foundation
import OSLog

/// Shares environment variables across processes
public final class DotContext {
    
    // MARK: - Configuration
    
    let dotContextFileURL: URL
    let delimiter: Character
    
    private let fileManager = FileManager.default
    private let processInfo: ProcessInfo = ProcessInfo.processInfo
    private let logger = Logger(subsystem: "DotContext", category: "Logger")
    
    public init(
        dotContextFileURL: URL = .init(filePath: FileManager.default.currentDirectoryPath + "/" + ".context"),
        delimiter: Character = "="
    ) {
        self.dotContextFileURL = dotContextFileURL
        self.delimiter = delimiter
    }
    
    /// Configures the environment with environment values loaded from the environment file.
    public func load(overwrite: Bool = true) throws {
        try createFileIfNeeded(at: dotContextFileURL)
        let contents = try getFileContents(at: dotContextFileURL)
        let lines = contents.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: "\n")
        for line in lines {
            if line.starts(with: "#") { continue }
            let substrings = line.split(separator: delimiter, maxSplits: 1)
            
            guard
                let key = substrings.first?.trimmingCharacters(in: .whitespacesAndNewlines),
                let value = substrings.last?.trimmingCharacters(in: .whitespacesAndNewlines),
                substrings.count == 2,
                !key.isEmpty,
                !value.isEmpty
            else {
                throw DecodingFailure.malformedKeyValuePair
            }
            
            setenv(key, value, overwrite ? 1 : 0)
        }
    }
    
    /// Remove the .context file
    public func erase() throws {
        for (key, _) in values {
            unsetenv(key)
        }
        
        guard fileManager.fileExists(atPath: dotContextFileURL.path()) else {
            logger.info("No file at path: \(self.dotContextFileURL.path()), returning")
            return
        }
        
        try fileManager.removeItem(at: dotContextFileURL)
    }
    
    // MARK: - Values
    
    /// All environment values.
    public var values: [String: String] {
        processInfo.environment
    }
    
    public func get(key: String) -> Value? {
        Value(values[key])
    }
    
    /// Set a string value in the .env file and in the environment.
    public func set(value: Value, forKey key: String, overwrite: Bool = true) throws {
        guard let fileHandle = FileHandle(forWritingAtPath: dotContextFileURL.path()) else {
            logger.error("Error reading file at \(self.dotContextFileURL.path())")
            throw NSError(domain: "DotContext. Error creating fileHandle", code: -1)
        }
        
        setenv(key, value.stringValue, overwrite ? 1 : 0)
        
        try fileHandle.seekToEnd()
        let string = "\(key)\(delimiter)\(value.stringValue)\n"
        guard let data = string.data(using: .utf8) else {
            logger.error("Error creating data from key/value string")
            throw NSError(domain: "DotContext. Error creating data from key/value string", code: -1)
        }
        
        try fileHandle.write(contentsOf: data)
        try fileHandle.synchronize()
        try fileHandle.close()
    }
}

// MARK: - Private

private extension DotContext {
    
    private func createFileIfNeeded(at url: URL) throws {
        if fileManager.fileExists(atPath: url.path()) {
            logger.info("Using existing file at \(url.path())")
        } else{
            logger.info("Creating new file at \(url.path())")
            try "".write(to: url, atomically: true, encoding: .utf8)
        }
    }
    
    private func getFileContents(at url: URL) throws -> String {
        guard let contents = try? String(contentsOf: url) else {
            throw LoadingFailure.unableToReadEnvironmentFile
        }
        return contents
    }
}

// MARK: - Subtypes

extension DotContext {
    
    public enum Value: Equatable, Sendable {
        case boolean(Bool)
        case double(Double)
        case integer(Int)
        case string(String)
        
        public var stringValue: String {
            switch self {
            case let .boolean(value):
                return "\(value)"
            case let .double(value):
                return "\(value)"
            case let .integer(value):
                return "\(value)"
            case let .string(value):
                return value
            }
        }
        
        init?(_ stringValue: String?) {
            guard let stringValue else {
                return nil
            }
            if let boolValue = Bool(stringValue) {
                self = .boolean(boolValue)
            } else if let doubleValue = Double(stringValue), Int(stringValue) == nil {
                self = .double(doubleValue)
            } else if let integerValue = Int(stringValue) {
                self = .integer(integerValue)
            } else {
                self = .string(stringValue.trimmingCharacters(in: .init(charactersIn: "\"")).replacingOccurrences(of: "\\\"", with: "\""))
            }
        }
        
        // MARK: - Equatable
        
        public static func == (lhs: Value, rhs: Value) -> Bool {
            switch (lhs, rhs) {
            case let (.boolean(a), .boolean(b)):
                return a == b
            case let (.double(a), .double(b)):
                return a == b
            case let (.integer(a), .integer(b)):
                return a == b
            case let (.string(a), .string(b)):
                return a == b
            default:
                return false
            }
        }
    }
    
    
    // MARK: - Errors
    
    public enum LoadingFailure: Error {
        case environmentFileIsMissing
        case unableToReadEnvironmentFile
    }
    
    public enum DecodingFailure: Error {
        case malformedKeyValuePair
        case emptyKeyValuePair(pair: (String, String))
    }
}
