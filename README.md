# TodoList

A small SwiftUI to-do list app for iOS 16+.

- Add tasks, tap to check them off, swipe to delete, and use Edit to reorder
- "Clear Done" removes completed tasks
- Animations: bouncy checkmarks with a confetti pop, an animated strikethrough, a progress bar, a confetti shower when every task is done, a shake when you try to add an empty task, and haptic feedback
- Tasks are saved on the device

## Getting the IPA

Each push to `main` runs the **Build unsigned IPA** GitHub Action. It builds the app
on a macOS runner without code signing and publishes `TodoList.ipa` as a
GitHub Release. Download it on your phone from the repo's **Releases** page and sign
it with your signer app.

The Xcode project is generated from `project.yml` by [XcodeGen](https://github.com/yonaskolb/XcodeGen).
To work on it locally on a Mac, run `brew install xcodegen && xcodegen generate`.
