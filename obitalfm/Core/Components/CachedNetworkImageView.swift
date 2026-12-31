//
//  CachedNetworkImageView.swift
//  obitalfm
//
//  Created by sAw on 31/12/2026.
//

import SwiftUI
import Kingfisher


struct CachedNetworkImageView:View {
    let urlString:String?
    let size:CGFloat
    var placeHolderIcon:String = "radio"
    
    var body: some View {
        
        KFImage(urlString.flatMap(URL.init(string:)))
            .placeholder {
                Image(systemName: placeHolderIcon)
                    .font(size >= 64 ? .title2 : .body)
                    .foregroundStyle(AppTheme.Colors.secondaryText)
            }
            .downsampling(size: CGSize(width: size * 3, height: size * 3 ))
            .cacheOriginalImage()
            .cancelOnDisappear(true)
            .fade(duration: 0.15)
            .resizable()
            .scaledToFit()
            .frame(width: size,height: size)
            .background(AppTheme.Colors.elevatedFill)
            .clipped()
        
    }
}
