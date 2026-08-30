import MockoloFramework

let topLevelIfProtocol = """
#if DEBUG
/// @mockable
public protocol DebugService {
    func fetch(id: Int) -> String
}
#endif
"""

let topLevelIfProtocolMock = """
#if DEBUG
public class DebugServiceMock: DebugService {
    public init() { }
    public private(set) var fetchCallCount = 0
    public var fetchHandler: ((Int) -> String)?
    public func fetch(id: Int) -> String {
        fetchCallCount += 1
        if let fetchHandler = fetchHandler {
            return fetchHandler(id)
        }
        return ""
    }
}
#endif
"""

let ifElseIfElseProtocols = """
#if ALPHA
/// @mockable
public protocol AService {
    func a()
}
#elseif BETA
/// @mockable
public protocol BService {
    func b()
}
#else
/// @mockable
public protocol CService {
    func c()
}
#endif
"""

let ifElseIfElseProtocolsMock = """
#if ALPHA
public class AServiceMock: AService {
    public init() { }
    public private(set) var aCallCount = 0
    public var aHandler: (() -> ())?
    public func a() {
        aCallCount += 1
        if let aHandler = aHandler {
            aHandler()
        }
    }
}
#elseif BETA
public class BServiceMock: BService {
    public init() { }
    public private(set) var bCallCount = 0
    public var bHandler: (() -> ())?
    public func b() {
        bCallCount += 1
        if let bHandler = bHandler {
            bHandler()
        }
    }
}
#else
public class CServiceMock: CService {
    public init() { }
    public private(set) var cCallCount = 0
    public var cHandler: (() -> ())?
    public func c() {
        cCallCount += 1
        if let cHandler = cHandler {
            cHandler()
        }
    }
}
#endif
"""

let ifImportAndProtocol = """
#if DEBUG
import Combine
/// @mockable
public protocol CImportService {
    func fetch()
}
#endif
"""

let ifImportAndProtocolMock = """
#if DEBUG
import Combine
#endif
#if DEBUG
public class CImportServiceMock: CImportService {
    public init() { }
    public private(set) var fetchCallCount = 0
    public var fetchHandler: (() -> ())?
    public func fetch() {
        fetchCallCount += 1
        if let fetchHandler = fetchHandler {
            fetchHandler()
        }
    }
}
#endif
"""

let nestedTopLevelIf = """
#if ALPHA
#if BETA
/// @mockable
public protocol NestedService {
    func n()
}
#endif
#endif
"""

let nestedTopLevelIfMock = """
#if ALPHA
#if BETA
public class NestedServiceMock: NestedService {
    public init() { }
    public private(set) var nCallCount = 0
    public var nHandler: (() -> ())?
    public func n() {
        nCallCount += 1
        if let nHandler = nHandler {
            nHandler()
        }
    }
}
#endif
#endif
"""

let classInTopLevelIf = """
#if DEBUG
/// @mockable
public class Repository {
    public func load(id: Int) -> String { "" }
    public var count: Int { 0 }
    #if VERBOSE
    public func verbose() -> Bool { false }
    #endif
}
#endif
"""

let classInTopLevelIfMock = """
#if DEBUG
public class RepositoryMock: Repository {
    public private(set) var loadCallCount = 0
    public var loadHandler: ((Int) -> String)?
    public override func load(id: Int) -> String {
        loadCallCount += 1
        if let loadHandler = loadHandler {
            return loadHandler(id)
        }
        return ""
    }
    public var countHandler: (() -> Int)?
    public override var count: Int {
        get {
            if let countHandler = countHandler {
                return countHandler()
            }
            return 0
        }
    }
    #if VERBOSE
    public private(set) var verboseCallCount = 0
    public var verboseHandler: (() -> Bool)?
    public override func verbose() -> Bool {
        verboseCallCount += 1
        if let verboseHandler = verboseHandler {
            return verboseHandler()
        }
        return false
    }
    #endif
}
#endif
"""
