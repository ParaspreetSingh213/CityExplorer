import Foundation
import MapKit

@MainActor
class MapService {

    func searchPlaces(
        query: String,
        city: City
    ) async throws -> [Place] {

        let request = MKLocalSearch.Request()

        request.naturalLanguageQuery = query
        request.region = city.region
        request.resultTypes = [.pointOfInterest, .address]

        let search = MKLocalSearch(request: request)

        let response = try await search.start()

        var places: [Place] = []

        let region = city.region

        for item in response.mapItems {

            let coordinate = item.location.coordinate

            let latitudeDifference = abs(
                coordinate.latitude - region.center.latitude
            )

            let longitudeDifference = abs(
                coordinate.longitude - region.center.longitude
            )

            if latitudeDifference <= region.span.latitudeDelta / 2 &&
                longitudeDifference <= region.span.longitudeDelta / 2 {

                places.append(
                    Place(mapItem: item)
                )
            }
        }

        return places
    }

    func calculateRoute(
        from city: City,
        to place: Place
    ) async throws -> MKRoute {

        let request = MKDirections.Request()

        let location = CLLocation(
            latitude: city.latitude,
            longitude: city.longitude
        )

        let startingPoint = MKMapItem(
            location: location,
            address: nil
        )

        startingPoint.name = city.name

        request.source = startingPoint
        request.destination = place.mapItem
        request.transportType = .automobile
        request.requestsAlternateRoutes = false

        let directions = MKDirections(request: request)

        let response = try await directions.calculate()

        guard let route = response.routes.first else {

            throw NSError(
                domain: "MapService",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "No driving route is available."
                ]
            )
        }

        return route
    }
}
