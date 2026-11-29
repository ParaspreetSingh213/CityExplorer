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

    func changeCity() {
        cameraPosition = .region(selectedCity.region)
    }
}
