import Foundation
import MapKit

struct Place: Identifiable {

    let id = UUID()
    let mapItem: MKMapItem

    var name: String {
        mapItem.name ?? "Unknown Place"
    }

    var address: String {
        mapItem.address?.fullAddress ?? "Address unavailable"
    }

    var coordinate: CLLocationCoordinate2D {
        mapItem.location.coordinate
    }

    var latitude: Double {
        coordinate.latitude
    }

    var longitude: Double {
        coordinate.longitude
    }
}
