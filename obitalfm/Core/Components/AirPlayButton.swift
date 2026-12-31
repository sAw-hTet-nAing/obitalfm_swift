//
//  AirPlayButton.swift
//  obitalfm
//

import AVKit
import SwiftUI

struct AirPlayButton: UIViewRepresentable {
    var tintColor: UIColor = .secondaryLabel

    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView()
        picker.tintColor = tintColor
        picker.activeTintColor = UIColor(AppTheme.Colors.liveIndicator)
        picker.prioritizesVideoDevices = false
        return picker
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {
        uiView.tintColor = tintColor
    }
}
