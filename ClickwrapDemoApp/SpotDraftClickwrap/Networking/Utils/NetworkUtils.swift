
import Foundation
import Network
import UIKit

/// Utility object for checking network connectivity status.
///
/// This object provides a simple way to determine if the device has an active internet connection.
internal class NetworkUtils {

    /// Checks if the device currently has an active internet connection.
    ///
    /// - Returns: `true` if network is available, `false` otherwise.
    public static func isNetworkAvailable() -> Bool {
        let monitor = NWPathMonitor()
        let semaphore = DispatchSemaphore(value: 0)
        var isConnected = false

        monitor.pathUpdateHandler = { path in
            if path.status == .satisfied {
                isConnected = true
            } else {
                isConnected = false
            }
            semaphore.signal()
        }

        monitor.start(queue: DispatchQueue.global())
        semaphore.wait()
        monitor.cancel()
        return isConnected
    }
}
