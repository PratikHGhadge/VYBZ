//
//  CreateTabView.swift
//  VYBZ
//

import PhotosUI
import SwiftUI

struct CreateTabView: View {

	@State private var viewModel: CreatePostViewModel
	@FocusState private var focusedField: Field?

	// Called after the post is created
	var onPosted: () -> Void

	private enum Field {
		case caption
		case location
	}

	init(
		viewModel: CreatePostViewModel,
		onPosted: @escaping () -> Void = {}
	) {
		_viewModel = State(initialValue: viewModel)
		self.onPosted = onPosted
	}

	var body: some View {
		ZStack {
			AppBackground()
			VStack(spacing: 0) {
				header
				ScrollView(.vertical, showsIndicators: false) {
					VStack(spacing: 18) {
						photoPicker
						captionField
						locationField
						if let errorMessage = viewModel.errorMessage {
							Text(errorMessage)
								.font(.system(size: 13, weight: .medium))
								.foregroundStyle(Color.red.opacity(0.9))
								.frame(maxWidth: .infinity, alignment: .leading)
						}
						postButton
						Color.clear
							.frame(height: 100)
					}
					.padding(.horizontal, 16)
				}
				.scrollDismissesKeyboard(.interactively)
			}
		}
		.preferredColorScheme(.dark)
		.onChange(of: viewModel.selectedItem) {
			Task { await viewModel.loadSelectedImage() }
		}
	}
}

// MARK: - Header

private extension CreateTabView {

	var header: some View {
		HStack {
			Text("Share your vibe")
				.font(.system(size: 34, weight: .bold, design: .rounded))
				.foregroundStyle(.white)
				.lineLimit(1)

			Spacer()

			if viewModel.previewImage != nil && !viewModel.isSubmitting {
				Button("Clear") {
					viewModel.reset()
				}
				.font(.system(size: 15, weight: .semibold))
				.foregroundStyle(.white.opacity(0.8))
			}
		}
		.padding(.horizontal, 24)
		.padding(.top, 8)
		.padding(.bottom, 18)
	}
}

// MARK: - Photo Picker

private extension CreateTabView {

	var photoPicker: some View {
		PhotosPicker(
			selection: $viewModel.selectedItem,
			matching: .images,
			photoLibrary: .shared()
		) {
			ZStack {
				if let image = viewModel.previewImage {
					Image(uiImage: image)
						.resizable()
						.scaledToFill()
						.frame(maxWidth: .infinity)
						.aspectRatio(0.82, contentMode: .fit)
						.clipped()
						.overlay(alignment: .bottomTrailing) {
							Label("Change", systemImage: "photo.on.rectangle")
								.font(.system(size: 13, weight: .semibold))
								.foregroundStyle(.white)
								.padding(.horizontal, 12)
								.frame(height: 34)
								.background(.ultraThinMaterial, in: Capsule())
								.padding(14)
						}
				} else {
					emptyPickerState
				}

				if viewModel.isLoadingImage {
					Color.black.opacity(0.35)
					ProgressView()
						.tint(.white)
				}
			}
			.clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
			.overlay {
				RoundedRectangle(cornerRadius: 18, style: .continuous)
					.stroke(Color.white.opacity(0.10), lineWidth: 1)
			}
		}
		.disabled(viewModel.isSubmitting)
		.buttonStyle(.plain)
	}

	var emptyPickerState: some View {
		VStack(spacing: 12) {
			Image(systemName: "photo.badge.plus")
				.font(.system(size: 40, weight: .medium))
				.foregroundStyle(.white.opacity(0.85))

			Text("Pick a photo")
				.font(.system(size: 17, weight: .semibold))
				.foregroundStyle(.white)

			Text("Choose something from your library to share")
				.font(.system(size: 13, weight: .medium))
				.foregroundStyle(.white.opacity(0.6))
		}
		.frame(maxWidth: .infinity)
		.aspectRatio(0.82, contentMode: .fit)
		.background(Color.white.opacity(0.08))
	}
}

// MARK: - Fields

private extension CreateTabView {

	var captionField: some View {
		TextField(
			"Write a caption...",
			text: $viewModel.caption,
			axis: .vertical
		)
		.lineLimit(3...6)
		.focused($focusedField, equals: .caption)
		.modifier(InputFieldStyle())
	}

	var locationField: some View {
		HStack(spacing: 10) {
			Image(systemName: "mappin.and.ellipse")
				.foregroundStyle(.white.opacity(0.7))
			TextField("Add location", text: $viewModel.location)
				.focused($focusedField, equals: .location)
				.submitLabel(.done)
		}
		.modifier(InputFieldStyle())
	}

	var postButton: some View {
		Button {
			focusedField = nil
			Task {
				if await viewModel.submit() {
					Haptics.success()
					onPosted()
				} else {
					Haptics.error()
				}
			}
		} label: {
			HStack(spacing: 8) {
				if viewModel.isSubmitting {
					ProgressView()
						.tint(.black)
					Text("Posting...")
				} else {
					Text("Post")
				}
			}
			.font(.system(size: 17, weight: .bold))
			.foregroundStyle(.black)
			.frame(maxWidth: .infinity)
			.frame(height: 52)
			.background(
				Color.white.opacity(viewModel.canPost || viewModel.isSubmitting ? 1 : 0.4),
				in: RoundedRectangle(cornerRadius: 14, style: .continuous)
			)
		}
		.disabled(!viewModel.canPost)
	}
}

private struct InputFieldStyle: ViewModifier {
	func body(content: Content) -> some View {
		content
			.font(.system(size: 15, weight: .medium))
			.foregroundStyle(.white)
			.padding(.horizontal, 14)
			.padding(.vertical, 14)
			.background(
				Color.white.opacity(0.10),
				in: RoundedRectangle(cornerRadius: 14, style: .continuous)
			)
			.overlay {
				RoundedRectangle(cornerRadius: 14, style: .continuous)
					.stroke(Color.white.opacity(0.08), lineWidth: 1)
			}
	}
}

// MARK: - Preview

#Preview {
	CreateTabView(
		viewModel: CreatePostViewModel(
			postService: MockPostService(),
			mediaUploadService: MockMediaUploadService(),
			currentUserID: "user_001"
		)
	)
}
