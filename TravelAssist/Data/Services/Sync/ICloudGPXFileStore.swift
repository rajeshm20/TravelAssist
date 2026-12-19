import Foundation

struct ICloudGPXFileStore {
    enum StoreError: Error {
        case iCloudUnavailable
        case fileNotFound
        case failedToDownload
        case failedToUpload
        case failedToRead
    }

    private let localStore = GPXLocalFileStore()

    func isICloudAvailable() -> Bool {
        FileManager.default.url(forUbiquityContainerIdentifier: nil) != nil
    }

    func localHistoryDirectory() throws -> URL {
        try localStore.localHistoryDirectory()
    }

    func localGPXURL(fileName: String) throws -> URL {
        try localStore.localGPXURL(fileName: fileName)
    }

    func localGPXURLIfExists(fileName: String) -> URL? {
        localStore.localGPXURLIfExists(fileName: fileName)
    }

    func iCloudGPXDirectory() throws -> URL {
        guard let container = FileManager.default.url(forUbiquityContainerIdentifier: nil) else {
            throw StoreError.iCloudUnavailable
        }
        let directory = container
            .appendingPathComponent("Documents", isDirectory: true)
            .appendingPathComponent("TravelAssist", isDirectory: true)
            .appendingPathComponent("GPX", isDirectory: true)
        if !FileManager.default.fileExists(atPath: directory.path) {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        return directory
    }

    func iCloudGPXURL(fileName: String) throws -> URL {
        let safeFileName = try GPXLocalFileStore.validateFileName(fileName)
        return try iCloudGPXDirectory().appendingPathComponent(safeFileName, isDirectory: false)
    }

    func pushLocalFileToICloud(localFileURL: URL, fileName: String) throws {
        let iCloudURL = try iCloudGPXURL(fileName: fileName)

        let coordinator = NSFileCoordinator(filePresenter: nil)
        var coordError: NSError?
        var operationError: Error?
        coordinator.coordinate(writingItemAt: iCloudURL, options: .forReplacing, error: &coordError) { destination in
            do {
                let data = try Data(contentsOf: localFileURL)
                try data.write(to: destination, options: [.atomic])
            } catch {
                operationError = error
            }
        }
        if coordError != nil || operationError != nil {
            throw StoreError.failedToUpload
        }
    }

    func pullICloudFileToLocalIfNeeded(fileName: String) throws -> URL {
        if let existing = localGPXURLIfExists(fileName: fileName) {
            return existing
        }

        let iCloudURL = try iCloudGPXURL(fileName: fileName)
        guard FileManager.default.fileExists(atPath: iCloudURL.path) else {
            throw StoreError.fileNotFound
        }

        try ensureDownloaded(iCloudURL)

        let localURL = try localGPXURL(fileName: fileName)
        let coordinator = NSFileCoordinator(filePresenter: nil)
        var coordError: NSError?
        var operationError: Error?
        coordinator.coordinate(readingItemAt: iCloudURL, options: [], writingItemAt: localURL, options: .forReplacing, error: &coordError) { source, destination in
            do {
                let data = try Data(contentsOf: source)
                try data.write(to: destination, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            } catch {
                operationError = error
            }
        }

        if coordError != nil || operationError != nil {
            throw StoreError.failedToRead
        }

        if let existing = localGPXURLIfExists(fileName: fileName) {
            return existing
        }
        throw StoreError.failedToDownload
    }

    private func ensureDownloaded(_ url: URL) throws {
        let values = try url.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey])
        if let status = values.ubiquitousItemDownloadingStatus,
           status == .current || status == .downloaded {
            return
        }

        try FileManager.default.startDownloadingUbiquitousItem(at: url)

        let deadline = Date().addingTimeInterval(15)
        while Date() < deadline {
            let polled = try? url.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey])
            if let status = polled?.ubiquitousItemDownloadingStatus,
               status == .current || status == .downloaded {
                return
            }
            Thread.sleep(forTimeInterval: 0.35)
        }

        throw StoreError.failedToDownload
    }
}
