import Foundation

/// The top-level response from the imgBB upload API.
public struct ImgBBResponse: Decodable, Sendable {
    /// The uploaded image data.
    public let data: ImgBBImageData
    /// Whether the upload was successful.
    public let success: Bool
    /// The HTTP status code returned by the API.
    public let status: Int
}
