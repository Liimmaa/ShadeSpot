import SwiftUI
/// Provides camera access and media capture
import AVFoundation
/// Used for image manipulation and color analysis
import CoreImage


///  CameraView is a SwiftUI view that acts as a bridge to a custom UIView (UIKit) which handles camera preview and color detection. Its main purpose is to present the camera preview and detect the color at the center of the view, communicating that detected color back to SwiftUI using data bindings

///  UIViewRepresentable: Allows you to wrap a UIKit UIView for use in SwiftUI
struct CameraView: UIViewRepresentable {
    /// Communicates the detected color back to the parent SwiftUI view
    @Binding var detectedColor: ColorInfo?
    /// Used to trigger color detection from SwiftUI
    @Binding var isDetecting: Bool

    ///  Creates the camera preview view (CameraPreviewView) and assigns a delegate for communication back to SwiftUI via a Coordinator
    func makeUIView(context: Context) -> CameraPreviewView {
        let previewView = CameraPreviewView()
        previewView.delegate = context.coordinator
        return previewView
    }

    ///  Called whenever SwiftUI state changes. If isDetecting is true, tells the preview to start detection
    func updateUIView(_ uiView: CameraPreviewView, context: Context) {
        if isDetecting {
            uiView.requestColorDetection()
        }
    }

    /// Provides a coordinator (delegate) object for communication from UIKit back to SwiftUI
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    /// Bridges UIKit delegate calls back to SwiftUI
    class Coordinator: NSObject, CameraPreviewDelegate {
        let parent: CameraView
        
        init(_ parent: CameraView) {
            self.parent = parent
        }

        /// Called by the preview view when a color is detected; updates the SwiftUI state
        func didDetectColor(_ colorInfo: ColorInfo) {
            DispatchQueue.main.async {
                self.parent.detectedColor = colorInfo
                self.parent.isDetecting = false
            }
        }
    }
}

/// CameraPreviewDelegate Protocol -  Defines a delegate method for when a color is detected
protocol CameraPreviewDelegate: AnyObject {
    func didDetectColor(_ colorInfo: ColorInfo)
}

/// Custom UIView that sets up the camera, shows the preview, and handles color detection
/// delegate: To notify when color is detected.
/// captureSession, previewLayer, videoOutput: For camera access and displaying output.
/// sessionQueue: Dedicated queue for camera operations (prevents blocking the main thread).
class CameraPreviewView: UIView {
    weak var delegate: CameraPreviewDelegate?
    
    private var captureSession: AVCaptureSession!
    private var previewLayer: AVCaptureVideoPreviewLayer!
    private var videoOutput: AVCaptureVideoDataOutput!
    private let sessionQueue = DispatchQueue(label: "camera.session.queue")
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCamera()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCamera()
    }

    ///  Sets up the back camera, adds input and output, creates a preview layer, and starts the camera session on a background queue
    private func setupCamera() {
        captureSession = AVCaptureSession()
        captureSession.sessionPreset = .high
        
        guard let backCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            print("Unable to access back camera")
            return
        }
        
        do {
            let input = try AVCaptureDeviceInput(device: backCamera)
            
            if captureSession.canAddInput(input) {
                captureSession.addInput(input)
            }
            
            videoOutput = AVCaptureVideoDataOutput()
            videoOutput.setSampleBufferDelegate(self, queue: sessionQueue)
            
            if captureSession.canAddOutput(videoOutput) {
                captureSession.addOutput(videoOutput)
            }
            
            previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
            previewLayer.videoGravity = .resizeAspectFill
            layer.addSublayer(previewLayer)
            
            sessionQueue.async {
                self.captureSession.startRunning()
            }
            
        } catch {
            print("Error setting up camera: \(error)")
        }
    }

    /// Ensures the camera preview fills the view.
    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = bounds
    }
    
    func detectColorAtCenter() {
        // This will be triggered by the sample buffer delegate
    }
    
    private var shouldDetectColor = false

    /// Sets a flag so that the next video frame triggers detection
    func requestColorDetection() {
        shouldDetectColor = true
    }
}

/// AVCaptureVideoDataOutputSampleBufferDelegate - Called on each captured video frame.
/// If shouldDetectColor is true, grabs the pixel buffer, extracts a small region at the center, and computes its average color.
/// Calls the delegate (didDetectColor) with the detected color.
extension CameraPreviewView: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard shouldDetectColor else { return }
        shouldDetectColor = false
        
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let context = CIContext()
        
        let imageSize = ciImage.extent.size
        let centerPoint = CGPoint(x: imageSize.width / 2, y: imageSize.height / 2)
        
        let sampleRect = CGRect(x: centerPoint.x - 5, y: centerPoint.y - 5, width: 10, height: 10)
        
        guard let cgImage = context.createCGImage(ciImage, from: sampleRect) else { return }
        
        let uiImage = UIImage(cgImage: cgImage)
        guard let averageColor = uiImage.averageColor else { return }
        
        let colorInfo = ColorInfo(uiColor: averageColor)
        
        delegate?.didDetectColor(colorInfo)
    }
}

extension UIImage {
    /// averageColor - Computes the average color of the image using Core Image.
    var averageColor: UIColor? {
        guard let inputImage = CIImage(image: self) else { return nil }
        
        let extentVector = CIVector(x: inputImage.extent.origin.x, y: inputImage.extent.origin.y, z: inputImage.extent.size.width, w: inputImage.extent.size.height)
        
        guard let filter = CIFilter(name: "CIAreaAverage", parameters: [kCIInputImageKey: inputImage, kCIInputExtentKey: extentVector]) else { return nil }
        guard let outputImage = filter.outputImage else { return nil }
        
        var bitmap = [UInt8](repeating: 0, count: 4)
        let context = CIContext(options: [.workingColorSpace: kCFNull!])
        context.render(outputImage, toBitmap: &bitmap, rowBytes: 4, bounds: CGRect(x: 0, y: 0, width: 1, height: 1), format: .RGBA8, colorSpace: nil)
        
        return UIColor(red: CGFloat(bitmap[0]) / 255, green: CGFloat(bitmap[1]) / 255, blue: CGFloat(bitmap[2]) / 255, alpha: CGFloat(bitmap[3]) / 255)
    }
}
