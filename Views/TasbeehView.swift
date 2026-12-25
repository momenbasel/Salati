import SwiftUI
import Combine

struct TasbeehView: View {
    // Preset dhikr options
    private let presets: [(text: String, target: Int)] = [
        ("سُبْحَانَ اللَّهِ", 33),
        ("الْحَمْدُ لِلَّهِ", 33),
        ("اللَّهُ أَكْبَرُ", 33),
        ("لَا إِلَهَ إِلَّا اللَّهُ", 100),
        ("أَسْتَغْفِرُ اللَّهَ", 100),
        ("سُبْحَانَ اللَّهِ وَبِحَمْدِهِ", 100),
        ("لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ", 100),
        ("اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ", 100),
    ]

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var rounds = TasbeehProgress()
    @State private var confirmReset = false
    @State private var showCompletionFlash = false
    @AppStorage("tasbeehSelectedPreset") private var savedPreset = 0
    @AppStorage("appLanguage") private var lang: String = "ar"

    private var selectedPreset: Int { presets.indices.contains(savedPreset) ? savedPreset : 0 }
    private var current: (text: String, target: Int) { presets[selectedPreset] }
    private var count: Int { rounds.count(for: current.text) }

    private func number(_ value: Int) -> String {
        value.formatted(.number.locale(Locale(identifier: lang == "en" ? "en" : "ar")))
    }

    private func s(_ ar: String, _ en: String) -> String { lang == "en" ? en : ar }

