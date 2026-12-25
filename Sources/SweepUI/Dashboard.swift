import SwiftUI
import SweepCore

public struct Dashboard: View {
    @State private var demo: Bool
    @State private var snapshot: Snapshot?
    @State private var report: Report?
    @State private var job: Task<Void, Never>?
    @State private var turns = 0
    @State private var cancelled = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(demo: Bool) {
        _demo = State(initialValue: demo)
        _snapshot = State(initialValue: demo ? .demo : nil)
        _report = State(initialValue: demo ? .demo : nil)
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "circle.hexagongrid.fill").font(.title2)
                    .accessibilityHidden(true)
                Text("AXO").font(.system(size: 19, weight: .heavy)).tracking(1)
                Text("Sweep").font(.system(size: 19, weight: .medium)).foregroundStyle(Ink.dim)
                Spacer()
                Label(tr("Read only", "Только чтение"), systemImage: "lock")
                    .font(.callout).foregroundStyle(Ink.dim)
                    .padding(.trailing, 10)
                HStack(spacing: 0) {
                    mode(false, tr("My Mac", "Мой Mac"))
                    mode(true, tr("Demo", "Демо"))
                }
                .padding(3)
                .background(Ink.hairline, in: Capsule())
            }
            .padding(.top, 10)
            .padding(.bottom, 12)
            Divider()
            Overview(snapshot: snapshot, scanning: job != nil, turns: turns)
            Divider()
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(tr("Package caches", "Кэши пакетов")).font(.system(size: 22, weight: .semibold))
                    Text(summary)
                        .font(.callout)
                        .foregroundStyle(Ink.dim)
                        .lineLimit(2)
                }
                Spacer()
                Button(action: scanOrStop) {
                    HStack(spacing: 9) {
                        Image(systemName: job != nil ? "stop.fill" : "viewfinder")
                        Text(buttonTitle)
                    }
                    .font(.headline)
                    .foregroundStyle(Ink.base)
                    .padding(.horizontal, 22)
                    .frame(height: 40)
                    .background(Ink.paper, in: Capsule())
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .keyboardShortcut("r")
                .help(tr("Scan or stop", "Проверить или остановить") + "  ⌘R")
            }
            .padding(.vertical, 19)
            if let report {
                Review(report: report, demo: demo).id(turns)
            } else {
                ScopeList()
            }
        }
        .padding(.horizontal, 38)
        .padding(.bottom, 24)
        .frame(minWidth: 850, minHeight: 640)
        .foregroundStyle(Ink.paper)
        .background(Ink.base.ignoresSafeArea())
        .task(id: demo) { await monitor() }
        .onDisappear { job?.cancel() }
    }

    private func mode(_ value: Bool, _ label: String) -> some View {
        Button {
            guard demo != value else { return }
            job?.cancel()
            job = nil
            cancelled = false
            turns += 1
            demo = value
            snapshot = value ? .demo : nil
            report = value ? .demo : nil
        } label: {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(demo == value ? Ink.base : Ink.paper)
                .padding(.horizontal, 16)
                .frame(height: 26)
                .background(demo == value ? Ink.paper : .clear, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(demo == value ? .isSelected : [])
    }

    private var summary: String {
        if cancelled { return tr("Scan stopped. No files changed.", "Проверка остановлена. Файлы не изменены.") }
        if job != nil { return demo ? tr("Simulating a scan…", "Имитация проверки…") :
            tr("Checking file metadata…", "Проверяем метаданные файлов…") }
        guard let report else {
            return tr("Check three local folders without opening the files.",
                      "Проверка трёх локальных папок без чтения содержимого файлов.")
        }
        let prefix = demo ? tr("Sample data", "Демо-данные") :
            tr("Entries checked", "Проверено записей") + "  \(report.inspected)"
        return prefix + "   ·   " + tr("Matches", "Найдено") + "  \(report.items.count)   ·   " + sizeLabel(report.total)
    }

    private var buttonTitle: String {
        if job != nil { return tr("Stop", "Остановить") }
        if demo { return tr("Replay demo", "Повторить демо") }
        return report == nil ? tr("Scan caches", "Проверить кэши") : tr("Scan again", "Проверить снова")
    }

    private func monitor() async {
        guard !demo else { return }
        while !Task.isCancelled {
            let value = await Task.detached(priority: .utility) { Snapshot.read() }.value
            guard !Task.isCancelled, !demo else { return }
            snapshot = value
            do { try await Task.sleep(for: .seconds(5)) } catch { return }
        }
    }

    private func scanOrStop() {
        if let job {
            job.cancel()
            self.job = nil
            cancelled = true
            return
        }
        cancelled = false
        report = nil
        turns += 1
        let simulated = demo
        job = Task {
            let result: Report
            if simulated {
                try? await Task.sleep(for: .milliseconds(1500))
                result = .demo
            } else {
                let work = Task.detached(priority: .userInitiated) { CacheScanner().scan() }
                result = await withTaskCancellationHandler {
                    await work.value
                } onCancel: { work.cancel() }
            }
            guard !Task.isCancelled else { return }
            job = nil
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.25)) {
                report = result
            }
        }
    }
}
