//
//  MediaUploadService.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 16/12/26.
//

import Foundation

protocol MediaUploadService {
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
