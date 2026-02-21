import Testing
import Foundation
@testable import ImgBBKit

@Suite("Multipart Form Data Builder")
struct MultipartFormDataTests {

    @Test("Builds body with base64 source and all optional fields")
    func buildsCompleteBody() {
        let boundary = "test-boundary"
        let body = MultipartFormData.build(
            apiKey: "test-key",
            source: .base64("aW1hZ2VkYXRh"),
            name: "photo",
            expiration: 3600,
            boundary: boundary
        )

        let bodyString = String(data: body, encoding: .utf8)!
        #expect(bodyString.contains("name=\"key\""))
        #expect(bodyString.contains("test-key"))
        #expect(bodyString.contains("name=\"image\""))
        #expect(bodyString.contains("aW1hZ2VkYXRh"))
        #expect(bodyString.contains("name=\"name\""))
        #expect(bodyString.contains("photo"))
        #expect(bodyString.contains("name=\"expiration\""))
        #expect(bodyString.contains("3600"))
        #expect(bodyString.contains("--\(boundary)--"))
    }

    @Test("Omits optional fields when nil")
    func omitsOptionalFields() {
        let boundary = "test-boundary"
        let body = MultipartFormData.build(
            apiKey: "test-key",
            source: .url("https://example.com/img.png"),
            name: nil,
            expiration: nil,
            boundary: boundary
        )

        let bodyString = String(data: body, encoding: .utf8)!
        #expect(bodyString.contains("name=\"key\""))
        #expect(bodyString.contains("name=\"image\""))
        #expect(!bodyString.contains("name=\"name\""))
        #expect(!bodyString.contains("name=\"expiration\""))
    }

    @Test("Data source is converted to base64")
    func dataSourceConvertsToBase64() {
        let imageData = Data("fake image content".utf8)
        let expectedBase64 = imageData.base64EncodedString()
        let boundary = "test-boundary"

        let body = MultipartFormData.build(
            apiKey: "k",
            source: .data(imageData),
            name: nil,
            expiration: nil,
            boundary: boundary
        )

        let bodyString = String(data: body, encoding: .utf8)!
        #expect(bodyString.contains(expectedBase64))
    }

    @Test("URL source sends URL string as image value")
    func urlSourceSendsString() {
        let boundary = "test-boundary"
        let imageUrl = "https://example.com/photo.jpg"

        let body = MultipartFormData.build(
            apiKey: "k",
            source: .url(imageUrl),
            name: nil,
            expiration: nil,
            boundary: boundary
        )

        let bodyString = String(data: body, encoding: .utf8)!
        #expect(bodyString.contains(imageUrl))
    }
}
