import Testing
import Foundation
@testable import ImgBBKit

@Suite("Model Decoding")
struct ModelDecodingTests {

    @Test("Decodes a complete success response from fixture JSON")
    func decodesSuccessResponse() throws {
        let url = try #require(
            Bundle.module.url(
                forResource: "SuccessResponse",
                withExtension: "json",
                subdirectory: "Fixtures"
            )
        )
        let data = try Data(contentsOf: url)
        let response = try JSONDecoder().decode(ImgBBResponse.self, from: data)

        #expect(response.success == true)
        #expect(response.status == 200)
        #expect(response.data.id == "abc123")
        #expect(response.data.title == "test-image")
        #expect(response.data.width == 800)
        #expect(response.data.height == 600)
        #expect(response.data.size == 102400)
        #expect(response.data.time == 1700000000)
        #expect(response.data.expiration == nil)
        #expect(response.data.image.mime == "image/png")
        #expect(response.data.thumb.url.contains("thumb"))
        #expect(response.data.medium == nil)
        #expect(response.data.deleteUrl == "https://ibb.co/abc123/delete/xyz789")
    }

    @Test("Decodes integer fields from actual JSON numbers")
    func decodesIntegerFields() throws {
        let json = """
        {
            "data": {
                "id": "x", "title": "x",
                "url_viewer": "x", "url": "x", "display_url": "x",
                "width": 1024, "height": 768, "size": 50000, "time": 1700000000,
                "expiration": 3600,
                "image": {"filename":"x","name":"x","mime":"image/png","extension":"png","url":"x"},
                "thumb": {"filename":"x","name":"x","mime":"image/png","extension":"png","url":"x"},
                "delete_url": "x"
            },
            "success": true,
            "status": 200
        }
        """.data(using: .utf8)!

        let response = try JSONDecoder().decode(ImgBBResponse.self, from: json)
        #expect(response.data.width == 1024)
        #expect(response.data.height == 768)
        #expect(response.data.size == 50000)
        #expect(response.data.expiration == 3600)
    }

    @Test("Decodes response with medium image present")
    func decodesWithMedium() throws {
        let json = """
        {
            "data": {
                "id": "x", "title": "x",
                "url_viewer": "x", "url": "x", "display_url": "x",
                "width": "100", "height": "100", "size": "1000", "time": "1700000000",
                "expiration": "0",
                "image": {"filename":"x","name":"x","mime":"image/png","extension":"png","url":"x"},
                "thumb": {"filename":"x","name":"x","mime":"image/png","extension":"png","url":"x"},
                "medium": {"filename":"m.png","name":"m","mime":"image/png","extension":"png","url":"https://example.com/m.png"},
                "delete_url": "x"
            },
            "success": true,
            "status": 200
        }
        """.data(using: .utf8)!

        let response = try JSONDecoder().decode(ImgBBResponse.self, from: json)
        let medium = try #require(response.data.medium)
        #expect(medium.filename == "m.png")
        #expect(medium.url == "https://example.com/m.png")
    }

    @Test("Non-zero expiration is preserved")
    func nonZeroExpiration() throws {
        let json = """
        {
            "data": {
                "id": "x", "title": "x",
                "url_viewer": "x", "url": "x", "display_url": "x",
                "width": "1", "height": "1", "size": "1", "time": "1",
                "expiration": "7200",
                "image": {"filename":"x","name":"x","mime":"x","extension":"x","url":"x"},
                "thumb": {"filename":"x","name":"x","mime":"x","extension":"x","url":"x"},
                "delete_url": "x"
            },
            "success": true,
            "status": 200
        }
        """.data(using: .utf8)!

        let response = try JSONDecoder().decode(ImgBBResponse.self, from: json)
        #expect(response.data.expiration == 7200)
    }
}
