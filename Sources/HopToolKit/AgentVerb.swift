import Foundation

/// A JSON-compatible value used for agent verb input and output.
public enum AgentValue: Codable, Equatable, Sendable {
    case null
    case bool(Bool)
    case number(Double)
    case string(String)
    case array([AgentValue])
    case object([String: AgentValue])

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() { self = .null }
        else if let value = try? container.decode(Bool.self) { self = .bool(value) }
        else if let value = try? container.decode(Double.self), value.isFinite { self = .number(value) }
        else if let value = try? container.decode(String.self) { self = .string(value) }
        else if let value = try? container.decode([AgentValue].self) { self = .array(value) }
        else { self = .object(try container.decode([String: AgentValue].self)) }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .null: try container.encodeNil()
        case .bool(let value): try container.encode(value)
        case .number(let value): try container.encode(value)
        case .string(let value): try container.encode(value)
        case .array(let value): try container.encode(value)
        case .object(let value): try container.encode(value)
        }
    }
}

extension AgentValue {
    public var string: String? { if case .string(let value) = self { return value }; return nil }
    public var number: Double? { if case .number(let value) = self { return value }; return nil }
    public var bool: Bool? { if case .bool(let value) = self { return value }; return nil }
    public var array: [AgentValue]? { if case .array(let value) = self { return value }; return nil }
    public var object: [String: AgentValue]? { if case .object(let value) = self { return value }; return nil }
    public var isNull: Bool { if case .null = self { return true }; return false }
}

/// The scalar and collection constraints an agent input schema can express.
public struct AgentSchemaConstraints: Codable, Equatable, Sendable {
    public var enumValues: [AgentValue]
    public var minimum: Double?
    public var maximum: Double?
    public var minLength: Int?
    public var maxLength: Int?
    public var minItems: Int?
    public var maxItems: Int?
    public var pattern: String?

    public init(enumValues: [AgentValue] = [], minimum: Double? = nil, maximum: Double? = nil,
                minLength: Int? = nil, maxLength: Int? = nil, minItems: Int? = nil,
                maxItems: Int? = nil, pattern: String? = nil) {
        self.enumValues = enumValues
        self.minimum = minimum
        self.maximum = maximum
        self.minLength = minLength
        self.maxLength = maxLength
        self.minItems = minItems
        self.maxItems = maxItems
        self.pattern = pattern
    }
}

