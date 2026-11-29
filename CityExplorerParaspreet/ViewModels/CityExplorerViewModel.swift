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

    var searchText = ""
    var searchResults: [Place] = []

    var selectedPlace: Place?
    var selectedMarker: UUID?

    var route: MKRoute?
    var routeDestination = ""

    var isLoadingWeather = false
    var isSearching = false
    var isCalculatingRoute = false

    var showAlert = false
    var alertMessage = ""

    private let weatherService = WeatherService()
    private let mapService = MapService()

    private var weatherRequestId = UUID()
    private var searchRequestId = UUID()
    private var routeRequestId = UUID()

    func changeCity() {

        weatherRequestId = UUID()
        searchRequestId = UUID()
        routeRequestId = UUID()

        currentWeather = nil
        forecastDays = []

        searchText = ""
        searchResults = []

        selectedPlace = nil
        selectedMarker = nil

        route = nil
        routeDestination = ""

        isLoadingWeather = false
        isSearching = false
        isCalculatingRoute = false

        showAlert = false

        resetMap()
    }

    func resetMap() {

        cameraPosition = .region(selectedCity.region)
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

                displayError(
                    "Some weather information is unavailable."
                )
            }

        } catch {

            guard weatherRequestId == requestId,
                  selectedCity == city,
                  !Task.isCancelled else {
                return
            }

            displayError(
                "Unable to load weather. Please try again."
            )
        }
    }

    func searchPlaces() async {

        let query = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !query.isEmpty else {

            displayError(
                "Please enter a place to search."
            )

            return
        }

        let city = selectedCity
        let requestId = UUID()

        searchRequestId = requestId
        routeRequestId = UUID()

        isSearching = true
        isCalculatingRoute = false

        searchResults = []
        selectedPlace = nil
        selectedMarker = nil

        route = nil
        routeDestination = ""

        resetMap()

        defer {

            if searchRequestId == requestId {
                isSearching = false
            }
        }

        do {

            let places = try await mapService.searchPlaces(
                query: query,
                city: city
            )

            guard searchRequestId == requestId,
                  selectedCity == city,
                  !Task.isCancelled else {
                return
            }

            searchResults = places

            if searchResults.isEmpty {

                displayError(
                    "No places found in the selected city."
                )
            }

        } catch {

            guard searchRequestId == requestId,
                  selectedCity == city,
                  !Task.isCancelled else {
                return
            }

            if let mapError = error as? MKError,
               mapError.code == .placemarkNotFound {

                displayError(
                    "No places found in the selected city."
                )

            } else {

                displayError(
                    "Place search failed. Please try again."
                )
            }
        }
    }

    func selectPlace(_ place: Place) {

        routeRequestId = UUID()
        isCalculatingRoute = false

        route = nil
        routeDestination = ""

        selectedPlace = place
    }

    func selectMarker() {

        guard let markerId = selectedMarker else {
            return
        }

        if let place = searchResults.first(
            where: { $0.id == markerId }
        ) {

            selectPlace(place)
        }
    }

    func getDirections(to place: Place) async {

        let city = selectedCity
        let requestId = UUID()

        routeRequestId = requestId

        isCalculatingRoute = true

        route = nil
        routeDestination = ""

        selectedPlace = nil
        selectedMarker = nil

        defer {

            if routeRequestId == requestId {
                isCalculatingRoute = false
            }
        }

        do {

            let newRoute = try await mapService.calculateRoute(
                from: city,
                to: place
            )

            guard routeRequestId == requestId,
                  selectedCity == city,
                  !Task.isCancelled else {
                return
            }

            route = newRoute
            routeDestination = place.name

            cameraPosition = .rect(
                newRoute.polyline.boundingMapRect
            )

        } catch {

            guard routeRequestId == requestId,
                  selectedCity == city,
                  !Task.isCancelled else {
                return
            }

            displayError(
                "Unable to calculate a driving route."
            )
        }
    }

    func clearRoute() {

        routeRequestId = UUID()

        route = nil
        routeDestination = ""
        isCalculatingRoute = false

        resetMap()
    }

    func displayError(_ message: String) {

        alertMessage = message
        showAlert = true
    }
}
