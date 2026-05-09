//
//  String+Localized.swift
//  UserVault
//
//  Created by Fernando Dair Sanchez Gomez on 9/5/26.
//

import Foundation

extension String {
    /// Returns the localized version of this string key.
    /// Looks up the key in Localizable.strings for the current locale.
    var localized: String {
        NSLocalizedString(self, comment: "")
    }
    
    /// Returns the localized version of this string key with format arguments.
    /// - Parameter arguments: Values to substitute in the format string
    /// - Returns: The formatted localized string
    func localized(with arguments: CVarArg...) -> String {
        String(format: NSLocalizedString(self, comment: ""), arguments: arguments)
    }
}
