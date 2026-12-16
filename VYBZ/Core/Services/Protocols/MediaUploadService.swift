//
//  MediaUploadService.swift
//  VYBZ
//

import Foundation

protocol MediaUploadService {

	// Upload JPEG image data for a new post and return its public download URL
	func uploadPostImage(_ data: Data) async throws -> URL
}

enum MediaUploadError: LocalizedError {
	case notAuthenticated

	var errorDescription: String? {
		switch self {
			case .notAuthenticated:
				return "You need to be signed in to upload a photo."
		}
	}
}
