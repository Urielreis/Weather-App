//
//  DailyForecastView.swift
//  Weather App
//
//  Created by Uriel on 04/07/25.
//

import SwiftUI

struct DailyForecastView: View {
    let dailyForecasts: [String: [ForecastItem]]
    
    // Ordena as chaves de data para exibir em ordem cronológica
    private var sortedDates: [String] {
        return dailyForecasts.keys.sorted()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Previsão para 5 dias")
                .font(.headline)
                .padding(.horizontal)
            
            ForEach(sortedDates, id: \.self) { dateKey in
                if let forecasts = dailyForecasts[dateKey], let firstForecast = forecasts.first {
                    DailyForecastRow(
                        date: firstForecast.formattedDate,
                        icon: firstForecast.weather.first?.iconURL,
                        description: firstForecast.weather.first?.description.capitalized ?? "",
                        maxTemp: getMaxTemperature(for: forecasts),
                        minTemp: getMinTemperature(for: forecasts),
                        precipitation: getMaxPrecipitation(for: forecasts)
                    )
                    .padding(.horizontal)
                    
                    if dateKey != sortedDates.last {
                        Divider()
                            .padding(.horizontal)
                    }
                }
            }
        }
        .padding(.vertical)
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(15)
        .padding(.horizontal)
    }
    
    // Obtém a temperatura máxima do dia
    private func getMaxTemperature(for forecasts: [ForecastItem]) -> String {
        let maxTemp = forecasts.map { $0.main.tempMax }.max() ?? 0
        return String(format: "%.1f°C", maxTemp)
    }
    
    // Obtém a temperatura mínima do dia
    private func getMinTemperature(for forecasts: [ForecastItem]) -> String {
        let minTemp = forecasts.map { $0.main.tempMin }.min() ?? 0
        return String(format: "%.1f°C", minTemp)
    }
    
    // Obtém a probabilidade máxima de precipitação do dia
    private func getMaxPrecipitation(for forecasts: [ForecastItem]) -> String {
        let maxPop = forecasts.map { $0.pop }.max() ?? 0
        return "\(Int(maxPop * 100))%"
    }
}

struct DailyForecastRow: View {
    let date: String
    let icon: URL?
    let description: String
    let maxTemp: String
    let minTemp: String
    let precipitation: String
    
    var body: some View {
        HStack {
            Text(date)
                .font(.subheadline)
                .frame(width: 100, alignment: .leading)
            
            AsyncImage(url: icon) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } placeholder: {
                ProgressView()
            }
            .frame(width: 30, height: 30)
            
            Text(description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 4) {
                Image(systemName: "drop.fill")
                    .font(.caption2)
                    .foregroundColor(.blue)
                Text(precipitation)
                    .font(.caption)
            }
            .frame(width: 50)
            
            HStack(spacing: 8) {
                Text(minTemp)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(maxTemp)
                    .font(.subheadline)
                    .foregroundColor(.primary)
            }
            .frame(width: 100, alignment: .trailing)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    // Dados de exemplo para preview
    let dailyForecasts: [String: [ForecastItem]] = [:]
    
    return DailyForecastView(dailyForecasts: dailyForecasts)
}
