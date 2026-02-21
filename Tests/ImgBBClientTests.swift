import Testing
import Foundation
@testable import ImgBBKit

@Suite(
    "ImgBB Client Integration",
    .enabled(if: ProcessInfo.processInfo.environment["IMGBB_API_KEY"] != nil)
)
struct ImgBBClientTests {

    private var client: ImgBBClient {
        ImgBBClient(apiKey: ProcessInfo.processInfo.environment["IMGBB_API_KEY"]!)
    }

    // 1x1 red PNG pixel
    private let tinyImageBase64 = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg=="

    @Test("Uploads a base64-encoded image")
    func uploadBase64() async throws {
        let response = try await client.upload(base64: tinyImageBase64, name: "test-pixel")

        #expect(response.success)
        #expect(response.status == 200)
        #expect(!response.data.url.isEmpty)
        #expect(!response.data.deleteUrl.isEmpty)
        #expect(response.data.image.mime.hasPrefix("image/"))
    }

    @Test("Uploads raw Data")
    func uploadData() async throws {
        let data = try #require(Data(base64Encoded: tinyImageBase64))
        let response = try await client.upload(data: data)

        #expect(response.success)
        #expect(response.status == 200)
        #expect(response.data.width > 0)
        #expect(response.data.height > 0)
    }

    @Test("Uploads from a remote URL")
    func uploadURL() async throws {
        let response = try await client.upload(
            url: "https://dummyimage.com/1x1/000/fff.png",
            name: "url-test"
        )

        #expect(response.success)
        #expect(response.data.width > 0)
    }

    @Test("Upload with expiration sets expiration value")
    func uploadWithExpiration() async throws {
        let response = try await client.upload(base64: tinyImageBase64, expiration: 120)

        #expect(response.success)
        #expect(response.data.expiration != nil)
    }

    @Test("Invalid expiration below minimum throws")
    func invalidExpirationBelowMinimum() async {
        await #expect(throws: ImgBBError.self) {
            try await client.upload(base64: tinyImageBase64, expiration: 10)
        }
    }

    @Test("Invalid expiration above maximum throws")
    func invalidExpirationAboveMaximum() async {
        await #expect(throws: ImgBBError.self) {
            try await client.upload(base64: tinyImageBase64, expiration: 20_000_000)
        }
    }
}
