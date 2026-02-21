import Foundation

/// A client for the imgBB image hosting API.
public struct ImgBBClient: Sendable {

    private static let endpoint = URL(string: "https://api.imgbb.com/1/upload")!
    private static let maxImageSize = 32 * 1024 * 1024 // 32 MB

    private let apiKey: String
    private let session: URLSession

    /// Creates a new imgBB API client.
    /// - Parameters:
    ///   - apiKey: Your imgBB API key.
    ///   - session: A custom URLSession. Defaults to `.shared`.
    public init(apiKey: String, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.session = session
    }

    /// Uploads image data to imgBB.
    /// - Parameters:
    ///   - data: Raw image data (max 32 MB).
    ///   - name: Optional filename for the uploaded image.
    ///   - expiration: Optional auto-delete delay in seconds (60...15,552,000).
    /// - Returns: The parsed imgBB upload response.
    /// - Throws: ``ImgBBError`` if the upload fails.
    public func upload(
        data: Data,
        name: String? = nil,
        expiration: Int? = nil
    ) async throws -> ImgBBResponse {
        guard data.count <= Self.maxImageSize else {
            throw ImgBBError.imageTooLarge(data.count)
        }
        return try await performUpload(source: .data(data), name: name, expiration: expiration)
    }

    /// Uploads a base64-encoded image string to imgBB.
    /// - Parameters:
    ///   - base64: A base64-encoded image string.
    ///   - name: Optional filename for the uploaded image.
    ///   - expiration: Optional auto-delete delay in seconds (60...15,552,000).
    /// - Returns: The parsed imgBB upload response.
    /// - Throws: ``ImgBBError`` if the upload fails.
    public func upload(
        base64: String,
        name: String? = nil,
        expiration: Int? = nil
    ) async throws -> ImgBBResponse {
        try await performUpload(source: .base64(base64), name: name, expiration: expiration)
    }

    /// Uploads an image from a remote URL to imgBB.
    /// - Parameters:
    ///   - url: A string URL pointing to an image on the web.
    ///   - name: Optional filename for the uploaded image.
    ///   - expiration: Optional auto-delete delay in seconds (60...15,552,000).
    /// - Returns: The parsed imgBB upload response.
    /// - Throws: ``ImgBBError`` if the upload fails.
    public func upload(
        url: String,
        name: String? = nil,
        expiration: Int? = nil
    ) async throws -> ImgBBResponse {
        try await performUpload(source: .url(url), name: name, expiration: expiration)
    }

    // MARK: - Private

    private func performUpload(
        source: ImgBBUploadSource,
        name: String?,
        expiration: Int?
    ) async throws -> ImgBBResponse {
        if let expiration {
            guard (60...15_552_000).contains(expiration) else {
                throw ImgBBError.invalidExpiration(expiration)
            }
        }

        let boundary = UUID().uuidString
        let body = MultipartFormData.build(
            apiKey: apiKey,
            source: source,
            name: name,
            expiration: expiration,
            boundary: boundary
        )

        var request = URLRequest(url: Self.endpoint)
        request.httpMethod = "POST"
        request.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type"
        )

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.upload(for: request, from: body)
        } catch {
            throw ImgBBError.networkError(underlyingError: error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ImgBBError.invalidResponse
        }

        let decoder = JSONDecoder()

        // Try decoding the success response first
        if let imgbbResponse = try? decoder.decode(ImgBBResponse.self, from: data) {
            guard imgbbResponse.success else {
                throw ImgBBError.apiError(
                    statusCode: imgbbResponse.status,
                    message: "API returned success=false"
                )
            }
            return imgbbResponse
        }

        // Try decoding the error response format
        if let errorResponse = try? decoder.decode(ImgBBErrorResponse.self, from: data) {
            throw ImgBBError.apiError(
                statusCode: errorResponse.statusCode,
                message: errorResponse.error.message
            )
        }

        // Neither format decoded — report as decoding failure
        throw ImgBBError.decodingFailed(
            underlyingError: DecodingError.dataCorrupted(
                .init(codingPath: [], debugDescription: "Response matched neither success nor error format")
            ),
            statusCode: httpResponse.statusCode,
            responseBody: String(data: data, encoding: .utf8)
        )
    }
}
