# ImgBBKit

A Swift package for the [imgBB](https://api.imgbb.com/) image hosting API. Swift 6, async/await, zero dependencies.

## Installation

```swift
.package(url: "https://github.com/your-org/imgbb-swift.git", from: "1.0.0")
```

## Usage

```swift
import ImgBBKit

let client = ImgBBClient(apiKey: "your-api-key")

// Upload raw image data
let response = try await client.upload(data: imageData, name: "photo", expiration: 3600)

// Upload a base64-encoded string
let response = try await client.upload(base64: base64String)

// Upload from a remote URL
let response = try await client.upload(url: "https://example.com/photo.jpg")

// Access the result
print(response.data.url)        // direct image URL
print(response.data.thumb.url)  // thumbnail URL
print(response.data.deleteUrl)  // deletion link
```

## Testing

Unit tests (model decoding, multipart builder) run without any configuration:

```bash
swift test
```

Integration tests hit the live imgBB API and require an API key. Pass it as an environment variable:

```bash
IMGBB_API_KEY=your_key_here swift test
```

Without the key, integration tests are automatically skipped.
