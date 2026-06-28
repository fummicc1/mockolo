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

/// A leaf of a top-level `#if` block. Unlike member-level (`Model`) or import-only
/// (`ImportContent`) blocks, a top-level clause can mix imports and declarations, so its leaf is a
/// small union that preserves source order within the clause.
indirect enum TopLevelConditionalLeaf {
    case `import`(Import)
    case entity(Entity)
    case nested(ConditionalBlock<TopLevelConditionalLeaf>)
}

extension ConditionalBlock where Leaf == TopLevelConditionalLeaf {
    /// Whether any clause (recursively) declares a mockable entity.
    var containsEntities: Bool {
        clauses.contains { clause in
            clause.elements.contains { leaf in
                switch leaf {
                case .entity:
                    return true
                case .nested(let nested):
                    return nested.containsEntities
                case .import:
                    return false
                }
            }
        }
    }

    /// All entity offsets declared in this block, so flat rendering can skip the entities that are
    /// rendered (wrapped in their `#if` directives) by `renderConditionalBlocks`.
    func entityOffsets() -> [Int64] {
        clauses.flatMap { clause in
            clause.elements.flatMap { leaf -> [Int64] in
                switch leaf {
                case .entity(let entity):
                    return [entity.entityNode.offset]
                case .nested(let nested):
                    return nested.entityOffsets()
                case .import:
                    return []
                }
            }
        }
    }

    /// Lowers to the import pipeline, preserving the `#if`/`#elseif`/`#else` structure so
    /// conditional imports keep their directives. Returns nil when no clause carries an import, so a
    /// declaration-only block never emits a stray empty import block.
    func loweredToImports() -> ConditionalBlock<ImportContent>? {
        var hasImport = false
        let importClauses = clauses.map { clause -> ConditionalBlock<ImportContent>.Clause in
            var contents: [ImportContent] = []
            for leaf in clause.elements {
                switch leaf {
                case .import(let imp):
                    contents.append(.simple(imp))
                    hasImport = true
                case .nested(let nested):
                    if let lowered = nested.loweredToImports() {
                        contents.append(.conditional(lowered))
                        hasImport = true
                    }
                case .entity:
                    break
                }
            }
            return ConditionalBlock<ImportContent>.Clause(type: clause.type, elements: contents)
        }
        return hasImport ? ConditionalBlock<ImportContent>(clauses: importClauses, offset: offset) : nil
    }
}
