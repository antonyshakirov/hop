import Foundation

public typealias AgentVerbHandler = @Sendable (AgentVerb, AgentArguments) async throws -> AgentResult

/// The concurrency boundary that owns the invocable agent verb surface.
public actor AgentVerbRegistry {
    private struct Registration: Sendable {
        let verb: AgentVerb
        let handler: AgentVerbHandler?
    }

    private var registrations: [String: Registration] = [:]
    private var registrationOrder: [String] = []

    public init() {}

    public func register(_ verb: AgentVerb) throws {
        try store(verb, handler: nil)
    }

    public func register(_ verb: AgentVerb, handler: @escaping AgentVerbHandler) throws {
        try store(verb, handler: handler)
    }

    public func list() -> [AgentVerb] {
        registrationOrder.compactMap { registrations[$0]?.verb }
    }

    public func verb(_ name: String) -> AgentVerb? {
        registrations[name]?.verb
    }

    public func dispatch(_ invocation: AgentVerbInvocation) async throws -> AgentVerbResult {
        guard let registration = registrations[invocation.name] else { throw ToolError.unknownVerb(invocation.name) }
        guard let handler = registration.handler else { throw ToolError.verbUnavailable(invocation.name) }
        try registration.verb.validateInput(invocation.input)
        return try await handler(registration.verb, invocation.input)
    }

    public func dispatch(name: String, input: [String: AgentValue] = [:]) async throws -> AgentVerbResult {
        try await dispatch(AgentVerbInvocation(name: name, input: input))
    }

    private func store(_ verb: AgentVerb, handler: AgentVerbHandler?) throws {
        guard verb.name.range(of: "^[a-z0-9]+([._-][a-z0-9]+)*$", options: .regularExpression) != nil else {
            throw ToolError.invalidVerb("name")
        }
        guard !verb.effect.isEmpty else { throw ToolError.invalidVerb("effect") }
        guard case .object = verb.inputSchema else { throw ToolError.invalidVerb("inputSchema must be an object") }
        guard registrations[verb.name] == nil else { throw ToolError.duplicateVerb(verb.name) }
        registrations[verb.name] = Registration(verb: verb, handler: handler)
        registrationOrder.append(verb.name)
    }
}
