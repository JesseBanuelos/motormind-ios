# MotorMind Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the first usable version of MotorMind, a universal SwiftUI iOS app that connects to Wi-Fi OBD-II scanners, scans live diagnostic codes, translates them into plain English, enriches them with recall and recommendation data, and saves vehicle history for signed-in users.

**Architecture:** The app is a universal SwiftUI client with a modular scanner domain and a backend-backed enrichment layer. The client handles connection flow, scanning, local decoding, adaptive UI, and offline fallbacks, while backend services provide auth, persistence, recall lookups, and recommendation enrichment.

**Tech Stack:** SwiftUI, Swift Testing or XCTest, Observation, URLSession/Network framework, lightweight local persistence, backend auth/storage APIs, recall/OEM HTTP integrations

---

## Proposed File Structure

This repository does not exist yet, so the first tasks create a clean app structure for a new Xcode project.

- `MotorMind.xcodeproj`
  - Xcode project for the iOS app target and tests.
- `MotorMind/App/MotorMindApp.swift`
  - App entry point, dependency bootstrap, root scene.
- `MotorMind/App/AppEnvironment.swift`
  - Shared dependency container and environment wiring.
- `MotorMind/App/AppRouter.swift`
  - High-level navigation and app state routing.
- `MotorMind/Features/Onboarding/`
  - Intro and scanner education flows.
- `MotorMind/Features/Auth/`
  - Sign in, sign up, and session restoration flows.
- `MotorMind/Features/Garage/`
  - Vehicle list, overview, and recent scans.
- `MotorMind/Features/ScannerConnect/`
  - Wi-Fi scanner setup, device connection, and troubleshooting.
- `MotorMind/Features/ScanResults/`
  - Summary, urgency, and detail views for scan output.
- `MotorMind/Features/History/`
  - Previous scan sessions and recurring issues.
- `MotorMind/Features/Profile/`
  - Account and preference screens.
- `MotorMind/Domain/Vehicles/`
  - Vehicle entities, repositories, and use cases.
- `MotorMind/Domain/Diagnostics/`
  - Trouble code, recommendation, recall, and enrichment models.
- `MotorMind/Domain/Scanner/`
  - Transport, session, profile detection, command codec, and adapters.
- `MotorMind/Infrastructure/API/`
  - HTTP clients, DTOs, auth APIs, and enrichment APIs.
- `MotorMind/Infrastructure/Persistence/`
  - Local caching and session persistence.
- `MotorMind/Infrastructure/Mocks/`
  - Sample data and mock scanner/API implementations for previews and tests.
- `MotorMind/Shared/UI/`
  - Reusable design system views, cards, status chips, and typography.
- `MotorMindTests/`
  - Unit and integration tests.
- `MotorMindUITests/`
  - End-to-end user flow coverage.

## Delivery Phases

1. Project foundation and navigation shell
2. Domain models and local mock-backed app flow
3. Scanner protocol core and connection workflow
4. Auth, garage, and vehicle history
5. Enrichment, recalls, and recommendation pipeline
6. Adaptive iPhone/iPad UI polish
7. Verification, hardening, and launch readiness

### Task 1: Create the Xcode project and app skeleton

**Files:**
- Create: `MotorMind.xcodeproj`
- Create: `MotorMind/App/MotorMindApp.swift`
- Create: `MotorMind/App/AppEnvironment.swift`
- Create: `MotorMind/App/AppRouter.swift`
- Create: `MotorMind/Shared/UI/RootTabView.swift`
- Create: `MotorMindTests/AppLaunchTests.swift`

- [ ] **Step 1: Create the iOS app project**

Create a new SwiftUI iOS app project named `MotorMind` with app and test targets.

- [ ] **Step 2: Write the failing launch test**

Add a simple app launch test that asserts the root router renders the signed-out state.

```swift
@Test func appLaunchShowsSignedOutFlow() {
    let environment = AppEnvironment.previewSignedOut
    let router = AppRouter(environment: environment)
    #expect(router.rootDestination == .onboarding)
}
```

- [ ] **Step 3: Run the test to verify it fails**

Run: `xcodebuild test -scheme MotorMind -destination 'platform=iOS Simulator,name=iPhone 16'`
Expected: FAIL because app environment and router do not exist yet.

