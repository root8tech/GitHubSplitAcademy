import AVFoundation
import SwiftUI
import WebKit

private enum SplitAcademyAddresses {
    static let home = URL(string: "https://splitacademy.root8tech.com/")!
    static let registration = URL(string: "https://splitacademy.root8tech.com/wp-login.php")!
    static let scannedHost = "splitacademy.root8tech.com"

    static func approvedScannedURL(from rawValue: String) -> URL? {
        let value = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard
            let components = URLComponents(string: value),
            components.scheme?.lowercased() == "https",
            components.host?.lowercased() == scannedHost,
            components.user == nil,
            components.password == nil,
            (components.port == nil || components.port == 443),
            let url = components.url
        else {
            return nil
        }
        return url
    }
}

struct ContentView: View {
    private let academyColor = Color(red: 172.0 / 255.0, green: 145.0 / 255.0, blue: 206.0 / 255.0)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            TabView {
                SplitAcademyWebView(url: SplitAcademyAddresses.home)
                    .tabItem {
                        Image(systemName: "house")
                        Text("Desk")
                    }

                SplitAcademyWebView(url: SplitAcademyAddresses.registration)
                    .tabItem {
                        Image(systemName: "person.crop.circle")
                        Text("Register")
                    }

                QRScannerView()
                    .tabItem {
                        Image(systemName: "qrcode.viewfinder")
                        Text("Evaluation")
                    }
            }
            .accentColor(academyColor)
        }
    }
}

private struct SplitAcademyWebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        WKWebView()
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard webView.url != url else { return }
        webView.load(URLRequest(url: url))
    }
}

private struct QRScannerView: View {
    @State private var isPresentingCameraView = false
    @State private var scannedText: String?
    @State private var cameraError: String?

    var body: some View {
        Group {
            if let scannedText = scannedText {
                if let url = SplitAcademyAddresses.approvedScannedURL(from: scannedText) {
                    VStack(spacing: 0) {
                        HStack {
                            Text("Split Academy QR link")
                                .font(.headline)
                            Spacer()
                            Button("Scan again", action: startScan)
                        }
                        .padding()
                        .background(Color(.systemBackground))

                        SplitAcademyWebView(url: url)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "qrcode")
                            .font(.system(size: 40))
                            .foregroundColor(.accentColor)
                        Text("QR code scanned")
                            .font(.title2.weight(.semibold))
                        Text("This code is not a secure Split Academy link, so it was not opened.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                        Text(scannedText)
                            .font(.system(.footnote, design: .monospaced))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        Button("Scan again", action: startScan)
                            .buttonStyle(.borderedProminent)
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemBackground))
                }
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 44))
                        .foregroundColor(.accentColor)
                    Text("Scan an evaluation QR code")
                        .font(.title2.weight(.semibold))
                    Text("The camera opens only after you tap Scan. Secure Split Academy links open in the app; other QR contents are shown as text.")
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                    if let cameraError = cameraError {
                        Text(cameraError)
                            .font(.footnote)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                    }
                    Button("Scan QR code", action: startScan)
                        .buttonStyle(.borderedProminent)
                }
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemBackground))
            }
        }
        .sheet(isPresented: $isPresentingCameraView) {
            ZStack(alignment: .topTrailing) {
                ScannerView(scannedText: $scannedText, errorMessage: $cameraError)
                Button {
                    isPresentingCameraView = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.white)
                        .padding(20)
                }
                .accessibilityLabel("Close scanner")
            }
            .background(Color.black)
            .ignoresSafeArea()
        }
        .onChange(of: scannedText) { value in
            if value != nil {
                isPresentingCameraView = false
            }
        }
        .onChange(of: cameraError) { value in
            if value != nil {
                isPresentingCameraView = false
            }
        }
    }

    private func startScan() {
        scannedText = nil
        cameraError = nil
        isPresentingCameraView = true
    }
}

private struct ScannerView: UIViewControllerRepresentable {
    @Binding var scannedText: String?
    @Binding var errorMessage: String?

    func makeCoordinator() -> Coordinator {
        Coordinator(scannedText: $scannedText, errorMessage: $errorMessage)
    }

