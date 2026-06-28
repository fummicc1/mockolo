import XCTest

/// Tests for declarations declared inside *top-level* `#if`/`#elseif`/`#else` blocks. These guard
/// the regression where such declarations were skipped (treated as import-only), and verify the
/// generated mocks are re-wrapped in the original directives.
class ConditionalCompilationTests: MockoloTestCase {

    // (a) Regression core: a protocol inside `#if DEBUG` must produce a mock wrapped in `#if DEBUG`.
    func testTopLevelIfProtocolGeneratesWrappedMock() {
        verify(srcContent: topLevelIfProtocol,
               dstContent: topLevelIfProtocolMock)
    }

    // (b) `#if`/`#elseif`/`#else` each declaring a protocol → one block, each branch its own mock.
    func testTopLevelIfElseIfElseProtocols() {
        verify(srcContent: ifElseIfElseProtocols,
               dstContent: ifElseIfElseProtocolsMock)
    }

    // (c) Imports + a protocol mixed in one `#if`: both the import and the mock stay guarded.
    func testTopLevelIfImportAndProtocol() {
        verify(srcContent: ifImportAndProtocol,
               dstContent: ifImportAndProtocolMock)
    }

    // (d) Nested top-level `#if` preserves both directive levels around the mock.
    func testNestedTopLevelIf() {
        verify(srcContent: nestedTopLevelIf,
               dstContent: nestedTopLevelIfMock)
    }

    // (f) A class inside a top-level `#if` generates all members, including a member-level `#if`.
    func testClassMembersInsideTopLevelIf() {
        verify(srcContent: classInTopLevelIf,
               dstContent: classInTopLevelIfMock,
               declType: .all)
    }
}
