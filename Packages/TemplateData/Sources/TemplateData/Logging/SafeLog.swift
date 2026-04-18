import Foundation
import os

public enum SafeLog {
    public static let session = Logger(subsystem: "com.physiomove.ai", category: "session")
    public static let pose = Logger(subsystem: "com.physiomove.ai", category: "pose")
    public static let analyzer = Logger(subsystem: "com.physiomove.ai", category: "analyzer")
}
