import Foundation

/// Information about a specific image variant (full, thumb, or medium).
public struct ImgBBImageInfo: Decodable, Sendable {
    /// The filename on imgBB's servers.
    public let filename: String
    /// The image name.
    public let name: String
    /// The MIME type (e.g., "image/png").
    public let mime: String
    /// The file extension (e.g., "png").
    public let `extension`: String
    /// Direct URL to this image variant.
    public let url: String
}
