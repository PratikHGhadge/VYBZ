//
//  CommentsView.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 20/08/26.
//

import SwiftUI

struct CommentsView: View {

	@State private var viewModel: CommentsViewModel
	@FocusState private var isInputFocused: Bool

	init(viewModel: CommentsViewModel) {
		_viewModel = State(initialValue: viewModel)
	}

	var body: some View {
		NavigationStack {
			VStack(spacing: 0) {
				content
				inputBar
			}
			.navigationTitle("Comments")
			.navigationBarTitleDisplayMode(.inline)
			.task {
				await viewModel.load()
			}
		}
		.preferredColorScheme(.dark)
	}
}

// MARK: - Content

private extension CommentsView {

	@ViewBuilder
	var content: some View {
		if viewModel.isLoading && viewModel.comments.isEmpty {
			Spacer()
			ProgressView()
			Spacer()
		} else if viewModel.comments.isEmpty {
			Spacer()
			VStack(spacing: 8) {
				Image(systemName: "bubble.left.and.bubble.right")
					.font(.system(size: 30, weight: .medium))
					.foregroundStyle(.secondary)
				Text("No comments yet")
					.font(.headline)
				Text("Start the conversation.")
					.font(.subheadline)
					.foregroundStyle(.secondary)
			}
			Spacer()
		} else {
			ScrollViewReader { proxy in
				ScrollView {
					LazyVStack(alignment: .leading, spacing: 18) {
						ForEach(viewModel.comments) { comment in
							CommentRow(
								comment: comment,
								user: viewModel.user(for: comment)
							)
							.id(comment.id)
						}
					}
					.padding(16)
				}
				.onChange(of: viewModel.comments.count) {
					if let last = viewModel.comments.last {
						withAnimation {
							proxy.scrollTo(last.id, anchor: .bottom)
						}
					}
				}
			}
		}
	}

	var inputBar: some View {
		VStack(spacing: 6) {
			if let errorMessage = viewModel.errorMessage {
				Text(errorMessage)
					.font(.footnote)
					.foregroundStyle(.red)
					.frame(maxWidth: .infinity, alignment: .leading)
			}

			HStack(spacing: 10) {
				TextField(
					"Add a comment...",
					text: $viewModel.draft,
					axis: .vertical
				)
				.lineLimit(1...4)
				.focused($isInputFocused)
				.padding(.horizontal, 14)
				.padding(.vertical, 10)
				.background(
					Color.white.opacity(0.10),
					in: RoundedRectangle(cornerRadius: 18, style: .continuous)
				)

				Button {
					Task {
						await viewModel.send()
						if viewModel.errorMessage == nil {
							Haptics.light()
						}
					}
				} label: {
					Group {
						if viewModel.isSending {
							ProgressView()
						} else {
							Image(systemName: "arrow.up.circle.fill")
								.font(.system(size: 30))
						}
					}
					.frame(width: 34, height: 34)
				}
				.disabled(!viewModel.canSend)
			}
		}
		.padding(.horizontal, 16)
		.padding(.vertical, 10)
		.background(.ultraThinMaterial)
	}
}

// MARK: - Row

private struct CommentRow: View {

	let comment: Comment
	let user: User?

	var body: some View {
		HStack(alignment: .top, spacing: 12) {
			PostMediaView(source: user?.avatarURL?.absoluteString)
				.frame(width: 34, height: 34)
				.clipShape(Circle())

			VStack(alignment: .leading, spacing: 4) {
				HStack(spacing: 6) {
					Text(user?.userName ?? "Unknown")
						.font(.system(size: 14, weight: .semibold))

					if user?.isVerified == true {
						Image(systemName: "checkmark.seal.fill")
							.font(.system(size: 11))
					}

					Text(comment.createdAt.timeAgo)
						.font(.system(size: 12))
						.foregroundStyle(.secondary)
				}

				Text(comment.text)
					.font(.system(size: 14))
					.fixedSize(horizontal: false, vertical: true)
			}

			Spacer(minLength: 0)
		}
	}
}

// MARK: - Preview

#Preview {
	CommentsView(
		viewModel: CommentsViewModel(
			postID: "post_001",
			currentUserID: "user_001",
			interactionService: MockPostInteractionService(),
			userService: MockUserService()
		)
	)
}
