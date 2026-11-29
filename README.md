<!-- Header -->

<p align="center">
  <img src="assets/costumes/splash/logoTransparent.png" alt="GAMMAGLYPH">
  <br>
  <a href="https://github.com/OmgRod/GAMMAGLYPH/actions">
    <img src="https://img.shields.io/github/actions/workflow/status/OmgRod/GAMMAGLYPH/build.yml" alt="GitHub Actions Build Status">
  </a>
  <a href="https://github.com/OmgRod/GAMMAGLYPH/blob/main/LICENSE">
    <img src="https://img.shields.io/github/license/OmgRod/GAMMAGLYPH" alt="License">
  </a>
  <a href="https://github.com/OmgRod/GAMMAGLYPH/graphs/contributors">
    <img src="https://img.shields.io/github/contributors/OmgRod/GAMMAGLYPH" alt="Contributors">
  </a>
</p>

<!-- Main content -->

**GAMMAGLYPH** is a *DELTARUNE* fight simulator written in Haxe.

> THIS GAME WAS MADE FOR THE ["SO BAD IT'S GOOD JAM 2026"](https://itch.io/jam/sbigjam2026).

## Building & Testing

### Prerequisites

Make sure you have [Haxe](https://haxe.org/) and [hmm](https://lib.haxe.org/p/hmm/) (Haxe Module Manager) installed.

### 1. Install Dependencies

Run the following in the project root to install the required Haxe libraries from `hmm.json`:

```bash
hmm install
```

### 2. Set Up Lime (if this is your first install)

If you haven't configured Lime or a specific target platform yet, run `lime setup` before compiling:

```bash
lime setup
```

You can also run `lime setup <target>` for a specific platform (such as `windows`, `mac`, `linux`, `android`, `ios`, or `html5`). How setup works depends on the target:

* **Desktop (`windows`, `mac`, `linux`):** Helps install or configure native C++ build tools and dependencies needed to compile native executables (such as Visual Studio/MSVC on Windows, Xcode Command Line Tools on macOS, or GCC/Clang and system dev packages on Linux).
* **Mobile (`android`, `ios`):** Prompts you to install or point to mobile SDKs and toolchains (such as the Android SDK/NDK and Java on Android, or Xcode on macOS for iOS builds).
* **Web (`html5`):** Compiles to JavaScript/HTML5 via Haxe and generally doesn't require heavy native SDKs beyond Lime itself and a browser to test in.

### 3. Compile & Run

Once dependencies are installed, test the game on your target platform with Lime:

```bash
lime test <target>
```

Common (supported) targets include:

* `windows`
* `mac`
* `linux`
* `android`
* `ios`
* `html5`
