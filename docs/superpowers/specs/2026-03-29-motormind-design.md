# MotorMind Design Spec

Date: 2026-03-29
Status: Approved for planning
Product: MotorMind

## Overview

MotorMind is a driver-facing iOS application that connects to vehicle diagnostic tools over Wi-Fi, runs live scans, and translates trouble codes into clear, usable guidance. The product is designed for everyday drivers rather than mechanics, while still offering credible maintenance recommendations, likely repair causes, recall visibility, and insights informed by make/model history.

The first version should feel trustworthy, practical, and easy to use in stressful situations such as a check engine light appearing unexpectedly. The app should explain what the car may be trying to say, how urgent the issue appears to be, what common causes are, and what next steps the driver should consider.

## Product Goals

- Let users connect to a supported OBD-II scanner over Wi-Fi and run a scan directly inside the app.
- Translate raw diagnostic trouble codes into plain English.
- Provide helpful next-step guidance, including urgency, likely causes, and maintenance recommendations.
- Support user accounts and saved vehicle history in the first release.
- Support adaptive layouts for iPhone and iPad from the start.
- Integrate public and partner APIs for recalls and manufacturer information where available.
- Gracefully fall back when a manufacturer-specific data source is unavailable.
- Design the scanner compatibility layer so the app can expand beyond any single scanner family over time.

## Non-Goals for Initial Release

- Replacing a professional mechanic or guaranteeing a root cause diagnosis.
- Full shop-grade live telemetry, tuning, coding, or advanced service workflows.
- Guaranteed OEM coverage for every brand at launch.
- Building a marketplace for repair shops or service scheduling in the first release.

## Target Users

- Everyday drivers who see a warning light and want a fast, understandable explanation.
- Multi-vehicle households that want scan history and recall awareness in one place.
- Drivers who want more confidence before deciding whether to keep driving, monitor the issue, or seek service.

## Product Positioning

MotorMind should present itself as a trusted assistant for understanding vehicle health. It should not feel like a cold mechanic utility or an enthusiast-only scanner tool. The brand promise is that MotorMind turns intimidating diagnostic output into understandable guidance and practical next steps.

Working product line:

> MotorMind helps you understand your car in plain English.

## Core User Journey

1. User creates an account or signs in.
2. User adds a vehicle manually or by VIN if available.
3. User connects to a compatible Wi-Fi scanner.
4. User starts a scan in the app.
5. App retrieves diagnostic data and decodes any trouble codes.
6. App presents plain-English explanations, urgency guidance, likely causes, and recommended next steps.
7. App enriches results with recall and manufacturer data when available.
8. App saves the scan to vehicle history for future review and trend tracking.

## Experience Principles

- Favor clarity over technical density.
- Distinguish clearly between known facts and inferred recommendations.
- Use calm, confidence-building language during potentially stressful moments.
- Offer strong value even when internet connectivity or OEM data is limited.
- Preserve room for future depth without overwhelming first-time users.

## Platform and Layout Strategy

MotorMind should launch as a universal SwiftUI app supporting iPhone and iPad.

### iPhone

- Guided, linear flows for onboarding, scanner connection, and scan results.
- Strong emphasis on plain-language summaries and clear urgency messaging.
- One primary task per screen to reduce confusion.

### iPad

- Adaptive split-view or multi-column layouts where useful.
- Side-by-side presentation of vehicle list, scan summaries, and code details.
- Better support for browsing history and comparing past scan sessions.

## Feature Scope for Version 1

### Included

- User accounts
- Saved vehicles
- Vehicle scan history
- Wi-Fi scanner connection flow
- Live code scan in-app
- Trouble code decoding
- Plain-English explanations
- Likely causes and maintenance recommendations
- Recall lookups using public or partner APIs where available
- Manufacturer-specific enrichment where available
- Honest fallback behavior when enrichment data is missing

### Deferred

