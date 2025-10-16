@testable import DotContext
import Foundation
import XCTest

final class DotContextTests: XCTestCase {
    private let testKey = "test_key"
    private let stringValue = "test_string"
    private let stringValueSpecial = "test_string2*&==!@#*(&(*&!@#&(*==="
    private let intValue = 1
    private let doubleValue = 2.0
    private let boolValue = false
    
    private let dotContextFileName = ".context"
    private lazy var defaultContextFileURL = URL(filePath: "./\(dotContextFileName)")
    private lazy var sut = DotContext(dotContextFileURL: defaultContextFileURL)
    
    override func setUp() async throws {
        do {
            try sut.load()
        } catch {
            XCTFail("Can't erase DotEnv: \(error.localizedDescription)")
        }
    }
    
    override func tearDown() async throws {
        try sut.erase()
    }
    
    // Env management
    
    func test_contextErasesEnvValueOnErase() throws {
        // Given/When
        try sut.set(value: .string(stringValue), forKey: testKey)
        try sut.erase()
        
        let expected = sut.get(key: testKey)
        // Then
        XCTAssertNil(expected)
    }
    
    func test_contextRemovesFileOnErase() async throws {
        // Given (setup)
        XCTAssertTrue(FileManager.default.fileExists(atPath: defaultContextFileURL.path()))
        // When
        try sut.set(value: .string(stringValue), forKey: testKey)
        try sut.erase()
        // Then
        XCTAssertFalse(FileManager.default.fileExists(atPath: defaultContextFileURL.path()))
    }
    
    func test_contextDoubleEraseDoesNotTriggerError() async throws {
        // Given (setup)
        XCTAssertTrue(FileManager.default.fileExists(atPath: defaultContextFileURL.path()))
        // When
        try sut.set(value: .string(stringValue), forKey: testKey)
        try sut.erase()
        try sut.erase()
        // Then
        XCTAssertFalse(FileManager.default.fileExists(atPath: defaultContextFileURL.path()))
    }
    
    // Get
    
