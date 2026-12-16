//
//  CreatePostViewModel.swift
//  VYBZ
//

import Foundation
import Observation
import PhotosUI
import SwiftUI
import UIKit

@MainActor
@Observable
final class CreatePostViewModel {

	private let postService: PostService
	private let mediaUploadService: MediaUploadService
	private let currentUserID: String

	var selectedItem: PhotosPickerItem?
	var previewImage: UIImage?
	var caption = ""
	var location = ""

	var isLoadingImage = false
	var isSubmitting = false
	var errorMessage: String?

	private var imageData: Data?

	static let maxImageDimension: CGFloat = 1440
	static let jpegQuality: CGFloat = 0.8

	init(
		postService: PostService,
		mediaUploadService: MediaUploadService,
		currentUserID: String
	) {
		self.postService = postService
		self.mediaUploadService = mediaUploadService
		self.currentUserID = currentUserID
	}

	var canPost: Bool {
		imageData != nil && !isSubmitting && !isLoadingImage
	}

	// Load and compress the image picked in PhotosPicker
	func loadSelectedImage() async {
		guard let selectedItem else { return }

		isLoadingImage = true
		errorMessage = nil
		defer { isLoadingImage = false }

		do {
			guard
				let data = try await selectedItem.loadTransferable(type: Data.self),
				let image = UIImage(data: data)
			else {
				errorMessage = "Couldn't read that photo. Try another one."
				return
			}

			let resized = image.resized(maxDimension: Self.maxImageDimension)
			previewImage = resized
			imageData = resized.jpegData(compressionQuality: Self.jpegQuality)
		} catch {
			errorMessage = error.localizedDescription
		}
	}

	// Upload the photo, then create the post. Returns true on success.
	func submit() async -> Bool {
		guard let imageData, !isSubmitting else { return false }

		isSubmitting = true
		errorMessage = nil
		defer { isSubmitting = false }

		do {
			let mediaURL = try await mediaUploadService.uploadPostImage(imageData)
			let now = Date()

			let post = Post(
				id: UUID().uuidString,
				authorID: currentUserID,
				caption: caption.trimmedOrNil,
				mediaURL: mediaURL.absoluteString,
				mediaType: .photo,
				location: location.trimmedOrNil,
				createdAt: now,
				updatedAt: now,
				likesCount: 0,
				commentsCount: 0
			)

			try await postService.createPost(post)
			reset()
			return true
		} catch {
			errorMessage = error.localizedDescription
			return false
		}
	}

	func removeImage() {
		selectedItem = nil
		previewImage = nil
		imageData = nil
	}

	func reset() {
		removeImage()
		caption = ""
		location = ""
		errorMessage = nil
	}
}

// MARK: - Helpers

private extension String {
	var trimmedOrNil: String? {
		let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
		return trimmed.isEmpty ? nil : trimmed
	}
}

private extension UIImage {
	// Scale down so the longest side is at most maxDimension
	func resized(maxDimension: CGFloat) -> UIImage {
		let longestSide = max(size.width, size.height)
		guard longestSide > maxDimension else { return self }

		let scale = maxDimension / longestSide
		let newSize = CGSize(
			width: (size.width * scale).rounded(),
			height: (size.height * scale).rounded()
		)

		let format = UIGraphicsImageRendererFormat.default()
		format.scale = 1
		return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
			draw(in: CGRect(origin: .zero, size: newSize))
		}
	}
}
