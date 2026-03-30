struct AppEnvironment: Equatable {
    var isSignedIn: Bool

    static var previewSignedOut: Self {
        Self(isSignedIn: false)
    }

    static var previewSignedIn: Self {
        Self(isSignedIn: true)
    }

    static func live() -> Self {
        Self(isSignedIn: false)
    }
}
