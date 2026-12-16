//
//  PostMediaView.swift
//  VYBZ
//

import SwiftUI
import UIKit

// Renders post or avatar media from a remote URL, a local file URL, or an asset name
struct PostMediaView: View {

	let source: String?

	var body: some View {
		switch MediaSource(source) {
			case .remote(let url):
				AsyncImage(url: url) { phase in
					switch phase {
						case .success(let image):
							image
								.resizable()
								.scaledToFill()
						case .failure:
							placeholder
						default:
							placeholder
								.overlay {
									ProgressView()
										.tint(.white)
								}
					}
				}
			case .file(let image), .asset(let image):
				Image(uiImage: image)
					.resizable()
					.scaledToFill()
			case .none:
				placeholder
		}
	}

	private var placeholder: some View {
		Rectangle()
			.fill(
				LinearGradient(
					colors: [
						Color.white.opacity(0.10),
						Color.white.opacity(0.04)
					],
					startPoint: .topLeading,
					endPoint: .bottomTrailing
				)
			)
	}
}

private enum MediaSource {
	case remote(URL)
	case file(UIImage)
	case asset(UIImage)
	case none

	init(_ source: String?) {
		guard let source, !source.isEmpty else {
			self = .none
			return
		}

		if let url = URL(string: source), let scheme = url.scheme?.lowercased() {
			if scheme == "https" || scheme == "http" {
				self = .remote(url)
				return
			}
			if url.isFileURL {
				if let image = UIImage(contentsOfFile: url.path) {
					self = .file(image)
				} else {
					self = .none
				}
				return
			}
		}

		if let image = UIImage(named: source) {
			self = .asset(image)
		} else {
			self = .none
		}
	}
}

#Preview {
	PostMediaView(source: "post1")
		.frame(width: 200, height: 240)
		.clipped()
}
