//
//  CompactLabelStyle.swift
//  simmer
//
//  Created by Myron Dulay on 2/2/26.
//

import SwiftUI

struct CompactLabelStyle: LabelStyle {
  var spacing: CGFloat = 4

  func makeBody(configuration: Configuration) -> some View {
    HStack(spacing: spacing) {
      configuration.icon
      configuration.title
    }
  }
}

extension LabelStyle where Self == CompactLabelStyle {
  static var compact: CompactLabelStyle {
    CompactLabelStyle()
  }

  static func compact(spacing: CGFloat) -> CompactLabelStyle {
    CompactLabelStyle(spacing: spacing)
  }
}
