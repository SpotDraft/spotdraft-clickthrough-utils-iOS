import Foundation
import Network

/**
 A singleton class that monitors the device's network path to provide system-wide reachability status.
 
 It uses Apple's `NWPathMonitor` to listen for changes in network connectivity. The `isReachable`
 property can be checked before attempting a network request to provide immediate feedback and avoid
 unnecessary timeouts. This is crucial for a robust networking layer.
 */
internal final class NetworkMonitor {
    
    /// The shared singleton instance of the `NetworkMonitor`.
    static let shared = NetworkMonitor()

    private let monitor: NWPathMonitor
    private let queue: DispatchQueue
    private let lock: NSLock

    /// A thread-safe property indicating whether the network is currently reachable.
    /// `true` if a network connection is available (e.g., Wi-Fi or Cellular); otherwise, `false`.
    private(set) var isReachable: Bool = false
    
    /// Private initializer to enforce the singleton pattern.
    private init() {
        self.monitor = NWPathMonitor()
        self.queue = DispatchQueue(label: UtilsConstants.Queues.networkMonitor, qos: .background)
        self.lock = NSLock()
    }

    /**
     Starts monitoring network path changes.
     
     This method should be called once when the utility is initialized. It begins listening
     for connectivity updates on a background queue. The `pathUpdateHandler` updates the
     `isReachable` property in a thread-safe manner.
     */
    func start() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            
            // Use a lock to ensure thread-safe writes to the isReachable property.
            self.lock.withLock {
                let isNowReachable = (path.status == .satisfied)
                if self.isReachable != isNowReachable {
                    self.isReachable = isNowReachable
                    Logger.shared.log(level: .info, "\(UtilsConstants.Logging.LogMessages.networkReachable) \(isNowReachable)")
                }
            }
        }
        monitor.start(queue: queue)
    }

    /**
     Stops monitoring network path changes.
     
     This can be called to release resources if the utility is no longer needed.
     */
    func stop() {
        monitor.cancel()
    }
}