    func test_contextGetsString() async throws {
        // Given/When
        try sut.set(value: .string(stringValue), forKey: testKey)
        // Then
        let expected = stringValue
        let actual = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected == actual, "Expected: \(expected), got: \(String(describing: actual))")
    }
    
    func test_contextGetsInt() async throws {
        // Given/When
        try sut.set(value: .integer(intValue), forKey: testKey)
        // Then
        let expected = "\(intValue)"
        let actual = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected == actual, "Expected: \(expected), got: \(String(describing: actual))")
    }
    
    func test_contextGetsDouble() async throws {
        // Given/When
        try sut.set(value: .double(doubleValue), forKey: testKey)
        // Then
        let expected = "\(doubleValue)"
        let actual = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected == actual, "Expected: \(expected), got: \(String(describing: actual))")
    }
    
    func test_contextGetsBool() async throws {
        // Given/When
        try sut.set(value: .boolean(boolValue), forKey: testKey)
        // Then
        let expected = "\(boolValue)"
        let actual = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected == actual, "Expected: \(expected), got: \(String(describing: actual))")
    }
    
    // Set + subscript
    
    func test_contextOverwritesByKey() async throws {
        // Given/When
        try sut.set(value: .string(stringValue), forKey: testKey)
        // Then
        let expected1 = stringValue
        let actual1 = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected1 == actual1, "Expected: \(expected1), got: \(String(describing: actual1))")
        
        try sut.set(value: .integer(intValue), forKey: testKey, overwrite: true)
        let expected2 = "\(intValue)"
        let actual2 = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected2 == actual2, "Expected: \(expected2), got: \(String(describing: actual2))")
    }
    
    func test_contextDoesNotOverwriteByKey() async throws {
        // Given/When
        try sut.set(value: .string(stringValue), forKey: testKey, overwrite: true)
        // Then
        let expected1 = stringValue
        let actual1 = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected1 == actual1, "Expected: \(expected1), got: \(String(describing: actual1))")
        
        try sut.set(value: .integer(intValue), forKey: testKey, overwrite: false)
        let expected2 = stringValue
        let actual2 = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected2 == actual2, "Expected: \(expected2), got: \(String(describing: actual2))")
    }
    
    func test_contextSetsString() async throws {
        // Given/When
        try sut.set(value: .string(stringValue), forKey: testKey)
        // Then
        let expected = stringValue
        let actual = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected == actual, "Expected: \(expected), got: \(String(describing: actual))")
    }
    
    func test_contextSetsInt() async throws {
        // Given/When
        try sut.set(value: .integer(intValue), forKey: testKey)
        // Then
        let expected = "\(intValue)"
        let actual = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected == actual, "Expected: \(expected), got: \(String(describing: actual))")
    }
    
    func test_contextSetsDouble() async throws {
        // Given/When
        try sut.set(value: .double(doubleValue), forKey: testKey)
        // Then
        // Then
        let expected = "\(doubleValue)"
        let actual = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected == actual, "Expected: \(expected), got: \(String(describing: actual))")
    }
    
    func test_contextSetsBool() async throws {
        // Given/When
        try sut.set(value: .boolean(boolValue), forKey: testKey)
        // Then
        // Then
        let expected = "\(boolValue)"
        let actual = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected == actual, "Expected: \(expected), got: \(String(describing: actual))")
    }
    
    func test_parseSpecialCharacters() async throws {
        try sut.set(value: .string(stringValueSpecial), forKey: testKey)
        
        let expected = "\(stringValueSpecial)"
        let actual = sut.get(key: testKey)?.stringValue
        XCTAssertTrue(expected == actual, "Expected: \(expected), got: \(String(describing: actual))")
    }
    
    func test_multipleVariablesReadsCorrectByKey() async throws {
        let key1 = "123"
        let key2 = "456"
        
        try sut.set(value: .string(stringValueSpecial), forKey: key1)
        try sut.set(value: .string(stringValue), forKey: key2)
        
        let expected1 = stringValue
        let actual1 = sut.get(key: key2)?.stringValue
        
        let expected2 = stringValueSpecial
        let actual2 = sut.get(key: key1)?.stringValue
        
        XCTAssertEqual(expected1, actual1)
        XCTAssertEqual(expected2, actual2)
    }
    
    func test_contextFileContentsIsNotEmpty() async throws {
        // Given/When
        try sut.set(value: .string("123"), forKey: testKey)
        try sut.set(value: .string("456"), forKey: testKey)
        
        let fileUrl = URL(fileURLWithPath: "./\(dotContextFileName)")
        
        let file = try String(contentsOf: fileUrl, encoding: .utf8)
        let lines = file.split(separator: "\n")
        
        let keysAndValues = lines.flatMap {
            $0.split(separator: "=")
        }
        // Then
        XCTAssertEqual(lines.count, 2)
        XCTAssertEqual(keysAndValues.count, 4)
    }
    
    func test_loadContextFileThrowsErrorOnMalformedFile() async throws {
        // Given
        let fileUrl = URL(fileURLWithPath: "./\(dotContextFileName)")
        let fileContents = """
        key1=value1
        key2=value2
        key3=
        """
        // When
        try fileContents.write(to: fileUrl, atomically: true, encoding: .utf8)
        // Then
        XCTAssertThrowsError(try sut.load())
    }
    
    func test_loadContextFileContainComments() async throws {
        // Given
        let fileUrl = URL(fileURLWithPath: "./\(dotContextFileName)")
        let fileContents = """
        # This is a comment
        key1=value1
        
        # And this is a comment too
        
        key2=value2
        key3=
        """
        // When
        try fileContents.write(to: fileUrl, atomically: true, encoding: .utf8)
        // Then
        XCTAssertThrowsError(try sut.load())
    }
    
    func test_loadContextAtCustomFilePathCreatesFile() async throws {
        // Given/When
        let customPath = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".custom_context")
        // Then
        let sut = DotContext(dotContextFileURL: customPath)
        
        XCTAssertNoThrow(try sut.load())
        XCTAssertTrue(FileManager.default.fileExists(atPath: customPath.path()))
        XCTAssertNoThrow(try sut.erase())
    }
}
