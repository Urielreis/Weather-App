//
//  CurrentWeatherView.swift
//  Weather App
//
//  Created by Uriel on 04/07/25.
//

import SwiftUI

struct CurrentWeatherView: View {
    @ObservedObject var viewModel: WeatherViewModel
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Cabeçalho com localização e data
                VStack(spacing: 5) {
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundColor(.blue)
                        Text(viewModel.selectedCity ?? "Localização")
                            .font(.title2)
                            .fontWeight(.bold)
                        Spacer()
                        Button(action: {
                            viewModel.refreshWeather()
                        }) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 20))
                                .foregroundColor(.blue)
                        }
                    }
                    
                    Text(viewModel.currentDate)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                
                // Temperatura atual e condição
                VStack(spacing: 10) {
                    if let iconURL = viewModel.currentIconURL {
                        AsyncImage(url: iconURL) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 120, height: 120)
                        } placeholder: {
                            ProgressView()
                                .frame(width: 120, height: 120)
                        }
                    } else {
                        Image(systemName: "cloud.sun.fill")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 120, height: 120)
                            .foregroundColor(.blue)
                    }
                    
                    Text(viewModel.currentTemperature)
                        .font(.system(size: 60, weight: .medium))
                    
                    Text(viewModel.currentCondition)
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(colorScheme == .dark ? Color(UIColor.secondarySystemBackground) : Color.white)
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
                )
                .padding(.horizontal)
                
                // Detalhes do clima
                WeatherDetailRow(details: [
                    ("thermometer", "Sensação", viewModel.feelsLike, .orange),
                    ("humidity.fill", "Umidade", viewModel.humidity, .blue),
                    ("wind", "Vento", viewModel.windSpeed, .green),
                    ("eye.fill", "Visibilidade", viewModel.visibility, .purple)
                ])
                
                // Nascer e pôr do sol
                HStack(spacing: 15) {
                    WeatherDetailView(
                        icon: "sunrise.fill",
                        title: "Nascer do Sol",
                        value: viewModel.sunrise,
                        color: .orange
                    )
                    
                    WeatherDetailView(
                        icon: "sunset.fill",
                        title: "Pôr do Sol",
                        value: viewModel.sunset,
                        color: .red
                    )
                }
                .padding(.horizontal)
                
                // Previsão por hora
                if let forecast = viewModel.forecast {
                    let hourlyItems = Array(forecast.list.prefix(8))
                    HourlyForecastView(forecasts: hourlyItems)
                }
                
                // Previsão para 5 dias
                if !viewModel.dailyForecasts.isEmpty {
                    DailyForecastView(dailyForecasts: viewModel.dailyForecasts)
                }
                
                Spacer(minLength: 30)
            }
            .padding(.vertical)
        }
        .overlay {
            if viewModel.isLoading {
                ZStack {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    
                    VStack {
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(.white)
                        
                        Text("Carregando...")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.top, 10)
                    }
                    .padding(30)
                    .background(Color(UIColor.systemBackground).opacity(0.8))
                    .cornerRadius(15)
                }
            }
        }
        .alert("Erro", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .onAppear {
            viewModel.requestLocationPermission()
        }
    }
}

#Preview {
    CurrentWeatherView(viewModel: WeatherViewModel())
}