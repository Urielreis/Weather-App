//
//  WeatherDetailView.swift
//  Weather App
//
//  Created by Uriel on 04/07/25.
//

import SwiftUI

struct WeatherDetailView: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(color)
                .frame(width: 30, height: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
        .padding(15)
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct WeatherDetailRow: View {
    let details: [(icon: String, title: String, value: String, color: Color)]
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
            ForEach(0..<details.count, id: \.self) { index in
                let detail = details[index]
                WeatherDetailView(
                    icon: detail.icon,
                    title: detail.title,
                    value: detail.value,
                    color: detail.color
                )
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    VStack {
        WeatherDetailView(
            icon: "thermometer",
            title: "Sensação Térmica",
            value: "25°C",
            color: .orange
        )
        
        WeatherDetailRow(details: [
            ("thermometer", "Sensação Térmica", "25°C", .orange),
            ("humidity", "Umidade", "70%", .blue),
            ("wind", "Vento", "10 km/h", .green),
            ("eye", "Visibilidade", "10 km", .purple)
        ])
    }
    .padding()
}