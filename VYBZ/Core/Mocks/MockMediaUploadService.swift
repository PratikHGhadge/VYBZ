//
//  MockMediaUploadService.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 16/12/26.
//

import Foundation

final class MockMediaUploadService: MediaUploadService {
	func uploadPostImage(_ data: Data) async throws -> URL {
		try await Task.sleep(for: .milliseconds(600))
		let url = FileManager.default.temporaryDirectory
			.appendingPathComponent("\(UUID().uuidString).jpg")
		try data.write(to: url)
		return url
	}
}
