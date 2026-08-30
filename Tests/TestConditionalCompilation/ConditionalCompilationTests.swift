import XCTest

class ConditionalCompilationTests: MockoloTestCase {

    func testTopLevelIfProtocolGeneratesWrappedMock() {
        verify(srcContent: topLevelIfProtocol,
               dstContent: topLevelIfProtocolMock)
    }

    func testTopLevelIfElseIfElseProtocols() {
        verify(srcContent: ifElseIfElseProtocols,
               dstContent: ifElseIfElseProtocolsMock)
    }

    func testTopLevelIfImportAndProtocol() {
        verify(srcContent: ifImportAndProtocol,
               dstContent: ifImportAndProtocolMock)
    }

    func testNestedTopLevelIf() {
        verify(srcContent: nestedTopLevelIf,
               dstContent: nestedTopLevelIfMock)
    }

    func testClassMembersInsideTopLevelIf() {
        verify(srcContent: classInTopLevelIf,
               dstContent: classInTopLevelIfMock,
               declType: .all)
    }
}
