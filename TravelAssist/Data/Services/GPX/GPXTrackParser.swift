import CoreLocation
import Foundation

struct GPXTrack {
    let coordinates: [CLLocationCoordinate2D]
}

enum GPXTrackParser {
    private static let maximumInputBytes = 25 * 1024 * 1024
    private static let maximumCoordinateCount = 250_000

    static func parse(data: Data) -> GPXTrack {
        guard data.count <= maximumInputBytes else {
            return GPXTrack(coordinates: [])
        }

        let parser = XMLParser(data: data)
        let delegate = GPXXMLDelegate(maximumCoordinateCount: maximumCoordinateCount)
        parser.delegate = delegate
        guard parser.parse() else {
            return GPXTrack(coordinates: [])
        }
        return GPXTrack(coordinates: delegate.coordinates)
    }
}

private final class GPXXMLDelegate: NSObject, XMLParserDelegate {
    private let maximumCoordinateCount: Int
    var coordinates: [CLLocationCoordinate2D] = []

    init(maximumCoordinateCount: Int) {
        self.maximumCoordinateCount = maximumCoordinateCount
        super.init()
    }

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        // Track points (trkpt) or route points (rtept)
        guard elementName == "trkpt" || elementName == "rtept" else { return }
        guard let latString = attributeDict["lat"],
              let lonString = attributeDict["lon"],
              let lat = Double(latString),
              let lon = Double(lonString),
              lat.isFinite,
              lon.isFinite,
              (-90.0...90.0).contains(lat),
              (-180.0...180.0).contains(lon),
              coordinates.count < maximumCoordinateCount else {
            return
        }
        coordinates.append(CLLocationCoordinate2D(latitude: lat, longitude: lon))
    }
}

