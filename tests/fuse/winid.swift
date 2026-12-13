// Print the window number of the first normal window owned by process <pid>.
// Used by run_fuse.sh so that screencapture can grab Fuse's window alone,
// even when other windows cover it.   Usage: winid <pid>
import CoreGraphics
import Foundation
let pid = Int32(CommandLine.arguments[1])!
let l = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as! [[String:Any]]
for w in l {
  if (w[kCGWindowOwnerPID as String] as? Int32) == pid, (w[kCGWindowLayer as String] as? Int) == 0,
     let b = w[kCGWindowBounds as String] as? [String:Any], (b["Height"] as? Double ?? 0) > 200 {
    print(w[kCGWindowNumber as String] as! Int); break
  }
}
