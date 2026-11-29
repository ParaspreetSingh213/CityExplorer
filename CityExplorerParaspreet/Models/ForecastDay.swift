import Foundation

struct ForecastDay: Identifiable {
    let date: String
    let minimumTemperature: Double?
    let maximumTemperature: Double?
    let weatherCode: Int?

    var id: String {
        date
    }

    var description: String {
        weatherDescription(weatherCode)
    }

    var icon: String {
        weatherIcon(weatherCode)
    }
}
