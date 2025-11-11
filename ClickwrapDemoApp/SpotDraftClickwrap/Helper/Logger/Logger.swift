import Foundation
import os.log

/// A simple, centralized logging utility for the SpotDraft Clickwrap Utility.
///
/// This object provides a consistent logging mechanism that can be enabled or disabled
/// via the `isEnabled` flag. It formats log messages with a Utility, the Utility prefix,
/// and the log level, making it easy to filter and identify Utility-specific logs.
///
/// Example Usage:
/// `Logger.log(logLevel: .info, "Message with", someVariable)`
/// `Logger.info("Informational message")`
public class Logger {

    /// Defines the severity levels for log messages.
    public enum LogLevel: String {
        /// A string representation of the log level (e.g., "DEBUG").
        case debug = "DEBUG"
        case info = "INFO"
        case warn = "WARN"
        case error = "ERROR"
    }

    /// A global flag to enable or disable logging. Set this during Utility initialization.
    /// If `false`, no log messages will be printed.
    public static var isEnabled: Bool = false

    /// Date formatter for adding timestamps to log messages.
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = UtilsConstants.LogCore.logDateFormat
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter
    }()

    /// The primary logging function.
    ///
    /// - Parameters:
    ///   - logLevel: The `LogLevel` of the message.
    ///   - items: A variadic list of items to be logged. They will be converted to strings and joined.
    public static func log(logLevel: LogLevel, _ items: Any...) {
        if !isEnabled { return }

        let message = items.map { String(describing: $0) }
                           .joined(separator: UtilsConstants.Logging.logMessageSeparator)

        let formattedMessage = String(format: UtilsConstants.Logging.logFormat,
                                      dateFormatter.string(from: Date()),
                                      UtilsConstants.Logging.utilsPrefix,
                                      logLevel.rawValue,
                                      message)

        switch logLevel {
        case .debug:
            os_log("%{public}@", log: OSLog.default, type: .debug, formattedMessage)
        case .info:
            os_log("%{public}@", log: OSLog.default, type: .info, formattedMessage)
        case .warn:
            os_log("%{public}@", log: OSLog.default, type: .default, formattedMessage)
        case .error:
            os_log("%{public}@", log: OSLog.default, type: .error, formattedMessage)
        }
    }

    /// Logs a debug message.
    /// - Parameter items: The items to log.
    public static func debug(_ items: Any...) {
        log(logLevel: .debug, items)
    }

    /// Logs an informational message.
    /// - Parameter items: The items to log.
    public static func info(_ items: Any...) {
        log(logLevel: .info, items)
    }

    /// Logs a warning message.
    /// - Parameter items: The items to log.
    public static func warn(_ items: Any...) {
        log(logLevel: .warn, items)
    }

    /// Logs an error message.
    /// - Parameter items: The items to log.
    public static func error(_ items: Any...) {
        log(logLevel: .error, items)
    }
}
