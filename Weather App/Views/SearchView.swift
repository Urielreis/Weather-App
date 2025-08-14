//
//  SearchView.swift
//  Weather App
//
//  Created by Uriel on 04/07/25.
//

import SwiftUI

struct SearchView: View {
    @ObservedObject var viewModel: WeatherViewModel
    @State private var isSearching = false
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Barra de pesquisa
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Buscar cidade...", text: $viewModel.searchText)
                    .focused($isTextFieldFocused)
                    .autocorrectionDisabled(true)
                    .submitLabel(.search)
                    .onSubmit {
                        if !viewModel.searchText.isEmpty {
                            isSearching = true
                            viewModel.searchCity()
                        }
                    }
                
                if !viewModel.searchText.isEmpty {
                    Button(action: {
                        viewModel.searchText = ""
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(12)
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(10)
            .padding(.horizontal)
            .padding(.top)
            
            // Botão de pesquisa
            Button(action: {
                if !viewModel.searchText.isEmpty {
                    isSearching = true
                    viewModel.searchCity()
                    isTextFieldFocused = false
                }
            }) {
                Text("Buscar")
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.searchText.isEmpty ? Color.blue.opacity(0.5) : Color.blue)
                    .cornerRadius(10)
                    .padding(.horizontal)
                    .padding(.top, 10)
            }
            .disabled(viewModel.searchText.isEmpty)
            
            if isSearching && viewModel.currentWeather != nil {
                // Exibe os resultados da pesquisa
                ScrollView {
                    VStack(spacing: 20) {
                        // Cabeçalho com localização
                        HStack {
                            Image(systemName: "location.fill")
                                .foregroundColor(.blue)
                            Text(viewModel.selectedCity ?? "Localização")
                                .font(.title2)
                                .fontWeight(.bold)
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.top)
                        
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
                                .fill(Color(UIColor.secondarySystemBackground))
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
                }
            } else if isSearching && !viewModel.isLoading {
                // Mensagem quando não há resultados
                VStack {
                    Spacer()
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                        .padding()
                    
                    Text("Nenhum resultado encontrado")
                        .font(.headline)
                    
                    Text("Tente buscar por outra cidade")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                }
            } else {
                // Mensagem inicial
                VStack {
                    Spacer()
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                        .padding()
                    
                    Text("Busque por uma cidade")
                        .font(.headline)
                    
                    Text("Digite o nome da cidade para ver a previsão do tempo")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    Spacer()
                }
            }
            
            Spacer()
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
    }
}

#Preview {
    SearchView(viewModel: WeatherViewModel())
}