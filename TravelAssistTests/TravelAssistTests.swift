//
//  TravelAssistTests.swift
//  TravelAssistTests
//
//  Created by Rajesh Mani on 08/03/26.
//

import Testing
@testable import TravelAssist

struct TravelAssistTests {

    @Test func example() async throws {
        // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    }

    @Test func gpxFileNamesAreRestrictedToLeafNames() throws {
        #expect(try GPXLocalFileStore.validateFileName("trip-01.gpx") == "trip-01.gpx")
        #expect(throws: GPXLocalFileStore.StoreError.self) {
            try GPXLocalFileStore.validateFileName("../../private.txt")
        }
        #expect(throws: GPXLocalFileStore.StoreError.self) {
            try GPXLocalFileStore.validateFileName("nested/trip.gpx")
        }
    }

    @Test func unknownGpxCryptoEnvelopeFailsClosed() throws {
        #expect(throws: GPXFileCrypto.CryptoError.self) {
            try GPXFileCrypto.decryptIfNeeded(Data([0x7F, 0x00, 0x01]))
        }
    }

    @Test func legacyJsonCanBeReadForMigrationButUnknownDataFails() throws {
        let legacy = Data(" {\"schemaVersion\":1} ".utf8)
        #expect(try GPXFileCrypto.decryptLegacyJSONIfNeeded(legacy) == legacy)
        #expect(throws: GPXFileCrypto.CryptoError.self) {
            try GPXFileCrypto.decryptLegacyJSONIfNeeded(Data([0x7F, 0x00, 0x01]))
        }
    }

    @Test func gpxParserRejectsInvalidCoordinatesAndMalformedXml() {
        let invalidCoordinate = Data("<gpx><trk><trkseg><trkpt lat=\"91\" lon=\"181\"/></trkseg></trk></gpx>".utf8)
        #expect(GPXTrackParser.parse(data: invalidCoordinate).coordinates.isEmpty)

        let malformed = Data("<gpx><trk><trkseg>".utf8)
        #expect(GPXTrackParser.parse(data: malformed).coordinates.isEmpty)
    }

    @Test func syncPayloadVersionsAreExplicit() {
        #expect(ICloudHistorySyncPayload.currentSchemaVersion == 1)
        #expect(ICloudJourneyPlanSyncPayload.currentSchemaVersion == 2)
    }

}
