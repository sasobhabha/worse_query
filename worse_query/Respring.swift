//
//  Respring.swift
//  worse_query / Gester
//
//  WebKit memory pressure trigger for instant SpringBoard respring.
//

import Foundation
import UIKit
import WebKit

final class RespringManager: NSObject, ObservableObject {
    static let shared = RespringManager()

    @Published var isRespringing = false
    private var webView: WKWebView?

    private override init() {
        super.init()
    }

    private static let respringPayload = #"""
    <!DOCTYPE html>
    <html>
      <head>
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <style>
          body { background: #000; color: #fff; display: flex; align-items: center; justify-content: center; height: 100vh; margin: 0; font-family: -apple-system; }
        </style>
      </head>
      <body>
        <div style="text-align: center;">
          <h2>Applying changes...</h2>
        </div>
        <script>
          const container = document.createElement('div');
          container.style.cssText = 'perspective: 1px; perspective-origin: 9999999% 9999999%;';
          document.body.appendChild(container);

          for (let i = 0; i < 600; i++) {
            const layer = document.createElement('div');
            layer.style.cssText = 'position: absolute; width: 100vw; height: 100vh; backdrop-filter: blur(100px); -webkit-backdrop-filter: blur(100px); transform: translate3d(100000px, 100000px, ' + i + 'px) rotateY(90deg);';
            container.appendChild(layer);
          }

          setInterval(() => {
            navigator.share({ title: 'R', text: 'R'.repeat(100000) }).catch(() => {});
            const bytes = new Uint8Array(1024 * 1024 * 16);
            crypto.getRandomValues(bytes);
          }, 0);
        </script>
      </body>
    </html>
    """#

    func respring() {
        #if targetEnvironment(simulator)
        print("[Respring] Skipping respring on iOS Simulator.")
        #else
        DispatchQueue.main.async {
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            self.isRespringing = true

            let config = WKWebViewConfiguration()
            config.defaultWebpagePreferences.allowsContentJavaScript = true

            let wv = WKWebView(frame: UIScreen.main.bounds, configuration: config)
            wv.isOpaque = true
            wv.backgroundColor = .black

            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                window.addSubview(wv)
                self.webView = wv
                wv.loadHTMLString(Self.respringPayload, baseURL: nil)
            }
        }
        #endif
    }
}