    func makeUIViewController(context: Context) -> ScannerViewController {
        let controller = ScannerViewController()
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: ScannerViewController, context: Context) {}

    private final class Coordinator: NSObject, ScannerViewControllerDelegate {
        @Binding private var scannedText: String?
        @Binding private var errorMessage: String?

        init(scannedText: Binding<String?>, errorMessage: Binding<String?>) {
            _scannedText = scannedText
            _errorMessage = errorMessage
        }

        func scanner(_ scanner: ScannerViewController, didScan text: String) {
            scannedText = text
        }

        func scanner(_ scanner: ScannerViewController, didFail message: String) {
            errorMessage = message
        }
    }
}

private protocol ScannerViewControllerDelegate: AnyObject {
    func scanner(_ scanner: ScannerViewController, didScan text: String)
    func scanner(_ scanner: ScannerViewController, didFail message: String)
}

private final class ScannerViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    weak var delegate: ScannerViewControllerDelegate?

    private let captureSession = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "com.rootech.splitacademy.qr-camera")
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var hasDeliveredResult = false
    private var shouldRunSession = true

    private let statusLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = .preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        view.addSubview(statusLabel)
        NSLayoutConstraint.activate([
            statusLabel.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            statusLabel.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            statusLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        requestCameraAccess()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        sessionQueue.async { [self] in
            shouldRunSession = false
            if captureSession.isRunning {
                captureSession.stopRunning()
            }
        }
    }

    private func requestCameraAccess() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureAndStartSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted {
                    self?.configureAndStartSession()
                } else {
                    self?.reportError("Camera access is required to scan QR codes. Enable it in Settings.")
                }
            }
        case .denied, .restricted:
            reportError("Camera access is off. Enable it in Settings to scan QR codes.")
        @unknown default:
            reportError("Camera access is unavailable on this device.")
        }
    }

    private func configureAndStartSession() {
        sessionQueue.async { [weak self] in
            guard let self = self, self.shouldRunSession else { return }

            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
                self.reportError("No rear camera is available on this device.")
                return
            }

            do {
                let input = try AVCaptureDeviceInput(device: device)
                let output = AVCaptureMetadataOutput()

                guard self.captureSession.canAddInput(input), self.captureSession.canAddOutput(output) else {
                    self.reportError("The camera could not be configured for QR scanning.")
                    return
                }

                self.captureSession.beginConfiguration()
                self.captureSession.addInput(input)
                self.captureSession.addOutput(output)

                guard output.availableMetadataObjectTypes.contains(.qr) else {
                    self.captureSession.removeOutput(output)
                    self.captureSession.removeInput(input)
                    self.captureSession.commitConfiguration()
                    self.reportError("QR scanning is unavailable on this device.")
                    return
                }

                output.metadataObjectTypes = [.qr]
                output.setMetadataObjectsDelegate(self, queue: .main)
                self.captureSession.commitConfiguration()

                DispatchQueue.main.async {
                    let layer = AVCaptureVideoPreviewLayer(session: self.captureSession)
                    layer.videoGravity = .resizeAspectFill
                    layer.frame = self.view.bounds
                    self.previewLayer = layer
                    self.view.layer.insertSublayer(layer, at: 0)
                }

                self.captureSession.startRunning()
            } catch {
                self.reportError("The camera could not start: " + error.localizedDescription)
            }
        }
    }

    private func reportError(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, !self.hasDeliveredResult else { return }
            self.hasDeliveredResult = true
            self.statusLabel.text = message
            self.statusLabel.isHidden = false
            self.delegate?.scanner(self, didFail: message)
        }
    }

    func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard
            !hasDeliveredResult,
            let code = metadataObjects.compactMap({ $0 as? AVMetadataMachineReadableCodeObject }).first,
            let value = code.stringValue
        else {
            return
        }

        hasDeliveredResult = true
        sessionQueue.async { [captureSession] in
            if captureSession.isRunning {
                captureSession.stopRunning()
            }
        }
        delegate?.scanner(self, didScan: value)
    }
}
