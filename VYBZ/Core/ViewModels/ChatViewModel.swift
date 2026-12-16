//
//  ChatViewModel.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 14/09/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class ChatViewModel {
	private let conversationService: ConversationService
	private let userService: UserService

	var conversations: [Conversation] = []
	var users: [User] = []

	var isLoading = false
	var errorMessage: String?

	init(conversationService: ConversationService, userService: UserService) {
		self.conversationService = conversationService
		self.userService = userService
	}

	func loadConversation(userId: String) async {
		isLoading = true
		errorMessage = nil

		do {
			async let fetchConversations = conversationService.fetchConversations(
				userID: userId
			)

			async let fetchUsers = userService.fetchUsers()
			let (conversations, users) = try await (fetchConversations, fetchUsers)
			
			self.conversations = conversations
			self.users = users
		} catch {
			errorMessage = error.localizedDescription
		}
		isLoading = false
	}

	func otherUser(for conversation: Conversation, currentUserID: String) -> User? {
		guard let otherUserID = conversation.participantIDs.first(where: {
			$0 != currentUserID
		}) else {
			return nil
		}
		return users.first { $0.id == otherUserID }
	}
}
