import SwiftUI
import PhotosUI
import ImageIO
import QuartzCore
import UIKit

@main
struct RiseDisplayApp: App {
    var body: some Scene {
        WindowGroup {
            Dashboard()
                .environment(\.layoutDirection, .rightToLeft)
                .preferredColorScheme(.dark)
                .tint(.cyan)
        }
    }
}

private enum Ratio: String, CaseIterable, Identifiable {
    case phone = "جهازي", standard = "16:9", pad = "4:3", custom = "مخصّص"
    var id: String { rawValue }
}

private enum ScaleMode: String, CaseIterable, Identifiable {
    case fit = "كاملة", fill = "قص", stretch = "تمديد"
    var id: String { rawValue }
}

private struct Dashboard: View {
    @State private var ratio: Ratio = .pad
    @State private var mode: ScaleMode = .fit
    @State private var width = "1920"
    @State private var height = "1080"
    @State private var selection: PhotosPickerItem?
    @State private var photo: UIImage?
    @State private var loading = false
    @State private var problem = false
    @State private var expanded = false
    @State private var testing = false
    @FocusState private var typing: Bool

    private var pixels: CGSize { UIScreen.main.nativeBounds.size }
    private var long: Int { Int(max(pixels.width, pixels.height)) }
    private var short: Int { Int(min(pixels.width, pixels.height)) }
    private var phoneRatio: CGFloat { CGFloat(long) / CGFloat(max(short,1)) }
    private var custom: CGFloat? {
        guard let a = Int(width), let b = Int(height), (1...16384).contains(a),
              (1...16384).contains(b), a >= b, a <= 4 * b else { return nil }
        return CGFloat(a) / CGFloat(b)
    }
    private var aspect: CGFloat {
        switch ratio {
        case .phone: return phoneRatio
        case .standard: return 16.0/9.0
        case .pad: return 4.0/3.0
        case .custom: return custom ?? phoneRatio
        }
    }
    private var invalid: Bool { ratio == .custom && custom == nil }
    private var description: String {
        if invalid { return "أدخل أبعادًا أفقية من 1 إلى 16384 بنسبة بين 1:1 و4:1." }
        let retained = min(aspect / phoneRatio, phoneRatio / aspect)
        let percent = Int(((1 - retained) * 100).rounded())
        if percent == 0 { return "النسبة تطابق شاشة جهازك تقريبًا." }
        switch mode {
        case .fit: return "تظهر الصورة كاملة. تشغل الحواف السوداء نحو \(percent)٪ من الشاشة."
        case .fill: return "تملأ الصورة الشاشة مع قص نحو \(percent)٪ من مساحتها."
        case .stretch: return "تملأ الصورة الشاشة بالتمديد، فتتغيّر أبعاد العناصر."
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.025,green: 0.09,blue: 0.19), Color(white: 0.035)],
                           startPoint: .topLeading, endPoint: .center).ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Text("RiseDisplay").font(.system(size: 31, weight: .bold, design: .rounded))
                        Spacer()
                        Button("إعادة ضبط", systemImage: "arrow.counterclockwise") {
                            selection = nil
                            photo = nil
                            mode = .fit
                            ratio = .pad
                            width = "1920"
                            height = "1080"
                            typing = false
                        }.labelStyle(.iconOnly).buttonStyle(.bordered).buttonBorderShape(.circle)
                    }
                    HStack(spacing: 12) {
                        metric("دقة الشاشة", "\(long) × \(short)")
                        metric("أقصى تردد", "\(UIScreen.main.maximumFramesPerSecond) Hz")
                    }
                    HStack {
                        Text("معاينة أفقية").font(.headline)
                        Spacer()
                        PhotosPicker(selection: $selection, matching: .images) {
                            Label("اختر لقطة", systemImage: "photo.on.rectangle")
                        }.font(.subheadline.bold())
                    }
                    Button { expanded = true } label: {
                        PreviewPanel(photo: photo, source: aspect, mode: mode)
                            .aspectRatio(phoneRatio, contentMode: .fit)
                            .overlay(alignment: .bottomTrailing) {
                                Image(systemName: "arrow.up.left.and.arrow.down.right")
                                    .foregroundStyle(.white).padding(10).background(.black.opacity(0.6), in: Circle()).padding(10)
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.19)))
                            .overlay { if loading { ProgressView().padding().background(.ultraThinMaterial, in: Circle()) } }
                    }.buttonStyle(.plain).disabled(invalid).accessibilityLabel("تكبير المعاينة")
                    if let photo {
                        HStack {
                            Text("دقة المعاينة").foregroundStyle(.secondary)
                            Text("\(Int(photo.size.width)) × \(Int(photo.size.height))").monospacedDigit()
                                .environment(\.layoutDirection, .leftToRight)
                            Spacer()
                            Button("إزالة") { selection = nil; self.photo = nil }
                        }.font(.footnote)
                    }
                    VStack(alignment: .leading, spacing: 13) {
                        Text("نسبة الإطار").font(.headline)
                        Picker("نسبة الإطار", selection: $ratio) {
                            ForEach(Ratio.allCases) { item in Text(item.rawValue).tag(item) }
                        }.pickerStyle(.segmented)
                        if ratio == .custom {
                            HStack {
                                dimension("العرض", $width)
                                dimension("الارتفاع", $height)
                                Button("تم") { typing = false }
                            }
                        }
                        Text("طريقة العرض").font(.headline).padding(.top, 4)
                        Picker("طريقة العرض", selection: $mode) {
                            ForEach(ScaleMode.allCases) { item in Text(item.rawValue).tag(item) }
                        }.pickerStyle(.segmented)
                        Text(description).font(.subheadline).foregroundStyle(invalid ? Color.orange : Color.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }.padding(16).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 22))
                    Button { testing = true } label: {
                        Label("اختبار السلاسة لمدة 10 ثوانٍ", systemImage: "waveform.path.ecg")
                            .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 9)
                    }.buttonStyle(.borderedProminent).foregroundStyle(.black)
                    Text("المعاينة تقص اللقطة من الوسط لتناسب الإطار المختار. لا توسّع مجال الرؤية ولا تغيّر إعدادات النظام أو الألعاب.")
                        .font(.footnote).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }.padding(20).frame(maxWidth: 660).frame(maxWidth: .infinity)
            }.scrollDismissesKeyboard(.immediately)
        }
        .task(id: selection) { await loadPhoto(selection) }
        .alert("تعذّر فتح الصورة", isPresented: $problem) { Button("حسنًا") {} }
        .fullScreenCover(isPresented: $expanded) {
            ZStack {
                Color.black.ignoresSafeArea()
                PreviewPanel(photo: photo, source: aspect, mode: mode)
                    .aspectRatio(phoneRatio, contentMode: .fit).ignoresSafeArea()
                VStack {
                    HStack {
                        Button { expanded = false } label: {
                            Image(systemName: "xmark").padding(14).background(.ultraThinMaterial, in: Circle())
                        }.accessibilityLabel("إغلاق").foregroundStyle(.white)
                        Spacer()
                    }
                    Spacer()
                }.padding(12)
            }.statusBarHidden()
        }
        .sheet(isPresented: $testing) { MotionTest() }
    }

    private func dimension(_ title: String, _ value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            TextField(title, text: value).textFieldStyle(.roundedBorder)
                .keyboardType(.asciiCapableNumberPad).focused($typing).multilineTextAlignment(.center)
        }
    }
    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.footnote).foregroundStyle(.secondary)
            Text(verbatim: value).font(.system(size: 22, weight: .semibold, design: .rounded))
                .monospacedDigit().lineLimit(1).minimumScaleFactor(0.6).environment(\.layoutDirection, .leftToRight)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14)
            .background(.white.opacity(0.065), in: RoundedRectangle(cornerRadius: 18))
    }
    @MainActor private func loadPhoto(_ item: PhotosPickerItem?) async {
        guard let item else { loading = false; return }
        loading = true
        defer { if !Task.isCancelled { loading = false } }
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = await thumbnail(data) else { throw CocoaError(.fileReadCorruptFile) }
            guard !Task.isCancelled else { return }
            photo = UIImage(cgImage: image)
            if image.width >= image.height {
                width = String(image.width)
                height = String(image.height)
                ratio = custom == nil ? .phone : .custom
            }
        } catch { if !Task.isCancelled { problem = true } }
    }
}

