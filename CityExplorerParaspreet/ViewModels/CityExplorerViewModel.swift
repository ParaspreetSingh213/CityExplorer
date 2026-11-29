import Foundation
import Observation
import MapKit
import SwiftUI

@MainActor
@Observable
class CityExplorerViewModel {

    var selectedCity = City.cities[0]

    var cameraPosition: MapCameraPosition =
        .region(City.cities[0].region)

    var currentWeather: CurrentWeather?
    var forecastDays: [ForecastDay] = []

    var isLoadingWeather = false

    var showAlert = false
    var alertMessage = ""

    private let weatherService = WeatherService()
    private var weatherRequestId = UUID()

    func changeCity() {
        cameraPosition = .region(selectedCity.region)
        currentWeather = nil
        forecastDays = []
        weatherRequestId = UUID()
        isLoadingWeather = false
    }

    func loadWeather() async {

        let city = selectedCity
        let requestId = UUID()

        weatherRequestId = requestId
        isLoadingWeather = true

        defer {
            if weatherRequestId == requestId {
                isLoadingWeather = false
            }
        }

        do {
            let response = try await weatherService.fetchWeather(
                for: city
            )

            guard weatherRequestId == requestId,
                  selectedCity == city,
                  !Task.isCancelled else {
                return
            }

            currentWeather = response.current
            forecastDays = []

            if let daily = response.daily {

                for index in daily.time.indices.prefix(5) {

                    let minimum = daily.temperature_2m_min.indices.contains(index)
                        ? daily.temperature_2m_min[index] : nil

                    let maximum = daily.temperature_2m_max.indices.contains(index)
                        ? daily.temperature_2m_max[index] : nil

                    let code = daily.weather_code.indices.contains(index)
                        ? daily.weather_code[index] : nil

                    let day = ForecastDay(
                        date: daily.time[index],
                        minimumTemperature: minimum,
                        maximumTemperature: maximum,
                        weatherCode: code
                    )

                    forecastDays.append(day)
                }
            }

            if currentWeather == nil || forecastDays.count < 5 {
                displayError("Some weather information is unavailable.")
            }

        } catch {

            guard weatherRequestId == requestId,
                  selectedCity == city,
                  !Task.isCancelled else {
                return
            }

            displayError("Unable to load weather. Please try again.")
        }
    }

    func displayError(_ message: String) {
        alertMessage = message
        showAlert = true
    }
}
