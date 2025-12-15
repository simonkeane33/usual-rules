//
//  ImageCompressionService.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import UIKit

struct ImageCompressionService {
    /// Compress UIImage to JPEG data with max bytes constraint
    /// - Parameters:
    ///   - image: UIImage to compress
    ///   - maxBytes: Maximum bytes target (default 1MB)
    /// - Returns: Compressed JPEG data, or nil if compression fails
    static func jpegData(from image: UIImage, maxBytes: Int = 1_000_000) -> Data? {
        var compressionQuality: CGFloat = 0.8
        var imageData = image.jpegData(compressionQuality: compressionQuality)
        
        // Reduce quality until we're under maxBytes or hit minimum quality
        while let data = imageData, data.count > maxBytes && compressionQuality > 0.1 {
            compressionQuality -= 0.1
            imageData = image.jpegData(compressionQuality: compressionQuality)
        }
        
        return imageData
    }
}