private func thumbnail(_ data: Data) async -> CGImage? {
    guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
    let options: [CFString: Any] = [kCGImageSourceCreateThumbnailFromImageAlways: true,
                                    kCGImageSourceCreateThumbnailWithTransform: true,
                                    kCGImageSourceThumbnailMaxPixelSize: 4096]
    return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
}

private struct PreviewPanel: View {
    let photo: UIImage?
    let source: CGFloat
    let mode: ScaleMode

    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            guard w > 0, h > 0, source > 0 else { return }
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.black))
            let k = mode == .fit ? min(w/source,h) : max(w/source,h)
            let target = mode == .stretch ? size : CGSize(width: source*k, height: k)
            ctx.translateBy(x: (w-target.width)/2, y: (h-target.height)/2)
            let frame = CGRect(x: 0, y: 0, width: 600*source, height: 600)
            ctx.scaleBy(x: target.width/frame.width, y: target.height/frame.height)
            ctx.clip(to: Path(frame))
            if let photo {
                let zoom = max(frame.width/photo.size.width,frame.height/photo.size.height)
                let iw = photo.size.width * zoom, ih = photo.size.height * zoom
                ctx.draw(Image(uiImage: photo), in: CGRect(x: frame.midX-iw/2, y: 300-ih/2, width: iw, height: ih))
            } else {
                let x = frame.midX
                let sky = Gradient(colors: [Color(red: 0.01,green: 0.025,blue: 0.14),
                                            Color(red: 0.015,green: 0.22,blue: 0.64),.cyan])
                ctx.fill(Path(frame), with: .linearGradient(sky, startPoint: .zero, endPoint: CGPoint(x: 0,y: 385)))
                ctx.fill(Path(ellipseIn: CGRect(x: x-87,y: 155,width: 174,height: 174)), with: .color(.white.opacity(0.95)))
                for row in 0..<3 {
                    var p = Path()
                    p.move(to: CGPoint(x: 0,y: 600))
                    for i in -42...42 {
                        let u = CGFloat(i), r = CGFloat(row)
                        let y: CGFloat = 290 + 44*r + 52*cos(u*0.36+r) + 23*sin(u*0.82+2*r)
                        p.addLine(to: CGPoint(x: x+u*35,y: y))
                    }
                    p.addLine(to: CGPoint(x: frame.maxX,y: 600))
                    p.closeSubpath()
                    ctx.fill(p, with: .color([Color(red:0.08,green:0.45,blue:0.82),Color(red:0.02,green:0.18,blue:0.49),Color(red:0.01,green:0.06,blue:0.18)][row]))
                }
                let lake = CGRect(x: 0,y: 430,width: frame.width,height: 170)
                ctx.fill(Path(lake), with: .linearGradient(Gradient(colors:[.blue,Color(red:0,green:0.04,blue:0.16)]), startPoint: CGPoint(x:x,y:430), endPoint: CGPoint(x:x,y:600)))
                for i in 0..<24 {
                    let u = CGFloat(i), len = CGFloat(90-i*3)
                    let rect = CGRect(x:x-len/2+14*sin(u*3.5),y:434+u*6,width:len,height:3)
                    ctx.fill(Path(rect), with:.color(.cyan.opacity(0.65-Double(i)*0.023)))
                }
            }
        }.clipped().environment(\.layoutDirection, .leftToRight)
    }
}

