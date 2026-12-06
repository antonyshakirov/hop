import Foundation
import HopToolRuntime

/// The XPC listener. Only a signed parent app may talk to the sidecar.
final class RuntimeListener: NSObject, NSXPCListenerDelegate {
    let service = ToolRuntimeService()

    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection connection: NSXPCConnection) -> Bool {
        guard let parent = Bundle.main.object(forInfoDictionaryKey: "HopToolParentIdentifier") as? String,
              let team = Bundle.main.object(forInfoDictionaryKey: "HopToolSigningTeam") as? String else { return false }
        connection.setCodeSigningRequirement("identifier \"\(parent)\" and anchor apple generic and certificate leaf[subject.OU] = \"\(team)\"")
        connection.exportedInterface = NSXPCInterface(with: ToolRuntimeXPC.self)
        connection.exportedObject = service
        connection.resume()
        return true
    }
}

let delegate = RuntimeListener()
let listener = NSXPCListener.service()
listener.delegate = delegate
listener.resume()
dispatchMain()
