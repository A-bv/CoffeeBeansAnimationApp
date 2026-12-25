//
//  LShape.swift
//  CoffeeBeansAnimationApp
//
//  Created by Alexandre Bevilacqua on 12.01.2025.
//

import SwiftUI

struct LShape: Shape {
    var cornerRadius: CGFloat

    /// Side of the square cut out of the bottom-right corner.
    private let notchSize: CGFloat = 60

    func path(in rect: CGRect) -> Path {
        var path = Path()

        // First rounded rectangle
        path.addRoundedRect(in: CGRect(x: rect.minX, y: rect.minY, width: rect.width - notchSize, height: rect.height), cornerSize: CGSize(width: cornerRadius, height: cornerRadius))

        // Second rounded rectangle
        path.addRoundedRect(in: CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height - notchSize), cornerSize: CGSize(width: cornerRadius, height: cornerRadius))

        // Add a triangle in the inner angle
        let trianglePoint1 = CGPoint(x: rect.width - notchSize, y: rect.height - notchSize) // Start point of the triangle (corner of the L)
        let trianglePoint2 = CGPoint(x: rect.width - notchSize / 2, y: rect.height - notchSize)   // End point of the base of the triangle
        let trianglePoint3 = CGPoint(x: rect.width - notchSize, y: rect.height - notchSize / 2)   // Apex of the triangle (opposite the base)

        path.move(to: trianglePoint1)
        path.addLine(to: trianglePoint2)

        // Adjusted control point for a more visible curve
        let controlPoint = CGPoint(x: rect.width - notchSize + 5, y: rect.height - notchSize + 5) // Move control point away for more curvature
        path.addQuadCurve(to: trianglePoint3, control: controlPoint)

        path.closeSubpath()

        return path
    }
}

#Preview {
    LShape(cornerRadius: 20)
        .frame(width: 200, height: 200)
        .foregroundStyle(.blue)
        .padding()
}