- Bluetooth scanner support unless it naturally fits the same architecture later
- Appointment booking with repair providers
- Direct parts ordering
- Community forums or user-generated advice
- Deep mechanic workflows such as bidirectional commands or specialized testing

## System Architecture

The recommended architecture is a hybrid consumer app with a modular scanner core and cloud enrichment.

### Client Responsibilities

The iOS app should handle:

- onboarding and account entry
- vehicle management
- Wi-Fi scanner setup and connection
- scanner session lifecycle
- command dispatch and response parsing
- local diagnostic decoding and immediate result presentation
- caching of recent scans
- offline-friendly fallback behavior

### Backend Responsibilities

The backend should handle:

- authentication and account management
- vehicle and scan history persistence
- diagnostic explanation enrichment
- likely-cause and recommendation logic
- recall lookup integration
- OEM/manufacturer connectors
- future analytics based on make/model historical trends

### Why This Split

This architecture keeps the scan experience responsive on-device while placing dynamic, integration-heavy, and evolving content in the backend. It also allows recommendation quality and enrichment logic to improve without requiring a full app release for every update.

## Scanner Connectivity Architecture

The scanner layer should be designed for expansion rather than hard-coded to a single family.

### Proposed Modules

- `ScannerTransport`
  - Establishes and manages network transport over Wi-Fi.
- `ScannerSession`
  - Owns connection state, retries, timeouts, and request sequencing.
- `ScannerProfileDetector`
  - Identifies expected device behavior and selects a compatibility strategy.
- `OBDCommandCodec`
  - Encodes requests and parses responses for supported OBD-II commands.
- `ScannerCompatibilityAdapter`
  - Normalizes quirks across generic and vendor-specific scanners.
- `DiagnosticDecoder`
  - Maps raw code data to normalized application entities.

### Compatibility Strategy

- Start with practical support for common Wi-Fi OBD-II devices.
- Avoid naming the product around any one scanner protocol or vendor.
- Keep compatibility profiles modular so new scanner behaviors can be introduced without rewriting the app’s domain logic.
- Log enough compatibility metadata to help improve support over time.

## Core Application Modules

### Onboarding

- Introduces the value proposition.
- Explains supported scanner types and Wi-Fi setup expectations.
- Sets expectations around diagnostic guidance versus guaranteed repair diagnosis.

### Garage

- Displays saved vehicles.
- Shows recent scan summaries.
- Surfaces outstanding recall or issue patterns.

### Scanner Connect

- Guides users through connecting to their scanner.
- Explains common connection issues in simple language.
- Shows clear status states such as connecting, connected, scanning, and failed.

### Scan Results

- Groups codes by severity or urgency.
- Gives drivers an immediate summary before showing deeper detail.
- Uses labels such as:
  - safe to monitor
  - needs attention soon
  - drive carefully
  - stop and inspect

### Code Detail

- Provides the code name and plain-English description.
- Separates confirmed meaning from possible causes.
- Lists likely maintenance recommendations.
- Explains when professional service is advisable.
- Includes make/model trend context where available.

### Recall Center

- Shows recall matches based on VIN or saved vehicle details.
- Explains when data is partial or currently unavailable.
- Links future OEM-specific sources when available.

### History

- Stores prior scan sessions.
- Helps users see repeated or persistent issues.
- Supports cleared-versus-returned code tracking.

### Profile

- Manages account details, vehicles, preferences, and notification settings.

## Data Flow

1. App starts a scanner session over Wi-Fi.
2. Compatibility detection selects the best scanner behavior profile.
3. App requests VIN when available.
4. App requests stored and pending diagnostic trouble codes.
5. App decodes raw responses into normalized diagnostic entities.
6. App displays immediate local results so the user is not blocked by the network.
7. App sends scan context to backend services for enrichment.
8. Backend returns explanations, likely causes, recommendations, recall matches, and OEM-specific context where available.
9. App merges enrichment with local scan data and stores the result locally and in the user account history.

## Domain Model

Initial entities should include:

