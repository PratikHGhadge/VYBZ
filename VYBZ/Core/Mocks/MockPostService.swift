//
//  MockPostService.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 06/09/26.
//

import Foundation

final class  MockPostService: PostService {

	// Fetch feed posts
	func fetchPosts() async throws -> [Post] {
		try await Task.sleep(for: .milliseconds(300))
		return MockData.posts
	}

	// fetch posts for specific user
	func fetchPosts(userID: String) async throws -> [Post] {
		try await Task.sleep(for: .milliseconds(300))

		return MockData.posts.filter {
			$0.authorID == userID
		}
	}

	// Fetch individual post
	func fetchPost(id: String) async throws -> Post? {
		try await Task.sleep(for: .milliseconds(300))
		return MockData.posts.first { $0.id == id }
	}

	// Create post
	func createPost(_ post: Post) async throws {
		try await Task.sleep(for: .milliseconds(300))

		// Newest first, so the post shows at the top of the feed
		MockData.posts.insert(post, at: 0)
	}

	// Delete post
	func deletePost(id: String) async throws {
		try await Task.sleep(for: .milliseconds(300))

		MockData.posts.removeAll {
			$0.id == id
		}
	}
}
