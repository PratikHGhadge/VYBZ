//
//  CreatePostViewModel.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 19/12/26.
//

import Foundation

import Foundation
import Observation
import PhotosUI
import SwiftUI
import UIKit

@MainActor
@Observable
final class CreatePostViewModel {

	// MARK: - Dependencies
	private let postService: PostService
	private let mediaUploadService: MediaUploadService
	private let currentUserID: String

	// MARK: State the screen reads
	var selectedItem: PhotosPickerItem?
	var previewImage: UIImage?
	var caption: String = ""
	var location: String = ""

	var isLoadingImage: Bool = false
	var isSubmitting: Bool = false
	var errorMessage: String?

	private var imageData: Data?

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

	// MARK: Load the picked photo
	func loadSelectedImage() async {
		guard let selectedItem else {
			return
		}

		isLoadingImage = true
		errorMessage = nil
		defer {
			isLoadingImage = false
		}

		do {
			guard let data = try await selectedItem.loadTransferable(
				type: Data.self
			), let image = UIImage(data: data) else {
				errorMessage = "Couldn't read that photo. Try another one."
				return
			}

			let resized = image.resized(maxDimension: 1440)
			self.previewImage = resized
			imageData = resized.jpegData(compressionQuality: 0.8)
		} catch {
			errorMessage = error.localizedDescription
		}

	}

	// MARK: - Upload + create post

	func submit() async -> Bool {
		guard let imageData, !isSubmitting else {
			return false
		}
		isSubmitting = true
		errorMessage = nil
		defer {
			isSubmitting = false
		}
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

	func reset() {
		selectedItem = nil
		previewImage = nil
		caption = ""
		location = ""
		imageData = nil
		errorMessage = nil
	}
}
