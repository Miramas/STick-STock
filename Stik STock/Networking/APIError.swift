import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case serverError(Int)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .networkError(let e): return e.localizedDescription
        case .decodingError(let e): return "Decoding failed: \(e.localizedDescription)"
        case .serverError(let code): return "Server error \(code)"
        case .emptyResponse: return "No detail available for this symbol"
        }
    }
}

extension APIError: Equatable {
    nonisolated static func == (lhs: APIError, rhs: APIError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL), (.emptyResponse, .emptyResponse): return true
        case (.serverError(let a), .serverError(let b)): return a == b
        case (.networkError, .networkError), (.decodingError, .decodingError): return true
        default: return false
        }
    }
}
