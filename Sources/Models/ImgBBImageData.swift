import Foundation

/// Detailed data about an uploaded image.
public struct ImgBBImageData: Sendable {
    /// Unique identifier for the uploaded image.
    public let id: String
    /// Title of the image.
    public let title: String
    /// URL to the imgBB viewer page.
    public let urlViewer: String
    /// Direct URL to the image.
    public let url: String
    /// Display-optimized URL.
    public let displayUrl: String
    /// Image width in pixels.
    public let width: Int
    /// Image height in pixels.
    public let height: Int
    /// File size in bytes.
    public let size: Int
    /// Upload timestamp (Unix epoch seconds).
    public let time: Int
    /// Expiration timestamp (Unix epoch seconds), if set.
    public let expiration: Int?
    /// Full-size image information.
    public let image: ImgBBImageInfo
    /// Thumbnail image information.
    public let thumb: ImgBBImageInfo
    /// Medium-size image information (not always present).
    public let medium: ImgBBImageInfo?
    /// URL to delete the image.
    public let deleteUrl: String
}

extension ImgBBImageData: Decodable {
    private enum CodingKeys: String, CodingKey {
        case id, title
        case urlViewer = "url_viewer"
        case url
        case displayUrl = "display_url"
        case width, height, size, time, expiration
        case image, thumb, medium
        case deleteUrl = "delete_url"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        urlViewer = try container.decode(String.self, forKey: .urlViewer)
        url = try container.decode(String.self, forKey: .url)
        displayUrl = try container.decode(String.self, forKey: .displayUrl)
        deleteUrl = try container.decode(String.self, forKey: .deleteUrl)

        width = try Self.decodeIntOrString(container, key: .width)
        height = try Self.decodeIntOrString(container, key: .height)
        size = try Self.decodeIntOrString(container, key: .size)
        time = try Self.decodeIntOrString(container, key: .time)

        let rawExpiration = try Self.decodeIntOrString(container, key: .expiration)
        expiration = rawExpiration == 0 ? nil : rawExpiration

        image = try container.decode(ImgBBImageInfo.self, forKey: .image)
        thumb = try container.decode(ImgBBImageInfo.self, forKey: .thumb)
        medium = try container.decodeIfPresent(ImgBBImageInfo.self, forKey: .medium)
    }

    private static func decodeIntOrString(
        _ container: KeyedDecodingContainer<CodingKeys>,
        key: CodingKeys
    ) throws -> Int {
        if let intValue = try? container.decode(Int.self, forKey: key) {
            return intValue
        }
        let stringValue = try container.decode(String.self, forKey: key)
        guard let parsed = Int(stringValue) else {
            throw DecodingError.dataCorruptedError(
                forKey: key,
                in: container,
                debugDescription: "Expected Int or numeric String, got '\(stringValue)'"
            )
        }
        return parsed
    }
}
