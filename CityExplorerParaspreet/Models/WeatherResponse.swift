import Foundation

struct WeatherResponse: Codable {
    let current: CurrentWeather?
    let daily: DailyWeather?
}

struct CurrentWeather: Codable {
    let temperature_2m: Double?
    let relative_humidity_2m: Double?
    let weather_code: Int?
}

struct DailyWeather: Codable {
    let time: [String]
    let temperature_2m_max: [Double?]
    let temperature_2m_min: [Double?]
    let weather_code: [Int?]
}

func weatherDescription(_ code: Int?) -> String {
    switch code {
    case 0:
        return "Clear Sky"
    case 1:
        return "Mainly Clear"
    case 2:
        return "Partly Cloudy"
    case 3:
        return "Overcast"
    case 45, 48:
        return "Foggy"
    case 51, 53, 55, 56, 57:
        return "Drizzle"
    case 61, 63, 65, 66, 67:
        return "Rain"
    case 71, 73, 75, 77:
        return "Snow"
    case 80, 81, 82:
        return "Rain Showers"
    case 85, 86:
        return "Snow Showers"
    case 95, 96, 99:
        return "Thunderstorm"
    default:
        return "Unavailable"
    }
}

func weatherIcon(_ code: Int?) -> String {
    switch code {
    case 0, 1:
        return "sun.max.fill"
    case 2:
        return "cloud.sun.fill"
    case 3:
        return "cloud.fill"
    case 45, 48:
        return "cloud.fog.fill"
    case 51, 53, 55, 56, 57:
        return "cloud.drizzle.fill"
    case 61, 63, 65, 66, 67, 80, 81, 82:
        return "cloud.rain.fill"
    case 71, 73, 75, 77, 85, 86:
        return "cloud.snow.fill"
    case 95, 96, 99:
        return "cloud.bolt.rain.fill"
    default:
        return "questionmark.circle"
    }
}