    var body: some View {
        ZStack {
            QiblatiTheme.backgroundGradient
                .ignoresSafeArea()

            IslamicPatternBackground(opacity: 0.05)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    dhikrSelector
                    counterDisplay
                    tapButton
                    statsSection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .environment(\.layoutDirection, lang == "en" ? .leftToRight : .rightToLeft)
        .onAppear { rounds.refreshDay() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { rounds.refreshDay() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            rounds.refreshDay()
        }
        .task(id: showCompletionFlash) {
            guard showCompletionFlash else { return }
            do {
                try await Task.sleep(for: .milliseconds(650))
                showCompletionFlash = false
            } catch is CancellationError {
                return
            } catch {
                showCompletionFlash = false
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 6) {
            Text(s("المسبحة", "Tasbeeh"))
                .font(QiblatiTheme.titleFont(size: 36))
                .foregroundStyle(QiblatiTheme.goldGradient)

            OrnamentalDivider(width: 180)
        }
    }

    private var dhikrSelector: some View {
        ScrollViewReader { proxy in
            presetList
                .onChange(of: selectedPreset, initial: true) { _, selected in
                    proxy.scrollTo(selected, anchor: .center)
                }
        }
    }

    private var presetList: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(presets.enumerated()), id: \.offset) { index, preset in
                    let isSelected = selectedPreset == index
                    let saved = rounds.count(for: preset.text)
                    Button {
                        guard !isSelected else { return }
                        showCompletionFlash = false
                        savedPreset = index
                        #if os(iOS)
                        UISelectionFeedbackGenerator().selectionChanged()
                        #endif
                    } label: {
                        HStack(spacing: 6) {
                            Text(preset.text)
                                .font(QiblatiTheme.arabicFont(size: 15))
                            if saved > 0 {
                                Text(number(saved))
                                    .font(.caption.bold().monospacedDigit())
                                    .padding(.horizontal, 6)
                                    .background(.primary.opacity(0.13), in: Capsule())
                            }
                        }
                        .lineLimit(1)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .background(
                            Capsule(style: .continuous)
                                .fill(isSelected ? AnyShapeStyle(QiblatiTheme.goldGradient) : AnyShapeStyle(QiblatiTheme.surfaceGreen))
                        )
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(isSelected ? Color.clear : QiblatiTheme.hairline, lineWidth: 0.8)
                        )
                        .foregroundColor(isSelected ? QiblatiTheme.abyssGreen : QiblatiTheme.paleGold)
                    }
                    .buttonStyle(.plain)
                    .id(index)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .accessibilityLabel(preset.text)
                    .accessibilityValue("\(number(saved)) / \(number(preset.target))")
                }
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 4)
        }
    }

    private var counterDisplay: some View {
        VStack(spacing: 6) {
            // Dhikr text
            Text(current.text)
                .font(QiblatiTheme.arabicBoldFont(size: 26))
                .foregroundColor(QiblatiTheme.ivory)
                .multilineTextAlignment(.center)

            // Count
            Text(number(showCompletionFlash ? current.target : count))
                .font(.system(size: 80, weight: .medium, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(showCompletionFlash ? AnyShapeStyle(QiblatiTheme.qiblaGreen) : AnyShapeStyle(QiblatiTheme.goldGradient))
                .contentTransition(.numericText())
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.15), value: count)

            Text(showCompletionFlash ? s("اكتملت الجولة", "Round complete") :
                    s("الهدف \(number(current.target)) · المتبقي \(number(current.target - count))",
                      "Target \(number(current.target)) · \(number(current.target - count)) remaining"))
                .font(QiblatiTheme.arabicFont(size: 14))
                .foregroundColor(QiblatiTheme.paleGold)
        }
    }

    private var tapButton: some View {
        Button {
            incrementCount()
        } label: {
            ZStack {
                // Track ring
                Circle()
                    .stroke(QiblatiTheme.gold.opacity(0.15), lineWidth: 6)
                    .frame(width: 176, height: 176)

                // Progress ring
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        showCompletionFlash ? QiblatiTheme.qiblaGreen : QiblatiTheme.brightGold,
                        style: StrokeStyle(lineWidth: 6, lineCap: .round)
                    )
                    .frame(width: 176, height: 176)
                    .rotationEffect(.degrees(-90))
                    .shadow(color: (showCompletionFlash ? QiblatiTheme.qiblaGreen : QiblatiTheme.gold).opacity(0.5), radius: 6)
                    .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: progress)

                // Bead at ring head
                if progress > 0.01 {
                    Circle()
                        .fill(QiblatiTheme.paleGold)
                        .frame(width: 12, height: 12)
                        .shadow(color: QiblatiTheme.gold.opacity(0.8), radius: 5)
                        .offset(y: -88)
                        .rotationEffect(.degrees(Double(progress) * 360))
                        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: progress)
                }

                // Button core
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                QiblatiTheme.surfaceLight.opacity(0.65),
                                QiblatiTheme.surfaceGreen.opacity(0.85),
                                QiblatiTheme.secondaryGreen,
                            ],
                            center: .center,
                            startRadius: 8,
                            endRadius: 80
                        )
                    )
                    .frame(width: 152, height: 152)
                    .overlay(
                        Circle()
                            .strokeBorder(
                                showCompletionFlash ? QiblatiTheme.qiblaGreen.opacity(0.7) : QiblatiTheme.gold.opacity(0.45),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: .black.opacity(0.5), radius: 14, y: 6)

                VStack(spacing: 5) {
                    Image(systemName: showCompletionFlash ? "checkmark" : "hand.tap.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(QiblatiTheme.goldGradient)
                    Text(s("اضغط", "Tap"))
                        .font(QiblatiTheme.arabicFont(size: 16))
                        .foregroundColor(QiblatiTheme.gold.opacity(0.85))
                }
            }
            .environment(\.layoutDirection, .leftToRight)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(s("إضافة تسبيحة", "Count one repetition"))
        .accessibilityValue(showCompletionFlash ? s("اكتملت الجولة", "Round complete") :
                                "\(number(count)) / \(number(current.target))")
        .overlay(alignment: .trailing) {
            if count > 0 {
                Button { confirmReset = true } label: {
                    Image(systemName: "arrow.counterclockwise.circle.fill")
                        .font(.system(size: 30))
                        .foregroundColor(QiblatiTheme.gold)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(s("تصفير الجولة", "Reset round"))
                .offset(x: 50)
                .confirmationDialog(s("تصفير هذه الجولة؟", "Reset this round?"),
                                    isPresented: $confirmReset, titleVisibility: .visible) {
                    Button(s("تصفير الجولة", "Reset round"), role: .destructive) {
                        rounds.reset(current.text)
                    }
                    Button(s("إلغاء", "Cancel"), role: .cancel) {}
                } message: {
                    Text(s("سيبقى مجموع اليوم والإجمالي كما هما.", "Today’s count and the all-time total will stay the same."))
                }
            }
        }
    }

    private var statsSection: some View {
        HStack(spacing: 0) {
            statItem(label: s("اليوم", "Today"), value: rounds.today)
            Rectangle()
                .fill(QiblatiTheme.gold.opacity(0.2))
                .frame(width: 0.8, height: 34)
            statItem(label: s("الإجمالي", "Total"), value: rounds.lifetime)
        }
        .padding(.vertical, 12)
        .qiblatiCard(cornerRadius: 16)
        .padding(.bottom, 100)
    }

    private func statItem(label: String, value: Int) -> some View {
        VStack(spacing: 3) {
            Text(number(value))
                .font(QiblatiTheme.arabicBoldFont(size: 22))
                .foregroundStyle(QiblatiTheme.goldGradient)
                .contentTransition(.numericText())
            Text(label)
                .font(QiblatiTheme.arabicFont(size: 13))
                .foregroundColor(QiblatiTheme.paleGold)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Logic

    private var progress: CGFloat {
        if showCompletionFlash { return 1 }
        return min(CGFloat(count) / CGFloat(current.target), 1.0)
    }

    private func incrementCount() {
        showCompletionFlash = rounds.increment(current.text, target: current.target)
        #if os(iOS)
        if showCompletionFlash {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
        #endif
    }
}
