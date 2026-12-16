//
//  MockPostInteractionService.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 06/09/26.
//

import Foundation

final class MockPostInteractionService: PostInteractionService {

	// Like post
	func likePost(postID: String, userID: String) async throws {
		try await Task.sleep(for: .milliseconds(300))

		let alreadyLiked = MockData.postLikes.contains {
			$0.postID == postID && $0.userID == userID
		}

		guard !alreadyLiked else {
			return
		}

		let like = PostLike(
			id: UUID().uuidString,
			postID: postID,
			userID: userID,
			createdAt: Date()
		)

		MockData.postLikes.append(like)
		updatePost(postID) { $0.updating(likesCount: $0.likesCount + 1) }
	}

	// Unlike post
	func unlikePost(postID: String, userID: String) async throws {
		try await Task.sleep(for: .milliseconds(300))

		let countBefore = MockData.postLikes.count
		MockData.postLikes.removeAll {
			$0.postID == postID && $0.userID == userID
		}
		if MockData.postLikes.count < countBefore {
			updatePost(postID) { $0.updating(likesCount: $0.likesCount - 1) }
		}
	}

	// IDs of the posts this user has liked
	func fetchLikedPostIDs(userID: String) async throws -> Set<String> {
		try await Task.sleep(for: .milliseconds(300))

		return Set(
			MockData.postLikes
				.filter { $0.userID == userID }
				.map(\.postID)
		)
	}

	// Fetch comments for the specific post
	func fetchComments(postID: String) async throws -> [Comment] {
		try await Task.sleep(for : .milliseconds(300))

		return MockData.comments.filter {
			$0.postID == postID
		}
	}

	// Add comment on post
	func addComment(postID: String, comment: Comment) async throws {
		try await Task.sleep(for: .milliseconds(300))
		MockData.comments.append(comment)
		updatePost(postID) { $0.updating(commentsCount: $0.commentsCount + 1) }
	}

	// Keep the stored post counts in sync with likes and comments
	private func updatePost(_ postID: String, _ transform: (Post) -> Post) {
		guard let index = MockData.posts.firstIndex(where: { $0.id == postID }) else {
			return
		}
		MockData.posts[index] = transform(MockData.posts[index])
	}
}
