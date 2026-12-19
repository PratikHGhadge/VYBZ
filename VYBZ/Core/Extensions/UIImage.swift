//
//  UIImage.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 19/12/26.
//

import UIKit

extension UIImage {
	func resized(maxDimension: CGFloat) -> UIImage {
		let longestSide = max(size.width, size.height)
		guard longestSide > maxDimension else { return self }

		let scale = maxDimension / longestSide
		let newSize = CGSize(
			width: (size.width * scale).rounded(),
			height: (size.height * scale).rounded()
		)

		let format = UIGraphicsImageRendererFormat.default()
		format.scale = 1
		return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
			draw(in: CGRect(origin: .zero, size: newSize))
		}
	}
}
