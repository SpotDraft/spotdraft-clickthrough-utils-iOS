import Foundation

/**
 An internal, singleton logger providing leveled and formatted output for debugging purposes.
 
 This utility helps in diagnosing issues during development by printing detailed information
 about the utility's lifecycle, state changes, and network activity. Logging is controlled
 by the `enableLogging` flag in the `ClickwrapConfig`.
 */
internal final class Logger {
    
    /// The shared singleton instance of the `Logger`.
    static let shared = Logger()
    
    /**
     Defines the severity levels for log messages.
     */
    enum LogLevel: String {
        /// Detailed information useful for debugging.
        case debug = "DEBUG"
        /// General information about the utility's operation.
        case info  = "INFO"
        /// Indicates an error or failure condition.
        case error = "ERROR"
    }
    
    /// A flag that globally enables or disables logging. This is set during the initialization of `SpotDraftManager`.
    var isEnabled = false
    
    private let dateFormatter: DateFormatter
    
    /// Private initializer to enforce the singleton pattern and set up the date formatter.
    private init() {
        dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm:ss.SSS"
        dateFormatter.timeZone = TimeZone.current
    }
    
    /**
     Logs a message to the console if logging is enabled.
     
     The method formats the output to include a timestamp, the utility prefix, the log level,
     and the provided message content. Error-level logs are directed to the standard error stream.
     
     - Parameters:
       - level: The `LogLevel` severity of the log message.
       - items: A variadic list of items to be logged. They will be converted to strings and joined with spaces.
     */
    func log(level: LogLevel, _ items: Any...) {
        guard isEnabled else { return }
        
        let message = items.map { "\($0)" }.joined(separator: " ")
        let logString = "[\(dateFormatter.string(from: Date()))] \(UtilsConstants.Logging.utilsPrefix) [\(level.rawValue)] \(message)"
        
        if level == .error {
            fputs(logString + "\n", stderr)
        } else {
            print(logString)
        }
    }
}
