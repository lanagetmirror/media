# Setting up your Windows PC

You need three tools to build and run the desktop player. This page tells you
how to check whether you already have each one, and what to install if not.

Everything below happens in **PowerShell**. To open it: press the Windows key,
type `PowerShell`, and press Enter.

## 1. Check what you already have

Copy and paste these lines into PowerShell, one at a time.

| Tool | Command to check | You have it if you see |
| --- | --- | --- |
| Git | `git --version` | `git version 2.x.x` |
| Flutter | `flutter --version` | `Flutter 3.50.x` (or newer) and `Dart 3.14` or newer |
| Visual Studio | `flutter doctor` | a green tick next to `Visual Studio - develop Windows apps` |

If a command says *"is not recognized as the name of a cmdlet"*, that tool is
missing. Install it with the steps below, then **close and reopen PowerShell**
before checking again.

## 2. Install what's missing

Install them in this order.

### Git

1. Download the installer from <https://git-scm.com/downloads/win> (64-bit).
2. Run it and keep every default option.
3. Check: `git --version`

### Visual Studio (not Visual Studio Code)

Flutter needs Microsoft's C++ compiler to build Windows apps. It comes with
Visual Studio. The free Community edition is fine.

1. Download **Visual Studio Community** from <https://visualstudio.microsoft.com/downloads/>.
2. In the installer, tick the workload **"Desktop development with C++"**.
   Leave its default components ticked. Nothing else is needed.
3. Install (it is several GB, so it takes a while).

If you already have Visual Studio, open the **Visual Studio Installer**, click
**Modify**, and make sure "Desktop development with C++" is ticked. Then click
**Update** if it offers one.

### Flutter SDK

1. Download the latest **stable** Flutter zip for Windows from
   <https://docs.flutter.dev/install/archive> (version 3.50 or newer).
2. Unzip it to `C:\dev\flutter`. Avoid `C:\Program Files`, because Flutter
   needs to write inside its own folder.
3. Add Flutter to your PATH so PowerShell can find it. Paste this once:

   ```powershell
   [Environment]::SetEnvironmentVariable("Path", [Environment]::GetEnvironmentVariable("Path", "User") + ";C:\dev\flutter\bin", "User")
   ```

4. Close and reopen PowerShell, then check: `flutter --version`

### Turn on Developer Mode

Flutter plugins on Windows need symbolic links, which Windows only allows in
Developer Mode. Paste `start ms-settings:developers` and switch on
**Developer Mode**.

## 3. Final check

Run:

```powershell
flutter doctor
```

You're ready when these three lines have a green tick:

- `Flutter (Channel stable, 3.50.x ...)`
- `Windows Version`
- `Visual Studio - develop Windows apps`

Lines about Android, Chrome or Android Studio can show a warning for now. You
only need those for the Android app later.

If something stays red, copy the whole `flutter doctor -v` output into the
project chat and we'll sort it out.
