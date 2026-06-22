import Cocoa
import WebKit

class DraggablePanel: NSPanel {
    var isUnlockedForMove = false
    
    override func sendEvent(_ event: NSEvent) {
        if isUnlockedForMove && event.type == .leftMouseDown {
            self.performDrag(with: event)
            return
        }
        super.sendEvent(event)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate, WKScriptMessageHandler {
    var window: DraggablePanel!
    var webView: WKWebView!
    var statusItem: NSStatusItem!
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        let contentRect = NSRect(x: 0, y: 0, width: 320, height: 480)
        window = DraggablePanel(contentRect: contentRect,
                         styleMask: [.borderless, .nonactivatingPanel],
                         backing: .buffered, defer: false)
        
        // Pin to Desktop layer
        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)))
        
        window.isMovableByWindowBackground = true
        window.hasShadow = true
        window.backgroundColor = .clear
        window.isOpaque = false
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        
        // Check if we have a saved position; if not, pin to Top Left
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "NSWindow Frame PwdGenWidgetPosition") == nil {
            if let screen = NSScreen.main?.visibleFrame {
                let x = screen.minX + 20
                let y = screen.maxY - contentRect.height - 20
                window.setFrameOrigin(NSPoint(x: x, y: y))
            }
        }
        window.setFrameAutosaveName("PwdGenWidgetPosition")
        
        let config = WKWebViewConfiguration()
        config.userContentController.add(self, name: "widgetAction")
        
        webView = WKWebView(frame: contentRect, configuration: config)
        webView.setValue(false, forKey: "drawsBackground")
        window.contentView = webView
        
        if let indexPath = Bundle.main.path(forResource: "index", ofType: "html") {
            let url = URL(fileURLWithPath: indexPath)
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        
        window.makeKeyAndOrderFront(nil)
        
        setupMenuBar()
    }
    
    func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "lock.shield", accessibilityDescription: "Password Generator")
        }
        
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Show/Hide Widget", action: #selector(toggleWidget), keyEquivalent: "w"))
        menu.addItem(NSMenuItem(title: "Force Refresh", action: #selector(forceRefresh), keyEquivalent: "r"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Unlock Position to Move", action: #selector(toggleMoveLock), keyEquivalent: "m"))
        menu.addItem(NSMenuItem(title: "Snap to Top Left", action: #selector(snapToTopLeft), keyEquivalent: "t"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        
        statusItem.menu = menu
    }
    
    @objc func toggleMoveLock(_ sender: NSMenuItem) {
        window.isUnlockedForMove.toggle()
        if window.isUnlockedForMove {
            window.level = .floating
            window.backgroundColor = NSColor.black.withAlphaComponent(0.2) // Visual hint
            sender.title = "Lock Position"
        } else {
            window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)))
            window.backgroundColor = .clear
            sender.title = "Unlock Position to Move"
        }
    }

    @objc func snapToTopLeft() {
        if let screen = window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame {
            let x = screen.minX + 20
            let y = screen.maxY - window.frame.height - 20
            window.setFrameOrigin(NSPoint(x: x, y: y))
        }
    }
    
    @objc func toggleWidget() {
        if window.isVisible {
            window.orderOut(nil)
        } else {
            window.makeKeyAndOrderFront(nil)
        }
    }
    
    @objc func forceRefresh() {
        webView.evaluateJavaScript("generatePasswords();")
    }
    
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "widgetAction", let body = message.body as? String {
            if body == "close" {
                window.orderOut(nil)
            }
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
