//
//  WeatherModel.swift
//  Weather App
//
//  Created by Uriel on 04/07/25.
//

import Foundation

// MARK: - Modelo principal para a resposta da API de clima atual
struct WeatherResponse: Codable {
    let coord: Coordinates
    let weather: [Weather]
    let base: String
    let main: Main
    let visibility: Int
    let wind: Wind
    let clouds: Clouds
    let dt: Int
    let sys: Sys
    let timezone: Int
    let id: Int
    let name: String
    let cod: Int
}

// MARK: - Coordenadas geográficas
struct Coordinates: Codable {
    let lon: Double
    let lat: Double
}

// MARK: - Condições meteorológicas
struct Weather: Codable, Identifiable {
    let id: Int
    let main: String
    let description: String
    let icon: String
    
    // URL para o ícone da condição meteorológica
    var iconURL: URL {
        return URL(string: "https://openweathermap.org/img/wn/\(icon)@2x.png")!
    }
}

// MARK: - Dados principais de temperatura e umidade
struct Main: Codable {
    let temp: Double
    let feelsLike: Double
    let tempMin: Double
    let tempMax: Double
    let pressure: Int
    let humidity: Int
    
    enum CodingKeys: String, CodingKey {
        case temp
        case feelsLike = "feels_like"
        case tempMin = "temp_min"
        case tempMax = "temp_max"
        case pressure
        case humidity
    }
    
    // Temperatura formatada em Celsius
    var tempCelsius: String {
        return String(format: "%.1f°C", temp)
    }
    
    // Sensação térmica formatada
    var feelsLikeCelsius: String {
        return String(format: "%.1f°C", feelsLike)
    }
}

// MARK: - Dados de vento
struct Wind: Codable {
    let speed: Double
    let deg: Int
    let gust: Double?
    
    // Direção do vento em formato textual
    var direction: String {
        switch deg {
        case 0...22, 338...360: return "N"
        case 23...67: return "NE"
        case 68...112: return "E"
        case 113...157: return "SE"
        case 158...202: return "S"
        case 203...247: return "SW"
        case 248...292: return "W"
        case 293...337: return "NW"
        default: return ""
        }
    }
}

// MARK: - Dados de nuvens
struct Clouds: Codable {
    let all: Int
}

// MARK: - Dados do sistema
struct Sys: Codable {
    let type: Int?
    let id: Int?
    let country: String
    let sunrise: Int
    let sunset: Int
    
    // Horário do nascer do sol formatado
    func formattedSunrise(timezone: Int) -> String {
        let date = Date(timeIntervalSince1970: Double(sunrise) + Double(timezone))
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    // Horário do pôr do sol formatado
    func formattedSunset(timezone: Int) -> String {
        let date = Date(timeIntervalSince1970: Double(sunset) + Double(timezone))
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}