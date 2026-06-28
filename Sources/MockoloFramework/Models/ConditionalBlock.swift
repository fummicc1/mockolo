//
//  Copyright (c) 2018. Uber Technologies
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//  http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//

/// One generic conditional-compilation structure (`#if`/`#elseif`/`#else`), specialized by leaf
/// type. Member-level (`IfMacroModel`), import-level, and top-level `#if` handling all reuse this
/// so the clause/branch shape — and directive emission — live in exactly one place.
struct ConditionalBlock<Leaf> {
    /// A single `#if` / `#elseif` / `#else` clause and the leaves declared under it.
    struct Clause {
        var type: IfClauseType
        var elements: [Leaf]
    }

    let clauses: [Clause]
    let offset: Int64
}

extension IfClauseType {
    /// The directive line (`#if`/`#elseif`/`#else`) for this clause at the given indent level.
    /// Centralizes what used to be duplicated switches in `IfMacroTemplate` and `ImportsHandler`.
    func directiveLine(indent: Int) -> String {
        switch self {
        case .if(let condition):
            return "\(indent.tab)#if \(condition)"
        case .elseif(let condition):
            return "\(indent.tab)#elseif \(condition)"
        case .else:
            return "\(indent.tab)#else"
        }
    }

    /// The closing `#endif` line at the given indent level.
    static func endIfLine(indent: Int) -> String {
        "\(indent.tab)#endif"
    }
}
