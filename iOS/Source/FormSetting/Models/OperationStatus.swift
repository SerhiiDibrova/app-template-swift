import Foundation

struct OperationStatus: Codable {
    enum Status: String, Codable {
        case running = "RUNNING"
        case success = "SUCCESS"
        case failed = "FAILED"
        case unknown = "UNKNOWN"

        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            switch value.uppercased() {
            case "RUNNING": self = .running
            case "SUCCESS": self = .success
            case "FAILED": self = .failed
            default: self = .unknown
            }
        }

        func encode(to encoder: Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(self.rawValue)
        }

        static func fromValue(_ value: String) -> Status {
            switch value.uppercased() {
            case "RUNNING": return .running
            case "SUCCESS": return .success
            case "FAILED": return .failed
            default: return .unknown
            }
        }
    }

    let status: Status
    let progress: Int
    let message: String

    var isFinished: Bool {
        status == .success || status == .failed
    }

    var isSuccessful: Bool {
        status == .success
    }

    enum CodingKeys: String, CodingKey {
        case status
        case progress
        case message
    }

    init(status: Status, progress: Int, message: String) {
        self.status = status
        self.progress = max(0, min(100, progress))
        self.message = message
    }

    init?(dictionary: [String: Any]) {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: dictionary, options: []) else { return nil }
        let decoder = JSONDecoder()
        do {
            let decoded = try decoder.decode(OperationStatus.self, from: jsonData)
            self = decoded
        } catch {
            guard let statusStr = dictionary["status"] as? String,
                  let progressVal = dictionary["progress"] as? Int,
                  let messageVal = dictionary["message"] as? String else {
                return nil
            }
            let statusEnum = Status.fromValue(statusStr)
            self = OperationStatus(status: statusEnum, progress: progressVal, message: messageVal)
        }
    }

    static func fromDictionary(_ dict: [String: Any]) -> OperationStatus? {
        return OperationStatus(dictionary: dict)
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let statusValue = try container.decode(Status.self, forKey: .status)
        let rawProgress = try container.decode(Int.self, forKey: .progress)
        let clamped = max(0, min(100, rawProgress))
        let msg = try container.decode(String.self, forKey: .message)
        self.status = statusValue
        self.progress = clamped
        self.message = msg
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(status, forKey: .status)
        try container.encode(progress, forKey: .progress)
        try container.encode(message, forKey: .message)
    }
}