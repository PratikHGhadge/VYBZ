//
//  String.swift
//  VYBZ
//
//  Created by Pratik Haridas Ghadge on 19/12/26.
//

import Foundation

extension String {
	var trimmedOrNil: String? {
		let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
		return trimmed.isEmpty ? nil : trimmed
	}
}
