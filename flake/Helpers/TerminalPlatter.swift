//
//  TerminalPlatter.swift
//  PartyUI
//
//  Created by lunginspector on 3/3/26.
//

import SwiftUI

var terminalRad: CGFloat {
    if #available(iOS 19.0, *) { return 22 } else { return 14 }
}

struct TerminalPlatter: ViewModifier {
    private let s = RoundedRectangle(cornerRadius: 30, style: .continuous)
    func body(content: Content) -> some View {
        if #available(iOS 19.0, *){
            content
                .frame(height: 250)
                .glassEffect(in: s)
        }else{
            // ios 18- fallback
            content
                .frame(height: 250)
                .background(.ultraThinMaterial, in: s)
                .overlay(s
                        .strokeBorder(.white.opacity(0.15), lineWidth: 1)
                        .allowsHitTesting(false)
                )
        }
    }
}
#Preview{
    LogView().modifier(TerminalPlatter()).preferredColorScheme(.dark)
}
