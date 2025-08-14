//
//  HourlyForecastView.swift
//  Weather App
//
//  Created by Uriel on 04/07/25.
//

import SwiftUI

struct HourlyForecastView: View {
    let forecasts: [ForecastItem]
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Previsão por Hora")
                .font(.headline)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(forecasts) { forecast in
                        VStack(spacing: 10) {
                            Text(forecast.formattedTime)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            AsyncImage(url: forecast.weather.first?.iconURL) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: 40, height: 40)
                            
                            Text(forecast.main.tempCelsius)
                                .font(.system(size: 16, weight: .medium))
                            
                            Text(forecast.weather.first?.description.capitalized ?? "")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .frame(width: 70)
                            
                            HStack(spacing: 4) {
                                Image(systemName: "drop.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(.blue)
                                
                                Text(forecast.precipitationProbability)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 8)
                        .background(Color(UIColor.secondarySystemBackground))
                        .cornerRadius(10)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical)
    }
}

#Preview {
    // Dados de exemplo para preview
    HourlyForecastView(forecasts: [])
}
