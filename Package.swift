// swift-tools-version: 5.9
import PackageDescription

// The phone mic's echo canceller: WebRTC's AEC3 (ios/Packages/EchoCanceller, see its README).
let echoCancellerHeaderPaths = ["third_party/webrtc", "third_party/abseil-cpp"]
let echoCancellerDefines: [(name: String, value: String?, platforms: [Platform]?)] = [
  ("WEBRTC_POSIX", nil, nil),
  ("WEBRTC_MAC", nil, [.iOS, .macOS]),
  ("WEBRTC_IOS", nil, [.iOS]),
  ("WEBRTC_LINUX", nil, [.linux]),
  ("WEBRTC_APM_DEBUG_DUMP", "0", nil),
  ("RTC_DISABLE_LOGGING", nil, nil),
  ("MENTRA_AEC_GENERIC_X86", nil, nil),
]
let echoCancellerCSettings: [CSetting] =
  echoCancellerHeaderPaths.map { CSetting.headerSearchPath($0) }
    + echoCancellerDefines.map { define -> CSetting in
      CSetting.define(define.name, to: define.value, define.platforms.map { BuildSettingCondition.when(platforms: $0) })
    }
let echoCancellerCxxSettings: [CXXSetting] =
  echoCancellerHeaderPaths.map { CXXSetting.headerSearchPath($0) }
    + echoCancellerDefines.map { define -> CXXSetting in
      CXXSetting.define(define.name, to: define.value, define.platforms.map { BuildSettingCondition.when(platforms: $0) })
    }

let package = Package(
  name: "MentraBluetoothSDK",
  platforms: [
    .iOS("15.1"),
    .macOS(.v13)
  ],
  products: [
    .library(
      name: "MentraBluetoothSDK",
      targets: ["MentraBluetoothSDK"]
    )
  ],
  targets: [
    .target(
      name: "MentraBluetoothSDK",
      dependencies: [
        "MentraBluetoothSDKCoreObjC",
        "MentraEchoCanceller"
      ],
      path: "ios/Source",
      resources: [
        .process("PrivacyInfo.xcprivacy")
      ]
    ),
    .target(
      name: "MentraBluetoothSDKCoreObjC",
      path: "ios/Packages/CoreObjC",
      publicHeadersPath: "include",
      cSettings: [
        .headerSearchPath(".")
      ]
    ),
    .target(
      name: "MentraEchoCanceller",
      path: "ios/Packages/EchoCanceller",
      exclude: [
        "README.md",
        "third_party/webrtc/LICENSE",
        "third_party/webrtc/PATENTS",
        "third_party/abseil-cpp/LICENSE",
        "third_party/abseil-cpp/absl/numeric/int128_have_intrinsic.inc",
        "third_party/abseil-cpp/absl/numeric/int128_no_intrinsic.inc",
      ],
      sources: ["src", "third_party/webrtc", "third_party/abseil-cpp"],
      publicHeadersPath: "include",
      cSettings: echoCancellerCSettings,
      cxxSettings: echoCancellerCxxSettings
    )
  ],
  cxxLanguageStandard: .cxx17
)
