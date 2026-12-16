//
//  SocialPostCard.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 20/08/26.
//

import SwiftUI

struct SocialPostCard: View {

	let post: Post
	let user: User
	let isLiked: Bool
	let onLikeTapped: () -> Void
	let makeCommentsViewModel: () -> CommentsViewModel

	@State private var showComments = false

	var body: some View {
		ZStack {
			postImage
			VStack(spacing: 0) {
				postHeader
				Spacer()
				engagementBar
					.padding(25)
			}
		}
		.background(
			Color.black.opacity(0.10)
		)
		.clipShape(
			RoundedRectangle(
				cornerRadius: 18,
				style: .continuous
			)
		)
		.overlay {
			RoundedRectangle(
				cornerRadius: 18,
				style: .continuous
			)
			.stroke(
				Color.white.opacity(0.08),
				lineWidth: 1
			)
		}
		.shadow(
			color: .black.opacity(0.25),
			radius: 18,
			x: 0,
			y: 9
		)
	}
}

// MARK: - Post Image

private extension SocialPostCard {

	var postImage: some View {
		ZStack {
			PostMediaView(source: post.mediaURL)
				.frame(
					maxWidth: .infinity
				)
				.aspectRatio(
					0.82,
					contentMode: .fit
				)
				.clipped()

			// Subtle bottom gradient for readability.
			LinearGradient(
				colors: [
					.clear,
					.black.opacity(0.16)
				],
				startPoint: .center,
				endPoint: .bottom
			)
		}
	}
}


private extension SocialPostCard {

	var engagementBar: some View {
		HStack(spacing: 18) {
			Button {
				Haptics.light()
				onLikeTapped()
			} label: {
				HStack(spacing: 5) {
					Image(
						systemName:
							isLiked
						? "heart.fill"
						: "heart"
					)
					.foregroundStyle(
						isLiked
						? Color.pink
						: Color.white
					)
					.contentTransition(.symbolEffect(.replace))

					Text(
						post.likesCount.formatted()
					)
					.contentTransition(.numericText())
					.foregroundStyle(
						Color.white.opacity(0.88)
					)
				}
			}

			Button {
				showComments = true
			} label: {
				HStack(spacing: 5) {
					Image(
						systemName:
							"bubble.right"
					)

					Text(
						post.commentsCount.formatted()
					)
					.foregroundStyle(
						Color.white.opacity(0.88)
					)
				}
			}

			Button {
				// Save
			} label: {
				Image(
					systemName: "bookmark"
				)
			}
		}
		.font(
			.system(
				size: 18,
				weight: .semibold
			)
		)
		.foregroundStyle(.white)
		.padding(.horizontal, 10)
		.frame(height: 45)
		.background(
			Color.white.opacity(0.28),
			in: RoundedRectangle(cornerRadius: 12)
		)
		.sheet(
			isPresented: $showComments
		) {
			CommentsView(viewModel: makeCommentsViewModel())
				.presentationDetents(
					[.medium, .large]
				)
		}
	}
}

// MARK: - Post Header

private extension SocialPostCard {

	var postHeader: some View {
		HStack(spacing: 11) {

			PostMediaView(source: user.avatarURL?.absoluteString)
				.frame(
					width: 42,
					height: 42
				)
				.clipShape(Circle())
				.overlay {
					Circle()
						.stroke(
							Color.white.opacity(0.50),
							lineWidth: 1
						)
				}

			VStack(
				alignment: .leading,
				spacing: 3
			) {

				HStack(spacing: 5) {
					Text(user.userName)
						.font(.system(size: 15, weight: .bold))
						.foregroundStyle(.white)
						.shadow(color: .black, radius: 1, x: 0, y: 0)

					if user.isVerified {
						Image(
							systemName:
								"checkmark.seal.fill"
						)
						.font(
							.system(size: 12)
						)
						.foregroundStyle(.white)
						.shadow(color: .black, radius: 1, x: 0, y: 0)
					}
				}

				HStack(spacing: 6) {
					Text(post.createdAt.timeAgo)

					if let location = post.location, !location.isEmpty {
						Text("•")

						Text(location)
					}
				}
				.font(
					.system(
						size: 11,
						weight: .medium
					)
				)
				.foregroundStyle(
					.white.opacity(0.62)
				)
				.shadow(color: .clear, radius: 1, x: 0, y: 0)
			}

			Spacer()

			Button {
				// Follow user
			} label: {
				Text("Follow")
					.font(
						.system(
							size: 13,
							weight: .semibold
						)
					)
					.foregroundStyle(.white)
					.shadow(color: .black, radius: 1, x: 0, y: 0)
					.padding(.horizontal, 19)
					.frame(height: 38)
					.background(
						Color.white.opacity(0.28),
						in: RoundedRectangle(cornerRadius: 6)
					)
					.overlay {
						RoundedRectangle(cornerRadius: 8)
							.stroke(
								Color.white.opacity(0.10),
								lineWidth: 1
							)
					}
			}
			.shadow(color: .clear, radius: 1, x: 0, y: 0)
		}
		.padding(
			EdgeInsets(
				top: 14,
				leading: 15,
				bottom: 13,
				trailing: 15
			)
		)
	}
}

#Preview {
	SocialPostCard(
		post: MockData.posts.first!,
		user: MockData.users.first!,
		isLiked: true,
		onLikeTapped: {},
		makeCommentsViewModel: {
			CommentsViewModel(
				postID: MockData.posts.first!.id,
				currentUserID: "user_001",
				interactionService: MockPostInteractionService(),
				userService: MockUserService()
			)
		}
	)
}
