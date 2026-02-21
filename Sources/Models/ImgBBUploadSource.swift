import Foundation

/// Represents the source of an image to upload.
enum ImgBBUploadSource: Sendable {
    /// Raw image data to be sent as base64.
    case data(Data)
    /// A pre-encoded base64 string.
    case base64(String)
    /// A remote image URL string.
    case url(String)
}
