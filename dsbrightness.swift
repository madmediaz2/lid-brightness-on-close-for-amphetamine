import Foundation
import CoreGraphics

typealias SetFn = @convention(c) (CGDirectDisplayID, Float) -> Int32
typealias GetFn = @convention(c) (CGDirectDisplayID, UnsafeMutablePointer<Float>) -> Int32

guard let handle = dlopen("/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices", RTLD_NOW) else {
    FileHandle.standardError.write("failed to load DisplayServices\n".data(using: .utf8)!)
    exit(1)
}
guard let setSym = dlsym(handle, "DisplayServicesSetBrightness"),
      let getSym = dlsym(handle, "DisplayServicesGetBrightness") else {
    FileHandle.standardError.write("failed to find symbols\n".data(using: .utf8)!)
    exit(1)
}
let setBrightness = unsafeBitCast(setSym, to: SetFn.self)
let getBrightness = unsafeBitCast(getSym, to: GetFn.self)

let displayID = CGMainDisplayID()
let args = CommandLine.arguments

if args.count > 1 {
    guard let val = Float(args[1]) else {
        FileHandle.standardError.write("invalid brightness value\n".data(using: .utf8)!)
        exit(1)
    }
    let clamped = max(0.0, min(1.0, val))
    let result = setBrightness(displayID, clamped)
    exit(result == 0 ? 0 : 1)
} else {
    var b: Float = 0
    let result = getBrightness(displayID, &b)
    if result == 0 {
        print(b)
        exit(0)
    } else {
        exit(1)
    }
}