@MainActor
private final class Meter: NSObject, ObservableObject {
    @Published private(set) var rate: Double = 0
    @Published private(set) var elapsed: Double = 0
    @Published private(set) var running = false
    private var link: CADisplayLink?
    private var start: CFTimeInterval?
    private var count = 0
    func begin() {
        stop()
        elapsed = 0
        rate = 0
        count = 0
        start = nil
        let clock = CADisplayLink(target: self, selector: #selector(step(_:)))
        let peak = Float(UIScreen.main.maximumFramesPerSecond)
        clock.preferredFrameRateRange = CAFrameRateRange(minimum: min(30,peak), maximum: peak, preferred: peak)
        running = true
        link = clock
        clock.add(to: .main, forMode: .common)
    }
    func stop() {
        link?.invalidate()
        link = nil
        running = false
    }
    @objc private func step(_ clock: CADisplayLink) {
        guard let start else { self.start = clock.timestamp; return }
        let delta = clock.timestamp-start
        guard delta > 0 else { return }
        count += 1
        if delta-elapsed >= 0.2 || delta >= 10 {
            elapsed = min(10,delta)
            rate = Double(count)/delta
        }
        if delta >= 10 { stop() }
    }
}

private struct MotionTest: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @StateObject private var meter = Meter()
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Text(meter.running ? "متوسط التحديث الآن" : (meter.elapsed >= 10 ? "متوسط التحديث" : "الاختبار متوقف"))
                        .foregroundStyle(.secondary)
                    Text(meter.rate == 0 ? "—" : String(format:"%.1f",meter.rate))
                        .font(.system(size: 72,weight: .bold,design:.rounded)).monospacedDigit()
                        .foregroundStyle(LinearGradient(colors:[.white,.cyan],startPoint:.top,endPoint:.bottom))
                    Text("تحديث في الثانية")
                    TimelineView(.animation(paused: !meter.running)) { timeline in
                        GeometryReader { g in
                            let t = timeline.date.timeIntervalSinceReferenceDate
                            let v = CGFloat((1+sin(t*3.14))/2)
                            ZStack {
                                Capsule().fill(.white.opacity(0.12)).frame(height: 3)
                                Circle().fill(.cyan).frame(width: 24,height: 24).shadow(color:.blue,radius:9)
                                    .position(x: 12+v*max(0,g.size.width-24),y:g.size.height/2)
                            }
                        }
                    }.frame(height: 75)
                    ProgressView(value: meter.elapsed,total: 10)
                    Text("يقيس الاختبار عدد مرات استدعاء واجهة العرض في RiseDisplay فقط. قد يتغيّر المعدل حسب الطاقة والحرارة ونشاط الشاشة.")
                        .foregroundStyle(.secondary).font(.subheadline)
                    Button(meter.running ? "إيقاف الاختبار" : "إعادة الاختبار") {
                        if meter.running { meter.stop() } else { meter.begin() }
                    }.buttonStyle(.borderedProminent).foregroundStyle(.black)
                }.padding(24)
            }
            .navigationTitle("اختبار السلاسة")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("تم") { dismiss() } } }
        }
        .onAppear { meter.begin() }
        .onDisappear { meter.stop() }
        .onChange(of: phase) { _, newValue in if newValue != .active { meter.stop() } }
    }
}
