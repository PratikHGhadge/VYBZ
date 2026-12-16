//
//  FirebaseMediaUploadService.swift
//  VYBZ
//

import Foundation
import FirebaseAuth
import FirebaseStorage

final class FirebaseMediaUploadService: MediaUploadService {

	// Resolved lazily so creating the service never touches Firebase before FirebaseApp.configure()
	private var storage: Storage {
		Storage.storage()
	}

	// Uploads to posts/{firebaseUID}/{uuid}.jpg so Storage rules can scope writes to the owner
	func uploadPostImage(_ data: Data) async throws -> URL {
		guard let uid = Auth.auth().currentUser?.uid else {
			throw MediaUploadError.notAuthenticated
		}

		let reference = storage
			.reference()
			.child("posts/\(uid)/\(UUID().uuidString).jpg")

		let metadata = StorageMetadata()
		metadata.contentType = "image/jpeg"

		_ = try await reference.putDataAsync(data, metadata: metadata)
		return try await reference.downloadURL()
	}
}