- `User`
- `Vehicle`
- `ScannerDevice`
- `ScanSession`
- `DiagnosticCode`
- `CodeExplanation`
- `MaintenanceRecommendation`
- `RecallRecord`
- `OEMEnrichmentRecord`

## Recommendation Model

MotorMind should explicitly separate three classes of information:

### Confirmed Information

- Trouble code returned by the vehicle
- Known code description
- Recall records matched through supported sources

### Inferred Guidance

- Likely causes
- Maintenance recommendations
- severity/urgency assessment
- historic make/model trend observations

### Safety Framing

- The app should not state certainty when it only has probability.
- The app should avoid presenting repair advice as a guarantee.
- The app should use careful wording for safety-critical situations.

## External Integrations

### Required at Launch

- authentication and persistence backend
- recall lookup API, likely NHTSA/public-source based first
- diagnostic enrichment service

### Conditional at Launch

- OEM/manufacturer information providers where accessible through public, partner, or licensed interfaces

### Graceful Fallback Rules

- If the scanner connects but enrichment is unavailable, still provide local code decoding.
- If VIN cannot be retrieved, allow manual vehicle confirmation.
- If recall data is unavailable, state that coverage is limited right now for this vehicle.
- If OEM-specific content is missing, continue with generic recommendations rather than failing the experience.

## Error Handling

### Scanner Not Found

- Show step-by-step guidance for Wi-Fi setup.
- Show a compatibility checklist.
- Let the user retry without losing vehicle context.

### Scanner Connected but Unresponsive

- Retry with alternate profiles.
- Show understandable troubleshooting language.
- Record compatibility telemetry for future tuning.

### VIN Unavailable

- Let the user select or confirm vehicle details manually.

### No Internet Connectivity

- Continue with local code meaning and save the scan for later enrichment.

### API Failure

- Present partial data rather than a hard-stop error.
- Clearly label which enrichment sources are unavailable.

### Ambiguous Repair Guidance

- Label output as likely or possible causes.
- Recommend professional diagnosis when confidence is low.

## Trust, Safety, and Messaging

- The app should feel confident but not overstate certainty.
- High-risk messages should be phrased conservatively.
- Recommendations should explain why the app is suggesting an action.
- The UI should make it easy to distinguish:
  - what the car reported
  - what MotorMind interprets
  - what the user should consider doing next

## Analytics and Learning Opportunities

Future iterations can improve MotorMind by incorporating:

- recurring issue detection for a specific vehicle
- fleet or household comparison patterns
- aggregated make/model historical trend analysis
- outcome feedback loops such as "issue confirmed by mechanic"

These should influence architecture, but not overload the first release with speculative complexity.

## Testing Strategy

### Unit Tests

- OBD command encoding and parsing
- scanner profile detection
- diagnostic decoder behavior
- recommendation transformation logic

### Integration Tests

- mocked scanner session flows
- VIN retrieval success and failure flows
- scan-to-enrichment pipeline behavior
- persistence and history sync behavior

### UI Tests

- onboarding flow
- scanner connection flow
- primary scan journey
- result detail presentation
- history browsing on iPhone and iPad layouts

### Contract Tests

- recall API response normalization
- OEM connector fallback behavior
- backend response schema validation

## Risks

- Scanner compatibility variance may be larger than expected.
- OEM data availability may differ significantly by brand.
- Driver trust can be damaged by overconfident wording or thin explanations.
- Network-dependent enrichment can feel unreliable unless the offline story is strong.

## Open Product Decisions for Planning

- Which authentication provider and backend stack to use
- Whether to include VIN barcode/photo capture in version 1 or defer
- Which subset of live vehicle data beyond DTCs, if any, should appear in the first release
- Which recall and OEM APIs are feasible for launch and which require later licensing work

## Recommended Next Step

Translate this design into an implementation plan that breaks work into:

- app foundation and navigation
- scanner connectivity core
- diagnostic decoding domain
- backend and account services
- enrichment and recall integrations
- adaptive SwiftUI experience
- testing and rollout milestones
