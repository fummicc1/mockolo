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

/// Represents the type of a clause in an #if/#elseif/#else block
enum IfClauseType {
    case `if`(_ condition: String)
    case elseif(_ condition: String)
    case `else`

    var condition: String? {
        switch self {
        case .if(let condition), .elseif(let condition):
            return condition
        case .else:
            return nil
        }
    }
}

final class IfMacroModel: Model {
    /// A member-level conditional-compilation clause: `(overloadingResolvedName, Model)` leaves.
    typealias Clause = ConditionalBlock<(String, Model)>.Clause

    let block: ConditionalBlock<(String, Model)>

    var clauses: [Clause] { block.clauses }
    var offset: Int64 { block.offset }

    var modelType: ModelType {
        .macro
    }

    var name: String {
        block.clauses.first?.type.condition ?? ""
    }

    var fullName: String {
        block.clauses.flatMap(\.elements).map { $0.0 }.joined(separator: "_")
    }

    init(block: ConditionalBlock<(String, Model)>) {
        self.block = block
    }

    /// Creates an IfMacroModel with multiple clauses
    convenience init(clauses: [Clause], offset: Int64) {
        self.init(block: ConditionalBlock(clauses: clauses, offset: offset))
    }

    /// Initializer for simple #if blocks
    convenience init(name: String,
                     offset: Int64,
                     entities: [(String, Model)]) {
        self.init(clauses: [Clause(type: .if(name), elements: entities)], offset: offset)
    }

    func render(
        context: RenderContext,
        arguments: GenerationArguments
    ) -> String? {
        applyMacroTemplate(
            context: context,
            arguments: arguments
        )
    }
}
