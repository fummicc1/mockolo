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

/// Renders models with templates for output

func renderTemplates(entities: [ResolvedEntity],
                     arguments: GenerationArguments,
                     completion: @escaping (String, Int64) -> ()) {
    scan(entities) { (resolvedEntity, lock) in
        let mockModel = resolvedEntity.model()
        if let mockString = mockModel.render(
            context: .init(),
            arguments: arguments
        ), !mockString.isEmpty {
            lock?.lock()
            completion(mockString, mockModel.offset)
            lock?.unlock()
        }
    }
}

/// Renders mocks for entities declared inside top-level `#if` blocks, re-wrapping each in the
/// original `#if`/`#elseif`/`#else` directives so the generated file compiles under the same
/// build configurations as the source.
func renderConditionalBlocks(_ blocks: [ConditionalBlock<TopLevelConditionalLeaf>],
                             resolvedByOffset: [Int64: ResolvedEntity],
                             arguments: GenerationArguments,
                             completion: (String, Int64) -> ()) {
    for block in blocks {
        if let rendered = renderConditionalBlock(block,
                                                 resolvedByOffset: resolvedByOffset,
                                                 arguments: arguments,
                                                 indent: 0) {
            completion(rendered, block.offset)
        }
    }
}

private func renderConditionalBlock(_ block: ConditionalBlock<TopLevelConditionalLeaf>,
                                    resolvedByOffset: [Int64: ResolvedEntity],
                                    arguments: GenerationArguments,
                                    indent: Int) -> String? {
    var lines: [String] = []
    var produced = false
    for clause in block.clauses {
        // Keep every clause so #elseif/#else stay syntactically valid even when a branch is empty.
        lines.append(clause.type.directiveLine(indent: indent))
        for leaf in clause.elements {
            switch leaf {
            case .import:
                // Imports are emitted by the imports section (ImportsHandler), not here.
                break
            case .entity(let entity):
                if let resolved = resolvedByOffset[entity.entityNode.offset],
                   let mock = resolved.model().render(context: .init(), arguments: arguments),
                   !mock.isEmpty {
                    lines.append(mock)
                    produced = true
                }
            case .nested(let nested):
                if let rendered = renderConditionalBlock(nested,
                                                         resolvedByOffset: resolvedByOffset,
                                                         arguments: arguments,
                                                         indent: indent) {
                    lines.append(rendered)
                    produced = true
                }
            }
        }
    }
    // Drop a block that produced no mock (e.g. only non-annotated decls) rather than emit an empty #if.
    guard produced else { return nil }
    lines.append(IfClauseType.endIfLine(indent: indent))
    return lines.joined(separator: "\n")
}
