import SwiftUI
import MetalKit
import Syphon

struct MetalView: NSViewRepresentable {
    let receiverManager: ReceiverManager

    func makeCoordinator() -> Coordinator {
        Coordinator(receiverManager: receiverManager)
    }

    func makeNSView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: receiverManager.metalDevice)
        view.delegate = context.coordinator
        view.framebufferOnly = false
        view.isPaused = false
        view.enableSetNeedsDisplay = false
        view.preferredFramesPerSecond = 60
        view.colorPixelFormat = .bgra8Unorm
        view.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        context.coordinator.setup(view: view)
        return view
    }

    func updateNSView(_ nsView: MTKView, context: Context) {}

    // MARK: - Coordinator

    final class Coordinator: NSObject, MTKViewDelegate {
        private let receiverManager: ReceiverManager
        private var pipelineState: MTLRenderPipelineState?
        private var commandQueue: MTLCommandQueue?

        init(receiverManager: ReceiverManager) {
            self.receiverManager = receiverManager
        }

        func setup(view: MTKView) {
            guard let device = view.device else { return }
            commandQueue = device.makeCommandQueue()
            guard let library = device.makeDefaultLibrary(),
                  let vertFn = library.makeFunction(name: "fullscreenVertex"),
                  let fragFn = library.makeFunction(name: "textureFragment") else { return }
            let desc = MTLRenderPipelineDescriptor()
            desc.vertexFunction = vertFn
            desc.fragmentFunction = fragFn
            desc.colorAttachments[0].pixelFormat = view.colorPixelFormat
            pipelineState = try? device.makeRenderPipelineState(descriptor: desc)
        }

        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

        func draw(in view: MTKView) {
            guard let pipelineState,
                  let commandQueue,
                  let texture = receiverManager.syphonClient?.newFrameImage(),
                  let drawable = view.currentDrawable,
                  let rpd = view.currentRenderPassDescriptor,
                  let commandBuffer = commandQueue.makeCommandBuffer(),
                  let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: rpd)
            else { return }

            // Letterbox/pillarbox to preserve the source aspect ratio.
            let srcW = Double(texture.width)
            let srcH = Double(texture.height)
            let dstW = view.drawableSize.width
            let dstH = view.drawableSize.height
            let scale = min(dstW / srcW, dstH / srcH)
            let vpW = srcW * scale
            let vpH = srcH * scale
            encoder.setViewport(MTLViewport(
                originX: (dstW - vpW) / 2,
                originY: (dstH - vpH) / 2,
                width: vpW, height: vpH,
                znear: 0, zfar: 1
            ))

            encoder.setRenderPipelineState(pipelineState)
            encoder.setFragmentTexture(texture, index: 0)
            encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
            encoder.endEncoding()
            commandBuffer.present(drawable)
            commandBuffer.commit()
        }
    }
}
