import Foundation

/// Builds multipart/form-data request bodies for the imgBB API.
enum MultipartFormData {

    /// Builds a complete multipart/form-data body.
    static func build(
        apiKey: String,
        source: ImgBBUploadSource,
        name: String?,
        expiration: Int?,
        boundary: String
    ) -> Data {
        var body = Data()

        appendTextField(to: &body, name: "key", value: apiKey, boundary: boundary)

        if let name {
            appendTextField(to: &body, name: "name", value: name, boundary: boundary)
        }

        if let expiration {
            appendTextField(to: &body, name: "expiration", value: String(expiration), boundary: boundary)
        }

        switch source {
        case .data(let imageData):
            appendTextField(to: &body, name: "image", value: imageData.base64EncodedString(), boundary: boundary)
        case .base64(let base64String):
            appendTextField(to: &body, name: "image", value: base64String, boundary: boundary)
        case .url(let urlString):
            appendTextField(to: &body, name: "image", value: urlString, boundary: boundary)
        }

        body.append(Data("--\(boundary)--\r\n".utf8))

        return body
    }

    // MARK: - Private

    private static func appendTextField(
        to data: inout Data,
        name: String,
        value: String,
        boundary: String
    ) {
        data.append(Data("--\(boundary)\r\n".utf8))
        data.append(Data("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".utf8))
        data.append(Data("\(value)\r\n".utf8))
    }
}