/// A typed JSON-Schema-like description of one agent verb input value.
public indirect enum AgentSchema: Equatable, Sendable {
    case object(properties: [String: AgentSchema], required: [String], additionalProperties: Bool)
    case array(items: AgentSchema, constraints: AgentSchemaConstraints)
    case string(AgentSchemaConstraints)
    case integer(AgentSchemaConstraints)
    case number(AgentSchemaConstraints)
    case boolean

    public static func objectSchema(properties: [String: AgentSchema] = [:], required: [String] = [],
                                    additionalProperties: Bool = true) -> AgentSchema {
        .object(properties: properties, required: required, additionalProperties: additionalProperties)
    }

    public func validationError(for value: AgentValue, path: String = "$") -> String? {
        switch self {
        case .object(let properties, let required, let additionalProperties):
            guard case .object(let object) = value else { return "\(path): expected object" }
            for key in required where object[key] == nil { return "\(path).\(key): required" }
            if !additionalProperties, let key = object.keys.sorted().first(where: { properties[$0] == nil }) {
                return "\(path).\(key): additional property"
            }
            for key in object.keys.sorted() {
                if let schema = properties[key], let item = object[key], let error = schema.validationError(for: item, path: "\(path).\(key)") {
                    return error
                }
            }
            return nil
        case .array(let items, let constraints):
            guard case .array(let array) = value else { return "\(path): expected array" }
            if let minItems = constraints.minItems, array.count < minItems { return "\(path): fewer than \(minItems) items" }
            if let maxItems = constraints.maxItems, array.count > maxItems { return "\(path): more than \(maxItems) items" }
            for (index, item) in array.enumerated() {
                if let error = items.validationError(for: item, path: "\(path)[\(index)]") { return error }
            }
            return nil
        case .string(let constraints):
            guard case .string(let string) = value else { return "\(path): expected string" }
            if let minLength = constraints.minLength, string.count < minLength { return "\(path): shorter than \(minLength)" }
            if let maxLength = constraints.maxLength, string.count > maxLength { return "\(path): longer than \(maxLength)" }
            if let pattern = constraints.pattern, string.range(of: pattern, options: .regularExpression) == nil {
                return "\(path): pattern mismatch"
            }
            return enumError(constraints: constraints, value: value, path: path)
        case .integer(let constraints):
            guard case .number(let number) = value, number.rounded() == number else { return "\(path): expected integer" }
            return numberError(constraints: constraints, number: number, value: value, path: path)
        case .number(let constraints):
            guard case .number(let number) = value else { return "\(path): expected number" }
            return numberError(constraints: constraints, number: number, value: value, path: path)
        case .boolean:
            guard case .bool = value else { return "\(path): expected boolean" }
            return nil
        }
    }

    private func numberError(constraints: AgentSchemaConstraints, number: Double, value: AgentValue, path: String) -> String? {
        if let minimum = constraints.minimum, number < minimum { return "\(path): below \(minimum)" }
        if let maximum = constraints.maximum, number > maximum { return "\(path): above \(maximum)" }
        return enumError(constraints: constraints, value: value, path: path)
    }

    private func enumError(constraints: AgentSchemaConstraints, value: AgentValue, path: String) -> String? {
        constraints.enumValues.isEmpty || constraints.enumValues.contains(value) ? nil : "\(path): outside enum"
    }
}

extension AgentSchema: Codable {
    private enum CodingKeys: String, CodingKey {
        case type
        case properties
        case required
        case additionalProperties
        case items
        case enumValues = "enum"
        case minimum
        case maximum
        case minLength
        case maxLength
        case minItems
        case maxItems
        case pattern
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)
        let constraints = try Self.decodeConstraints(from: container)
        switch type {
        case "object":
            self = .object(properties: try container.decodeIfPresent([String: AgentSchema].self, forKey: .properties) ?? [:],
                           required: try container.decodeIfPresent([String].self, forKey: .required) ?? [],
                           additionalProperties: try container.decodeIfPresent(Bool.self, forKey: .additionalProperties) ?? true)
        case "array":
            self = .array(items: try container.decode(AgentSchema.self, forKey: .items), constraints: constraints)
        case "string": self = .string(constraints)
        case "integer": self = .integer(constraints)
        case "number": self = .number(constraints)
        case "boolean": self = .boolean
        default:
            throw DecodingError.dataCorruptedError(forKey: .type, in: container, debugDescription: "unknown schema type")
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .object(let properties, let required, let additionalProperties):
            try container.encode("object", forKey: .type)
            try container.encode(properties, forKey: .properties)
            try container.encode(required, forKey: .required)
            try container.encode(additionalProperties, forKey: .additionalProperties)
        case .array(let items, let constraints):
            try container.encode("array", forKey: .type)
            try container.encode(items, forKey: .items)
            try encode(constraints, into: &container)
        case .string(let constraints):
            try container.encode("string", forKey: .type)
            try encode(constraints, into: &container)
        case .integer(let constraints):
            try container.encode("integer", forKey: .type)
            try encode(constraints, into: &container)
        case .number(let constraints):
            try container.encode("number", forKey: .type)
            try encode(constraints, into: &container)
        case .boolean:
            try container.encode("boolean", forKey: .type)
        }
    }

    private static func decodeConstraints(from container: KeyedDecodingContainer<CodingKeys>) throws -> AgentSchemaConstraints {
        AgentSchemaConstraints(
            enumValues: try container.decodeIfPresent([AgentValue].self, forKey: .enumValues) ?? [],
            minimum: try container.decodeIfPresent(Double.self, forKey: .minimum),
            maximum: try container.decodeIfPresent(Double.self, forKey: .maximum),
            minLength: try container.decodeIfPresent(Int.self, forKey: .minLength),
            maxLength: try container.decodeIfPresent(Int.self, forKey: .maxLength),
            minItems: try container.decodeIfPresent(Int.self, forKey: .minItems),
            maxItems: try container.decodeIfPresent(Int.self, forKey: .maxItems),
            pattern: try container.decodeIfPresent(String.self, forKey: .pattern)
        )
    }

    private func encode(_ constraints: AgentSchemaConstraints, into container: inout KeyedEncodingContainer<CodingKeys>) throws {
        if !constraints.enumValues.isEmpty { try container.encode(constraints.enumValues, forKey: .enumValues) }
        if let minimum = constraints.minimum { try container.encode(minimum, forKey: .minimum) }
        if let maximum = constraints.maximum { try container.encode(maximum, forKey: .maximum) }
        if let minLength = constraints.minLength { try container.encode(minLength, forKey: .minLength) }
        if let maxLength = constraints.maxLength { try container.encode(maxLength, forKey: .maxLength) }
        if let minItems = constraints.minItems { try container.encode(minItems, forKey: .minItems) }
        if let maxItems = constraints.maxItems { try container.encode(maxItems, forKey: .maxItems) }
        if let pattern = constraints.pattern { try container.encode(pattern, forKey: .pattern) }
    }
}

