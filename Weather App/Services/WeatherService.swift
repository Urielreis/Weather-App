//
//  WeatherService.swift
//  Weather App
//
//  Created by Uriel on 04/07/25.
//

import Foundation
import CoreLocation

enum WeatherError: Error {
    case invalidURL
    case invalidResponse
    case invalidData
    case networkError(Error)
    
    var message: String {
        switch self {
        case .invalidURL:
            return "URL inválida. Por favor, tente novamente."
        case .invalidResponse:
            return "Resposta inválida do servidor. Por favor, tente novamente."
        case .invalidData:
            return "Dados inválidos recebidos. Por favor, tente novamente."
        case .networkError(let error):
            return "Erro de rede: \(error.localizedDescription)"
        }
    }
}

class WeatherService {
    // Chave da API OpenWeatherMap
    private let apiKey = "6c83b59a-580c-11f0-bed1-0242ac130006-6c83b63a-580c-11f0-bed1-0242ac130006"
    private let baseURL = "https://api.openweathermap.org/data/2.5"
    
    // Singleton para acesso global
    static let shared = WeatherService()
    
    private init() {}
    
    // MARK: - Buscar clima atual por coordenadas
    func getCurrentWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {
        guard let url = URL(string: "\(baseURL)/weather?lat=\(latitude)&lon=\(longitude)&units=metric&appid=\(apiKey)&lang=pt_br") else {
            throw WeatherError.invalidURL
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                throw WeatherError.invalidResponse
            }
            
            let decoder = JSONDecoder()
            return try decoder.decode(WeatherResponse.self, from: data)
        } catch let decodingError as DecodingError {
            print("Erro de decodificação: \(decodingError)")
            throw WeatherError.invalidData
        } catch {
            print("Erro de rede: \(error)")
            throw WeatherError.networkError(error)
        }
    }
    
    // MARK: - Buscar clima atual por nome da cidade
    func getCurrentWeather(city: String) async throws -> WeatherResponse {
        let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        
        guard let url = URL(string: "\(baseURL)/weather?q=\(encodedCity)&units=metric&appid=\(apiKey)&lang=pt_br") else {
            throw WeatherError.invalidURL
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                throw WeatherError.invalidResponse
            }
            
            let decoder = JSONDecoder()
            return try decoder.decode(WeatherResponse.self, from: data)
        } catch let decodingError as DecodingError {
            print("Erro de decodificação: \(decodingError)")
            throw WeatherError.invalidData
        } catch {
            print("Erro de rede: \(error)")
            throw WeatherError.networkError(error)
        }
    }
    
    // MARK: - Buscar previsão de 5 dias por coordenadas
    func getForecast(latitude: Double, longitude: Double) async throws -> ForecastResponse {
        guard let url = URL(string: "\(baseURL)/forecast?lat=\(latitude)&lon=\(longitude)&units=metric&appid=\(apiKey)&lang=pt_br") else {
            throw WeatherError.invalidURL
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                throw WeatherError.invalidResponse
            }
            
            let decoder = JSONDecoder()
            return try decoder.decode(ForecastResponse.self, from: data)
        } catch let decodingError as DecodingError {
            print("Erro de decodificação: \(decodingError)")
            throw WeatherError.invalidData
        } catch {
            print("Erro de rede: \(error)")
            throw WeatherError.networkError(error)
        }
    }
    
    // MARK: - Buscar previsão de 5 dias por nome da cidade
    func getForecast(city: String) async throws -> ForecastResponse {
        let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? city
        
        guard let url = URL(string: "\(baseURL)/forecast?q=\(encodedCity)&units=metric&appid=\(apiKey)&lang=pt_br") else {
            throw WeatherError.invalidURL
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                throw WeatherError.invalidResponse
            }
            
            let decoder = JSONDecoder()
            return try decoder.decode(ForecastResponse.self, from: data)
        } catch let decodingError as DecodingError {
            print("Erro de decodificação: \(decodingError)")
            throw WeatherError.invalidData
        } catch {
            print("Erro de rede: \(error)")
            throw WeatherError.networkError(error)
        }
    }
}