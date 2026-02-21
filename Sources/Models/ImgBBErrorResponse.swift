import Foundation

/// The error response format returned by the imgBB API.
struct ImgBBErrorResponse: Decodable, Sendable {
    let statusCode: Int
    let error: ErrorDetail
    let statusTxt: String

    struct ErrorDetail: Decodable, Sendable {
        let message: String
        let code: Int
    }

    private enum CodingKeys: String, CodingKey {
        case statusCode = "status_code"
        case error
        case statusTxt = "status_txt"
    }
}