/// The consent strength an agent verb requires before dispatch.
public enum AgentConsentTier: String, Codable, Equatable, Hashable, Sendable, CaseIterable {
    case read
    case reversibleWrite = "reversible-write"
    case commit
    case irreversible
}

/// The typed description of one externally invocable agent action.
public struct AgentVerb: Codable, Equatable, Sendable {
    public let name: String
    public let inputSchema: AgentSchema
    public let consentTier: AgentConsentTier
    public let effect: String
    public let scope: String?

    public init(name: String, inputSchema: AgentSchema, consentTier: AgentConsentTier, effect: String, scope: String? = nil) {
        self.name = name
        self.inputSchema = inputSchema
        self.consentTier = consentTier
        self.effect = effect
        self.scope = scope
    }

    public func validateInput(_ input: [String: AgentValue]) throws {
        if let error = inputSchema.validationError(for: .object(input)) {
            throw ToolError.invalidInput(error)
        }
    }
}


/// The arguments passed to one agent verb invocation.
public typealias AgentArguments = [String: AgentValue]

/// The structured outcome of one agent verb invocation.
public typealias AgentResult = AgentVerbResult

/// One concrete invocation of an agent verb.
public struct AgentVerbInvocation: Codable, Equatable, Sendable {
    public let name: String
    public let input: [String: AgentValue]

    public init(name: String, input: [String: AgentValue] = [:]) {
        self.name = name
        self.input = input
    }
}

/// The structured outcome of an agent verb dispatch.
public struct AgentVerbResult: Codable, Equatable, Sendable {
    public enum Status: String, Codable, Equatable, Hashable, Sendable, CaseIterable {
        case applied
        case noChange = "no_change"
        case rejected
        case indeterminate
        case conflict
    }

    public let status: Status
    public let output: AgentValue?
    public let message: String?
    /// The identifiers the verb produced — written paths, new record ids, the
    /// like. The agent protocol carries the same list under the same name, so a
    /// tool's result and an app verb's result read the same way.
    public let entityIDs: [String]

    public init(status: Status, output: AgentValue? = nil, message: String? = nil, entityIDs: [String] = []) {
        self.status = status
        self.output = output
        self.message = message
        self.entityIDs = entityIDs
    }
}