- [ ] **Step 4: Implement the minimal app shell**

Create:

```swift
@main
struct MotorMindApp: App {
    @State private var environment = AppEnvironment.live()

    var body: some Scene {
        WindowGroup {
            RootTabView(router: AppRouter(environment: environment))
        }
    }
}
```

Define `AppEnvironment` preview helpers and `AppRouter.RootDestination`.

- [ ] **Step 5: Run the tests to verify they pass**

Run: `xcodebuild test -scheme MotorMind -destination 'platform=iOS Simulator,name=iPhone 16'`
Expected: PASS for the launch test target.

- [ ] **Step 6: Commit**

```bash
git add MotorMind.xcodeproj MotorMind MotorMindTests MotorMindUITests
git commit -m "feat: scaffold motormind app shell"
```

### Task 2: Define the core domain models and repositories

**Files:**
- Create: `MotorMind/Domain/Vehicles/Vehicle.swift`
- Create: `MotorMind/Domain/Diagnostics/DiagnosticCode.swift`
- Create: `MotorMind/Domain/Diagnostics/MaintenanceRecommendation.swift`
- Create: `MotorMind/Domain/Diagnostics/RecallRecord.swift`
- Create: `MotorMind/Domain/Diagnostics/ScanSession.swift`
- Create: `MotorMind/Domain/Vehicles/VehicleRepository.swift`
- Create: `MotorMind/Domain/Diagnostics/ScanRepository.swift`
- Test: `MotorMindTests/DomainModelTests.swift`

- [ ] **Step 1: Write failing domain tests**

```swift
@Test func scanSessionSortsCodesByUrgency() {
    let session = ScanSession.sampleMixedUrgency
    #expect(session.codes.first?.urgency == .stopAndInspect)
}

@Test func vehicleDisplayNameUsesYearMakeModel() {
    let vehicle = Vehicle(id: "1", year: 2020, make: "Toyota", model: "Camry")
    #expect(vehicle.displayName == "2020 Toyota Camry")
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/DomainModelTests`
Expected: FAIL because the domain types do not exist.

- [ ] **Step 3: Implement the minimal models**

Define small, focused value types:

```swift
struct Vehicle: Identifiable, Codable, Equatable {
    let id: String
    let year: Int
    let make: String
    let model: String

    var displayName: String { "\(year) \(make) \(model)" }
}
```

Add urgency, recommendation, and recall entities with sample fixtures.

