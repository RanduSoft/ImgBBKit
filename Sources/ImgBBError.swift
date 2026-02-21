import Foundation

/// Errors that can occur during imgBB API operations.
public enum ImgBBError: Error, Sendable {
    /// The provided expiration value is outside the valid range (60...15,552,000 seconds).
    case invalidExpiration(Int)

    /// The image data exceeds the 32 MB limit.
    case imageTooLarge(Int)

    /// The server returned a non-HTTP response.
    case invalidResponse

    /// The API returned an error.
    case apiError(statusCode: Int, message: String?)

    /// The network request failed.
    case networkError(underlyingError: any Error & Sendable)

    /// The response body could not be decoded.
    case decodingFailed(underlyingError: any Error & Sendable, statusCode: Int, responseBody: String?)
}

extension ImgBBError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .invalidExpiration(let value):
            "Invalid expiration value: \(value). Must be between 60 and 15,552,000 seconds."
        case .imageTooLarge(let size):
            "Image size \(size) bytes exceeds the 32 MB limit."
        case .invalidResponse:
            "The server returned an invalid response."
        case .apiError(let statusCode, let message):
            "API error (HTTP \(statusCode)): \(message ?? "Unknown error")"
        case .networkError(let error):
            "Network request failed: \(error.localizedDescription)"
        case .decodingFailed(let error, let statusCode, _):
            "Failed to decode response (HTTP \(statusCode)): \(error.localizedDescription)"
        }
    }
}
