//
//  CommentsViewModel.swift
//  VYBZ
//

import Foundation
import Observation

@MainActor
@Observable
final class CommentsViewModel {

	private let interactionService: PostInteractionService
	private let userService: UserService

	let postID: String
	let currentUserID: String
	private let onCommentAdded: @MainActor () -> Void

	var comments: [Comment] = []
	private var usersByID: [String: User] = [:]

	var draft = ""
	var isLoading = false
	var isSending = false
	var errorMessage: String?

	init(
		postID: String,
		currentUserID: String,
		interactionService: PostInteractionService,
		userService: UserService,
		onCommentAdded: @escaping @MainActor () -> Void = {}
	) {
		self.postID = postID
		self.currentUserID = currentUserID
		self.interactionService = interactionService
		self.userService = userService
		self.onCommentAdded = onCommentAdded
	}

	var canSend: Bool {
		!draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSending
	}

	func load() async {
		isLoading = true
		errorMessage = nil
		defer { isLoading = false }

		do {
			async let fetchedComments = interactionService.fetchComments(postID: postID)
			async let fetchedUsers = userService.fetchUsers()

			let loadedComments = try await fetchedComments
			let loadedUsers = try await fetchedUsers

			comments = loadedComments.sorted { $0.createdAt < $1.createdAt }
			usersByID = Dictionary(
				loadedUsers.map { ($0.id, $0) },
				uniquingKeysWith: { first, _ in first }
			)
		} catch {
			errorMessage = error.localizedDescription
		}
	}

	func send() async {
		let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
		guard !text.isEmpty, !isSending else { return }

		isSending = true
		errorMessage = nil
		defer { isSending = false }

		let now = Date()
		let comment = Comment(
			id: UUID().uuidString,
			postID: postID,
			userID: currentUserID,
			text: text,
			createdAt: now,
			updatedAt: now
		)

		do {
			try await interactionService.addComment(postID: postID, comment: comment)
			comments.append(comment)
			draft = ""
			onCommentAdded()
		} catch {
			errorMessage = error.localizedDescription
		}
	}

	func user(for comment: Comment) -> User? {
		usersByID[comment.userID]
	}
}
