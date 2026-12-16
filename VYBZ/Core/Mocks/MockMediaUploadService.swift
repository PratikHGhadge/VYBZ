//
//  MockMediaUploadService.swift
//  VYBZ
//

import Foundation

final class MockMediaUploadService: MediaUploadService {

	// Writes the image to the temporary directory and returns its file URL
	func uploadPostImage(_ data: Data) async throws -> URL {
		try await Task.sleep(for: .milliseconds(600))

		let url = FileManager.default.temporaryDirectory
			.appendingPathComponent("\(UUID().uuidString).jpg")
		try data.write(to: url)
		return url
	}
}
