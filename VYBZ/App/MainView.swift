//
//  MainView.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 13/06/26.
//

import SwiftUI

struct MainView: View {

	@ObservedObject var authViewModel: AuthViewModel

	@State private var selectedTab: MainTab = .home
	@State private var feedViewModel: FeedViewModel
	@State private var profileViewModel: ProfileViewModel
	@State private var storyViewModel: StoryViewModel
	@State private var createPostViewModel: CreatePostViewModel
	@State private var toastMessage: String?

	// Mock user ID until the user profile is backed by Firestore (matches ProfileTabView)
	private static let currentUserID = "user_001"

	init(authViewModel: AuthViewModel) {
		self.authViewModel = authViewModel

		let postService = MockPostService()
		let userService = MockUserService()

		_feedViewModel = State(
			initialValue: FeedViewModel(
				postService: postService,
				userService: userService,
				interactionService: MockPostInteractionService(),
				currentUserID: Self.currentUserID
			)
		)

		_createPostViewModel = State(
			initialValue: CreatePostViewModel(
				postService: postService,
				mediaUploadService: FirebaseMediaUploadService(),
				currentUserID: Self.currentUserID
			)
		)

		_profileViewModel = State(
			initialValue: ProfileViewModel(
				postService: MockPostService(),
				userService: MockUserService()
			)
		)

		_storyViewModel = State(
			initialValue: StoryViewModel(
				storyService: MockStoryService(),
				userService: MockUserService()
			)
		)
	}

	var body: some View {
		ZStack(alignment: .bottom) {
			AppBackground().ignoresSafeArea(.all)
			Group {
				switch selectedTab {
					case .home:
						HomeTabView(feedViewModel: feedViewModel)
					case .communities:
						CommunitiesTabView()
					case .create:
						CreateTabView(viewModel: createPostViewModel) {
							postCreated()
						}
					case .chat:
						ChatTabView(storyViewModel: storyViewModel)
					case .profile:
						ProfileTabView(profileViewModel: profileViewModel)
				}
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity)
			CustomTabBar(selectedTab: $selectedTab)

			if let toastMessage {
				ToastView(message: toastMessage)
					.frame(maxHeight: .infinity, alignment: .top)
					.padding(.top, 8)
					.transition(.move(edge: .top).combined(with: .opacity))
			}
		}
	}

	private func postCreated() {
		withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
			selectedTab = .home
			toastMessage = "Post shared successfully on VYBZ!"
		}

		Task {
			try? await Task.sleep(for: .seconds(2))
			withAnimation {
				toastMessage = nil
			}
		}
	}
}

#Preview {
	MainView(
		authViewModel: AuthViewModel()
	)
}
