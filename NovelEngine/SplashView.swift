//
//  SplashView.swift
//  VisualNovel
//
//  Created by Tensorcraft on 10/05/2025.
//

import Foundation
import SwiftUI

struct SplashView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image("messages")
                .resizable()
                .frame(width: 250, height: 250)
                .foregroundColor(.yellow)
            Text("NovelEngine")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text("SwiftUI narrative engine demo")
                .font(.headline)
                .foregroundColor(.white.opacity(0.75))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            Image("collection_bg")
        )
        .foregroundColor(.white)
    }
}

#Preview {
    SplashView()
}
