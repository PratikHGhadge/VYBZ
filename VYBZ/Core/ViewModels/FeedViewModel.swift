//
//  FeedViewModel.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 06/09/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class FeedViewModel {

	private let postService: PostService
	private let userService: UserService
	private let interactionService: PostInteractionService

	let currentUserID: String

	var posts: [Post] = []
	var users: [User] = []
	var likedPostIDs: Set<String> = []

	var isLoading = false
	var errorMessage: String?

	// Posts with a like/unlike request in flight, to ignore double taps
	private var pendingLikePostIDs: Set<String> = []

	init(
		postService: PostService,
		userService: UserService,
		interactionService: PostInteractionService,
		currentUserID: String
	) {
		self.postService = postService
		self.userService = userService
		self.interactionService = interactionService
		self.currentUserID = currentUserID
	}
	
	func loadFeed() async {
		isLoading = true
		errorMessage = nil

		do {
			async let fetchedPosts = postService.fetchPosts()
			async let fetchedUsers = userService.fetchUsers()
			async let fetchedLikes = interactionService.fetchLikedPostIDs(userID: currentUserID)

			posts = try await fetchedPosts
			users = try await fetchedUsers
			likedPostIDs = try await fetchedLikes
		} catch {
			errorMessage = error.localizedDescription
		}
		isLoading = false
	}

	func user(for post: Post) -> User? {
		users.first {
			$0.id == post.authorID
		}
	}

	func isLiked(_ post: Post) -> Bool {
		likedPostIDs.contains(post.id)
	}

	// Optimistically flip the like, then roll back if the request fails
	func toggleLike(for post: Post) async {
		guard !pendingLikePostIDs.contains(post.id) else { return }
		pendingLikePostIDs.insert(post.id)
		defer { pendingLikePostIDs.remove(post.id) }

		let wasLiked = isLiked(post)
		applyLike(!wasLiked, postID: post.id)

		do {
			if wasLiked {
				try await interactionService.unlikePost(postID: post.id, userID: currentUserID)
			} else {
				try await interactionService.likePost(postID: post.id, userID: currentUserID)
			}
		} catch {
			applyLike(wasLiked, postID: post.id)
			errorMessage = error.localizedDescription
		}
	}

	func commentAdded(to postID: String) {
		updatePost(postID) { $0.updating(commentsCount: $0.commentsCount + 1) }
	}

	func makeCommentsViewModel(for post: Post) -> CommentsViewModel {
		CommentsViewModel(
			postID: post.id,
			currentUserID: currentUserID,
			interactionService: interactionService,
			userService: userService,
			onCommentAdded: { [weak self] in
				self?.commentAdded(to: post.id)
			}
		)
	}

	// MARK: - Private

	private func applyLike(_ liked: Bool, postID: String) {
		if liked {
			likedPostIDs.insert(postID)
		} else {
			likedPostIDs.remove(postID)
		}
		updatePost(postID) {
			$0.updating(likesCount: $0.likesCount + (liked ? 1 : -1))
		}
	}

	private func updatePost(_ postID: String, _ transform: (Post) -> Post) {
		guard let index = posts.firstIndex(where: { $0.id == postID }) else { return }
		posts[index] = transform(posts[index])
	}
}
