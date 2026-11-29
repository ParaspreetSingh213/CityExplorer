import Foundation
import MapKit

struct City: Identifiable, Hashable {
    let name: String
    let latitude: Double
    let longitude: Double

    var id: String {
        name
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )
    }

    var region: MKCoordinateRegion {
        MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(
                latitudeDelta: 0.15,
                longitudeDelta: 0.15
            )
        )
    }

    static let cities = [
        City(
            name: "Toronto",
            latitude: 43.6532,
            longitude: -79.3832
        ),
        City(
            name: "Ottawa",
            latitude: 45.4215,
            longitude: -75.6972
        ),
        City(
            name: "Montreal",
            latitude: 45.5019,
            longitude: -73.5674
        ),
        City(
            name: "Vancouver",
            latitude: 49.2827,
            longitude: -123.1207
        )
    ]
}