- [ ] **Step 4: Run the tests to verify they pass**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/DomainModelTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/Domain MotorMindTests/DomainModelTests.swift
git commit -m "feat: add motormind domain models"
```

### Task 3: Build a mock-backed onboarding and auth flow

**Files:**
- Create: `MotorMind/Features/Onboarding/OnboardingView.swift`
- Create: `MotorMind/Features/Auth/AuthView.swift`
- Create: `MotorMind/Features/Auth/AuthViewModel.swift`
- Create: `MotorMind/Infrastructure/Mocks/MockAuthService.swift`
- Modify: `MotorMind/App/AppRouter.swift`
- Test: `MotorMindTests/AuthFlowTests.swift`
- Test: `MotorMindUITests/OnboardingUITests.swift`

- [ ] **Step 1: Write failing auth flow tests**

```swift
@Test func successfulSignInRoutesToGarage() async throws {
    let auth = MockAuthService(result: .success(.sample))
    let viewModel = AuthViewModel(authService: auth)
    try await viewModel.signIn(email: "test@example.com", password: "pw")
    #expect(viewModel.isAuthenticated)
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/AuthFlowTests`
Expected: FAIL because auth types and views are missing.

- [ ] **Step 3: Implement the minimal onboarding and auth screens**

Create:

- a simple onboarding explainer
- sign in / sign up form state
- mock session persistence
- router transition from signed-out to signed-in

- [ ] **Step 4: Run tests and a simple UI test**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/AuthFlowTests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindUITests/OnboardingUITests`

Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/App MotorMind/Features/Onboarding MotorMind/Features/Auth MotorMind/Infrastructure/Mocks MotorMindTests MotorMindUITests
git commit -m "feat: add onboarding and auth flow"
```

### Task 4: Build the garage and saved vehicle experience

**Files:**
- Create: `MotorMind/Features/Garage/GarageView.swift`
- Create: `MotorMind/Features/Garage/GarageViewModel.swift`
- Create: `MotorMind/Features/Garage/VehicleCardView.swift`
- Create: `MotorMind/Features/Garage/AddVehicleView.swift`
- Create: `MotorMind/Infrastructure/Mocks/MockVehicleRepository.swift`
- Test: `MotorMindTests/GarageViewModelTests.swift`

- [ ] **Step 1: Write failing garage tests**

```swift
@Test func garageLoadsVehiclesFromRepository() async throws {
    let repo = MockVehicleRepository(vehicles: [.sampleCamry])
    let viewModel = GarageViewModel(vehicleRepository: repo)
    await viewModel.load()
    #expect(viewModel.vehicles.count == 1)
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/GarageViewModelTests`
Expected: FAIL

- [ ] **Step 3: Implement garage screens**

Include:

- garage overview
- vehicle cards
- empty state
- add vehicle manual entry form

- [ ] **Step 4: Run the tests**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/GarageViewModelTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/Features/Garage MotorMind/Infrastructure/Mocks/MockVehicleRepository.swift MotorMindTests/GarageViewModelTests.swift
git commit -m "feat: add garage and vehicle management"
```

### Task 5: Implement scanner transport and session abstractions

**Files:**
- Create: `MotorMind/Domain/Scanner/ScannerTransport.swift`
- Create: `MotorMind/Domain/Scanner/ScannerSession.swift`
- Create: `MotorMind/Domain/Scanner/ScannerProfile.swift`
- Create: `MotorMind/Domain/Scanner/ScannerProfileDetector.swift`
- Create: `MotorMind/Infrastructure/Mocks/MockScannerTransport.swift`
- Test: `MotorMindTests/ScannerSessionTests.swift`

- [ ] **Step 1: Write failing scanner session tests**

```swift
@Test func scannerSessionTransitionsToConnected() async throws {
    let transport = MockScannerTransport(scriptedResponses: [.connectSuccess])
    let session = ScannerSession(transport: transport, detector: .default)
    try await session.connect()
    #expect(session.state == .connected)
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/ScannerSessionTests`
Expected: FAIL

- [ ] **Step 3: Implement minimal scanner session orchestration**

Include:

- connection state enum
- async connect/disconnect
- timeout and retry placeholders
- profile selection hook

- [ ] **Step 4: Run the tests**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/ScannerSessionTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/Domain/Scanner MotorMind/Infrastructure/Mocks/MockScannerTransport.swift MotorMindTests/ScannerSessionTests.swift
git commit -m "feat: add scanner session core"
```

### Task 6: Add OBD command encoding and response decoding

**Files:**
- Create: `MotorMind/Domain/Scanner/OBDCommand.swift`
- Create: `MotorMind/Domain/Scanner/OBDCommandCodec.swift`
- Create: `MotorMind/Domain/Diagnostics/DiagnosticDecoder.swift`
- Test: `MotorMindTests/OBDCommandCodecTests.swift`
- Test: `MotorMindTests/DiagnosticDecoderTests.swift`

- [ ] **Step 1: Write failing codec and decoder tests**

```swift
@Test func storedCodesCommandEncodesExpectedPayload() {
    #expect(OBDCommand.storedDTCs.payload == "03\r")
}

@Test func decoderParsesSinglePowertrainCode() throws {
    let codes = try DiagnosticDecoder().decode("43 01 33 00 00 00")
    #expect(codes.first?.code == "P0133")
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/OBDCommandCodecTests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/DiagnosticDecoderTests`

Expected: FAIL

- [ ] **Step 3: Implement the minimal OBD codec and decoder**

Start with:

- VIN request
- stored DTC request
- pending DTC request
- normalized DTC parsing

- [ ] **Step 4: Run the tests**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/OBDCommandCodecTests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/DiagnosticDecoderTests`

Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/Domain/Scanner/OBDCommand* MotorMind/Domain/Diagnostics/DiagnosticDecoder.swift MotorMindTests
git commit -m "feat: add obd command and decoder support"
```

### Task 7: Build the scanner connection feature UI

**Files:**
- Create: `MotorMind/Features/ScannerConnect/ScannerConnectView.swift`
- Create: `MotorMind/Features/ScannerConnect/ScannerConnectViewModel.swift`
- Create: `MotorMind/Features/ScannerConnect/ScannerTroubleshootingView.swift`
- Modify: `MotorMind/App/AppRouter.swift`
- Test: `MotorMindTests/ScannerConnectViewModelTests.swift`
- Test: `MotorMindUITests/ScannerConnectUITests.swift`

- [ ] **Step 1: Write failing UI-facing scanner tests**

```swift
@Test func failedConnectionShowsTroubleshootingState() async throws {
    let session = MockScannerSession.failedConnection
    let viewModel = ScannerConnectViewModel(session: session)
    await viewModel.connect()
    #expect(viewModel.screenState == .troubleshooting)
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/ScannerConnectViewModelTests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindUITests/ScannerConnectUITests`

Expected: FAIL

- [ ] **Step 3: Implement scanner connection UI**

Support:

- scanner education copy
- connection progress
- success state
- failure troubleshooting
- retry actions

- [ ] **Step 4: Run the tests**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/ScannerConnectViewModelTests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindUITests/ScannerConnectUITests`

Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/Features/ScannerConnect MotorMindTests MotorMindUITests
git commit -m "feat: add scanner connection workflow"
```

### Task 8: Implement scan execution and result presentation

**Files:**
- Create: `MotorMind/Features/ScanResults/ScanResultsView.swift`
- Create: `MotorMind/Features/ScanResults/ScanResultsViewModel.swift`
- Create: `MotorMind/Features/ScanResults/CodeDetailView.swift`
- Create: `MotorMind/Features/ScanResults/UrgencyBadgeView.swift`
- Create: `MotorMind/Infrastructure/Mocks/MockScanRepository.swift`
- Test: `MotorMindTests/ScanResultsViewModelTests.swift`
- Test: `MotorMindUITests/ScanResultsUITests.swift`

- [ ] **Step 1: Write failing scan result tests**

```swift
@Test func resultsSummarizeHighestUrgencyCode() async throws {
    let repository = MockScanRepository(session: .sampleCritical)
    let viewModel = ScanResultsViewModel(scanRepository: repository)
    await viewModel.loadLatest()
    #expect(viewModel.summaryUrgency == .stopAndInspect)
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/ScanResultsViewModelTests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindUITests/ScanResultsUITests`

Expected: FAIL

- [ ] **Step 3: Implement scan result screens**

Include:

- summary header
- grouped codes
- severity chips
- detail drill-in
- clear separation of confirmed data vs inferred recommendations

- [ ] **Step 4: Run the tests**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/ScanResultsViewModelTests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindUITests/ScanResultsUITests`

Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/Features/ScanResults MotorMind/Infrastructure/Mocks/MockScanRepository.swift MotorMindTests MotorMindUITests
git commit -m "feat: add scan results experience"
```

### Task 9: Add local persistence for session, vehicles, and latest scans

**Files:**
- Create: `MotorMind/Infrastructure/Persistence/SessionStore.swift`
- Create: `MotorMind/Infrastructure/Persistence/VehicleStore.swift`
- Create: `MotorMind/Infrastructure/Persistence/ScanCache.swift`
- Modify: `MotorMind/App/AppEnvironment.swift`
- Test: `MotorMindTests/PersistenceTests.swift`

- [ ] **Step 1: Write failing persistence tests**

```swift
@Test func cachedScanLoadsWithoutNetwork() async throws {
    let cache = ScanCache.inMemory
    try await cache.save(.sampleCritical)
    let loaded = try await cache.loadLatest()
    #expect(loaded?.id == ScanSession.sampleCritical.id)
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/PersistenceTests`
Expected: FAIL

- [ ] **Step 3: Implement simple persistence**

Use a small, testable storage abstraction with in-memory and disk-backed variants.

- [ ] **Step 4: Run the tests**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/PersistenceTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/Infrastructure/Persistence MotorMind/App/AppEnvironment.swift MotorMindTests/PersistenceTests.swift
git commit -m "feat: add local persistence layer"
```

### Task 10: Add backend auth and vehicle history integration

**Files:**
- Create: `MotorMind/Infrastructure/API/AuthAPI.swift`
- Create: `MotorMind/Infrastructure/API/VehicleHistoryAPI.swift`
- Create: `MotorMind/Infrastructure/API/APIClient.swift`
- Modify: `MotorMind/Features/Auth/AuthViewModel.swift`
- Modify: `MotorMind/Features/Garage/GarageViewModel.swift`
- Test: `MotorMindTests/AuthAPITests.swift`
- Test: `MotorMindTests/VehicleHistoryAPITests.swift`

- [ ] **Step 1: Write failing API client tests**

```swift
@Test func authAPIParsesSuccessfulSession() async throws {
    let client = APIClient.mock(json: #"{"token":"abc"}"#)
    let session = try await AuthAPI(client: client).signIn(email: "a", password: "b")
    #expect(session.token == "abc")
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/AuthAPITests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/VehicleHistoryAPITests`

Expected: FAIL

- [ ] **Step 3: Implement minimal backend API clients**

Support:

- sign in
- session refresh placeholder
- fetch vehicles
- fetch and save scan history

- [ ] **Step 4: Run the tests**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/AuthAPITests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/VehicleHistoryAPITests`

Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/Infrastructure/API MotorMind/Features/Auth/AuthViewModel.swift MotorMind/Features/Garage/GarageViewModel.swift MotorMindTests
git commit -m "feat: add auth and vehicle history apis"
```

### Task 11: Add recall and enrichment services

**Files:**
- Create: `MotorMind/Infrastructure/API/RecallAPI.swift`
- Create: `MotorMind/Infrastructure/API/EnrichmentAPI.swift`
- Create: `MotorMind/Domain/Diagnostics/EnrichedScanResult.swift`
- Modify: `MotorMind/Features/ScanResults/ScanResultsViewModel.swift`
- Test: `MotorMindTests/RecallAPITests.swift`
- Test: `MotorMindTests/EnrichmentAPITests.swift`

- [ ] **Step 1: Write failing enrichment tests**

```swift
@Test func enrichmentMergesRecommendationData() async throws {
    let api = EnrichmentAPI(client: .mock(json: EnrichedScanResult.sampleJSON))
    let result = try await api.enrich(scan: .sampleCritical, vehicle: .sampleCamry)
    #expect(result.recommendations.isEmpty == false)
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/RecallAPITests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/EnrichmentAPITests`

Expected: FAIL

- [ ] **Step 3: Implement enrichment pipeline**

Support:

- recall lookup request/response mapping
- enrichment request/response mapping
- graceful fallback when one source fails
- view model merge of confirmed vs inferred data

- [ ] **Step 4: Run the tests**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/RecallAPITests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/EnrichmentAPITests`

Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/Infrastructure/API/RecallAPI.swift MotorMind/Infrastructure/API/EnrichmentAPI.swift MotorMind/Domain/Diagnostics/EnrichedScanResult.swift MotorMind/Features/ScanResults/ScanResultsViewModel.swift MotorMindTests
git commit -m "feat: add recall and enrichment services"
```

### Task 12: Add history and recurring issue views

**Files:**
- Create: `MotorMind/Features/History/HistoryView.swift`
- Create: `MotorMind/Features/History/HistoryViewModel.swift`
- Create: `MotorMind/Features/History/RecurringIssueCard.swift`
- Test: `MotorMindTests/HistoryViewModelTests.swift`
- Test: `MotorMindUITests/HistoryUITests.swift`

- [ ] **Step 1: Write failing history tests**

```swift
@Test func recurringIssueAppearsWhenCodeReturnsAcrossScans() async throws {
    let viewModel = HistoryViewModel(repository: .sampleRecurringIssue)
    await viewModel.load()
    #expect(viewModel.recurringIssues.contains(where: { $0.code == "P0133" }))
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/HistoryViewModelTests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindUITests/HistoryUITests`

Expected: FAIL

- [ ] **Step 3: Implement history views**

Show:

- chronological scans
- persistent issues
- cleared then returned codes

- [ ] **Step 4: Run the tests**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/HistoryViewModelTests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindUITests/HistoryUITests`

Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/Features/History MotorMindTests MotorMindUITests
git commit -m "feat: add scan history experience"
```

### Task 13: Add universal layout behavior for iPhone and iPad

**Files:**
- Modify: `MotorMind/Shared/UI/RootTabView.swift`
- Create: `MotorMind/Shared/UI/AdaptiveSplitLayout.swift`
- Modify: `MotorMind/Features/Garage/GarageView.swift`
- Modify: `MotorMind/Features/ScanResults/ScanResultsView.swift`
- Test: `MotorMindTests/AdaptiveLayoutTests.swift`

- [ ] **Step 1: Write failing layout tests**

```swift
@Test func ipadLayoutUsesSidebarPresentation() {
    let layout = AdaptiveSplitLayout.configuration(for: .pad)
    #expect(layout.usesSplitView)
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/AdaptiveLayoutTests`
Expected: FAIL

- [ ] **Step 3: Implement adaptive layout helpers**

Ensure:

- iPhone keeps focused single-task flow
- iPad supports side-by-side browsing for garage and scan detail

- [ ] **Step 4: Run the tests**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/AdaptiveLayoutTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/Shared/UI MotorMind/Features/Garage/GarageView.swift MotorMind/Features/ScanResults/ScanResultsView.swift MotorMindTests/AdaptiveLayoutTests.swift
git commit -m "feat: add adaptive iphone and ipad layouts"
```

### Task 14: Add profile and settings management

**Files:**
- Create: `MotorMind/Features/Profile/ProfileView.swift`
- Create: `MotorMind/Features/Profile/ProfileViewModel.swift`
- Test: `MotorMindTests/ProfileViewModelTests.swift`

- [ ] **Step 1: Write failing profile tests**

```swift
@Test func signOutClearsSession() async throws {
    let store = SessionStore.inMemoryAuthenticated
    let viewModel = ProfileViewModel(sessionStore: store)
    await viewModel.signOut()
    #expect(store.currentSession == nil)
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/ProfileViewModelTests`
Expected: FAIL

- [ ] **Step 3: Implement profile view**

Include:

- account summary
- sign out
- vehicles shortcut
- preferences placeholder

- [ ] **Step 4: Run the tests**

Run: `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/ProfileViewModelTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind/Features/Profile MotorMindTests/ProfileViewModelTests.swift
git commit -m "feat: add profile and settings"
```

### Task 15: Hardening, offline behavior, and release verification

**Files:**
- Modify: `MotorMind/Infrastructure/Persistence/ScanCache.swift`
- Modify: `MotorMind/Features/ScanResults/ScanResultsViewModel.swift`
- Modify: `MotorMind/Features/ScannerConnect/ScannerConnectViewModel.swift`
- Create: `MotorMindUITests/OfflineFlowUITests.swift`
- Create: `README.md`

- [ ] **Step 1: Write failing offline and fallback tests**

```swift
@Test func enrichmentFailureStillShowsLocalCodeMeaning() async throws {
    let viewModel = ScanResultsViewModel.offlinePreview
    await viewModel.loadLatest()
    #expect(viewModel.codes.isEmpty == false)
    #expect(viewModel.enrichmentStatus == .partial)
}
```

- [ ] **Step 2: Run the tests to verify they fail**

Run:
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindTests/ScanResultsViewModelTests`
- `xcodebuild test -scheme MotorMind -only-testing:MotorMindUITests/OfflineFlowUITests`

Expected: FAIL

- [ ] **Step 3: Implement hardening and docs**

Add:

- offline fallback status handling
- partial enrichment messaging
- connection recovery polish
- repository `README.md` with setup, scope, and architecture summary

- [ ] **Step 4: Run the full test suite**

Run: `xcodebuild test -scheme MotorMind -destination 'platform=iOS Simulator,name=iPhone 16'`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add MotorMind README.md MotorMindTests MotorMindUITests
git commit -m "feat: harden offline and fallback experience"
```

## Suggested Implementation Order

Follow the tasks in order. The first eight tasks produce a fully navigable, mock-backed app with scanning architecture and a believable user flow. Tasks nine through fifteen turn that shell into a connected product with persistence, backend integration, adaptive layout, and resilience.

## Notes for Execution

- Keep files focused and avoid putting all app logic into large SwiftUI view files.
- Prefer protocol-based boundaries for scanner and API dependencies.
- Use mock services and fixtures early so SwiftUI previews and tests stay fast.
- Do not block the first useful demo on full OEM coverage.
- Treat safety wording as a product requirement, not polish.

## Plan Review Note

This plan would normally go through a dedicated plan-review subagent loop. I did not dispatch one here because no sub-agent/delegation request was made in this conversation.
