//
//  FirebaseMediaUploadService.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 16/12/26.
//

import Foundation
import FirebaseAuth
import FirebaseStorage

final class FirebaseMediaUploadService: MediaUploadService {

	func uploadPostImage(_ data: Data) async throws -> URL {
		guard let uid = Auth.auth().currentUser?.uid else {
			throw MediaUploadError.notAuthenticated
		}

		let ref = Storage.storage().reference().child(
			"posts/\(uid)/\(UUID().uuidString).jpg")

		let metadata = StorageMetadata()
		metadata.contentType = "image/jpeg"

	    _ = try await ref.putDataAsync(data, metadata: metadata)
		return try await ref.downloadURL()
	}
}

