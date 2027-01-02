<p align="center"><img src="docs/icon.png" width="96" alt=""></p>
<h1 align="center">Phone Clipboard Island</h1>
<p align="center">Copy on your iPhone or iPad, paste on your Windows PC. And back.</p>
<p align="center"><b>English</b> · <a href="README.uk.md">Українська</a></p>

<p align="center"><img src="docs/island.png" width="560" alt="A black island at the top of the screen shows the text that arrived from the phone"></p>

Apple devices share a clipboard with each other, but not with Windows. This small app fixes that over your home Wi-Fi: no account, no subscription, no third-party server. When something arrives, an animated island drops down from the top of the screen.

## What it does

- Sends **text and photos** both ways between iPhone/iPad and Windows
- Sends **large files, videos and many photos at once** through a page in Safari
- Shows an **animated island**; click a photo in it to open the photo. You can turn the island off if you do not need it
- Lets you **customize the island**: built-in figures, your own pictures and GIFs, favorites that take turns, any color
- Speaks **11 languages**: Ukrainian, English, Polish, German, Italian, Spanish, French, Turkish, Georgian, Japanese, Chinese
- Runs quietly next to the clock and can start with Windows

There is no iOS app to install. The phone side uses Apple's built-in Shortcuts app, so sending takes one tap after copying.

| Figures | Colors |
|---|---|
| ![Figures page](docs/figures.png) | ![Colors page](docs/colors.png) |

## Install

You need Windows 11 (or Windows 10 with updates) and an iPhone or iPad on the same Wi-Fi.

1. Download the ZIP from **Releases** and unpack it to a folder where it can stay, for example `Documents`. Do not use `Program Files`: the app keeps its settings next to itself.
2. Run `PhoneClipboardIsland.exe`. The **Guide** page opens.
3. Press **Allow access** and confirm the Windows prompt.
4. Follow the steps on the same page to create two shortcuts on your phone. Your address and key are already filled in there.

> Windows may warn about an unknown publisher, because the app is not signed with a paid certificate. The source code is in this repository, and you can build the app yourself.

## Shortcuts on the phone

The app shows your real address and key. In the examples below the address is `192.168.1.20`.

**To PC**

1. Add **Get Clipboard**.
2. Add **Get Contents of URL** with `http://192.168.1.20:8765/set`.
3. Expand it: method **POST**, header `X-Key` with your key as the value.
4. Request body: **File**, and choose the **Clipboard** variable as the file.
5. Add **Show Notification** to see the PC's reply.

**From PC**

1. Add **Get Contents of URL** with `http://192.168.1.20:8765/get`, method **GET**, and the same `X-Key` header.
2. Add **Copy to Clipboard**.

Add both to the Home Screen. On an iPhone you can also run one with Back Tap: Settings → Accessibility → Touch → Back Tap.

## Large files and many photos at once

This needs no extra shortcuts, only a page in the phone's browser.

1. On the app's Guide page, copy the address of the Files page, run "From PC" on the phone and paste it into Safari. Bookmark the page.
2. **To the PC:** tap "Choose photos or files" and pick as many as you like. When they have arrived, press Ctrl+V in any folder on the PC. A copy stays in "Received files".
3. **To the phone:** copy files or a folder on the PC (Ctrl+C) and tap "Refresh" on the page, then "Download all". Several files, up to 2 GB together, can be downloaded as one ZIP.

Keep the page open and the screen on during a transfer: iOS pauses pages in the background. The bookmark contains your key, so do not send it to anyone.

## If it does not connect

- The phone and the PC must be on the same Wi-Fi, not a guest network. Turn off VPN on the phone.
- In Windows settings the network must be **Private**.
- On the phone: Settings → Privacy & Security → Local Network → turn on **Shortcuts**.
- Open `http://<your PC address>:8765/` in Safari. If you see a reply, the connection works and the problem is in the shortcut.
- Routers sometimes give the PC a new address. Compare it with the one on the **Connection** page, or reserve the address in your router.
- `log.txt` in the app folder records connections, but never what you copied. The previous log is kept as `log.old.txt`.

## Privacy and security

- Data goes directly between your devices. Nothing is sent to the internet.
- **The connection is not encrypted** (plain HTTP). Use the app only on a home network you trust, never on public Wi-Fi.
- Every request needs your key, which is created on first launch. Do not share it or show it in screenshots.
- **Allow access** opens one port (8765) for devices on your private network only. If Windows had earlier blocked incoming connections for `powershell.exe`, that block is switched off.
- To help the phone find the PC, the app pings devices on your network: known ones every 10 seconds, the whole local network every 5 minutes. It scans only networks that Windows treats as private.
- Received programs and documents are marked as coming from another device, so Windows warns you before running them.
- If someone learned your key, quit the app, delete `key.txt` and start it again: a new key is created. Then update the shortcuts and the bookmark.
- Received photos and files are saved in the app folder. Delete the ones you do not need. The Files page shows only what you copied on the PC yourself.

## Limits

- The shortcuts send one item at a time: text or a photo up to 40 MB. Text loses its formatting. Use the Files page for everything else.
- HEIC photos open only if Windows has the HEIF and HEVC codecs.
- The PC must be on, with the app running.
- Translations were made without native speakers, and the Georgian one needs a check most of all. Corrections are welcome: all texts are in `src/languages.txt`.

## Build it yourself

The app is written in PowerShell and WPF, with a tiny C# launcher. Everything needed is already in Windows:

```powershell
powershell -ExecutionPolicy Bypass -File build.ps1
```

The result appears in `dist`.

## Remove it

Turn off **Start with Windows** on the Connection page, quit the app and delete its folder. To remove the firewall rule, run this as administrator:

```powershell
Remove-NetFirewallRule -DisplayName "PhoneClipboard 8765"
```

## License

[MIT](LICENSE). Made with help from Claude and ChatGPT.

Not affiliated with Apple or Microsoft. iPhone, iPad and Windows are trademarks of their owners.
