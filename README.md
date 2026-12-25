# Nautilus Microsoft 365 Integration

[![Tests](https://github.com/kraljomir/nautilus-m365-integration/actions/workflows/tests.yml/badge.svg)](https://github.com/kraljomir/nautilus-m365-integration/actions/workflows/tests.yml) ![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)

Open personal OneDrive Word, Excel and PowerPoint documents directly from GNOME Files (Nautilus), in Microsoft Edge app-style windows. No separate upload, Graph application registration, background service or root privileges required for installation.

## Status

v1.0.0. Validated on Ubuntu 26.04.1 LTS with personal OneDrive and Microsoft Edge Default profile. Live tests covered DOCX, XLSX and PPTX, spaces and Unicode filenames, local and missing-file rejection, repeated installation and rollback to existing handlers. Alternate profiles, other distributions and clean-system rollback remain unverified.

## Requirements

- GNOME Files, GNOME Online Accounts and a working personal OneDrive GVfs mount.
- Microsoft Edge for Linux, signed into the same Microsoft account.
- System Python 3 with PyGObject/GIO, Zenity, xdg-utils and desktop-file-utils.

On Ubuntu, missing dependencies can be installed with:

```sh
sudo apt install python3-gi gir1.2-glib-2.0 zenity xdg-utils desktop-file-utils gvfs-backends
```

Install Edge separately using Microsoft's official distribution. Connect OneDrive through GNOME Settings > Online Accounts. Confirm you can browse your files in Nautilus.

## Install

If upgrading from RC1, uninstall RC1 using its original uninstaller first and verify the previous defaults with GIO.

From the extracted repository directory:

```sh
bash install.sh
```

For a different Edge profile:

```sh
bash install.sh 'Profile 1'
```

Find the profile directory using `edge://version` in the desired Edge profile. The installer sets user-level defaults for DOCX, XLSX and PPTX and records the previous effective defaults. It does not replace the original prototype's files. Re-running it changes the profile without replacing the saved defaults.

## Usage

Double-click an Office document in the OneDrive mount. The handler reads the GIO item identifier, derives a personal OneDrive document URL, and opens it in Edge using `--app=URL`. The existing cloud document is opened. Installed Office PWAs are optional and are not invoked by this project.

Local files are not uploaded automatically. Copy them to OneDrive yourself first. This avoids unintended cloud uploads.

## Troubleshooting

```sh
gio mount -l
~/.local/bin/nautilus-m365-open --print-url 'onedrive://ACCOUNT/PATH/FILE.xlsx'
gio mime application/vnd.openxmlformats-officedocument.spreadsheetml.sheet
```

GIO is authoritative for Nautilus; xdg-mime may disagree. The expected default is `nautilus-m365-excel.desktop`. The diagnostic URL contains account and document identifiers: redact it before posting issues. Do not post private documents or credentials. If the wrong account opens, rerun installation with the correct Edge profile directory.

## Uninstall

```sh
bash uninstall.sh
```

The uninstaller restores previously recorded effective defaults when the project is still the default, removes its launchers and handler, and removes its own entries from the standard user MIME lists. If there was no prior handler, the desktop may select a fallback. It does not promise byte-for-byte restoration of MIME configuration. It leaves other applications and cloud documents alone.

## How it works and limitations

The observed personal OneDrive GIO identifier format is two identical 16-character hexadecimal account identifiers followed by `!s` and a 32-character document GUID. The handler validates this format and constructs a `onedrive.live.com/personal/.../_layouts/15/Doc.aspx` URL. This is an observed implementation detail, not a supported Microsoft API contract. Microsoft or GVfs changes may break it. Other ID formats, business OneDrive, SharePoint and shared items are not supported or validated. Edge app-mode windows are not the same as installed PWA instances. This project is unofficial and is not affiliated with Microsoft or GNOME.

## Tests

```sh
python3 -m unittest discover -s tests -v
bash -n install.sh && bash -n uninstall.sh && bash -n mime-common.sh
```

The automated tests cover URL construction, supported extensions, invalid IDs and Unicode/percent encoding. CI does not exercise a live OneDrive mount.

## License

MIT (see LICENSE).

## Acknowledgments

Developed by Dragan Kraljevski ([@kraljomir](https://github.com/kraljomir)) in collaboration with ChatGPT by OpenAI. The project grew from a practical Ubuntu desktop integration problem through iterative coding, troubleshooting and real-world validation. Shared with the open-source community in the hope that others will find it useful.

## Screenshots

Real-world demonstration on Ubuntu 26.04.1 LTS with GNOME,
personal OneDrive and Microsoft Edge.

### OneDrive and Nautilus integration

The same Microsoft 365 documents are accessible through
OneDrive Online and the GNOME Files file manager.

![OneDrive Online](screenshots/01-onedrive.png)

![Nautilus integration](screenshots/02-nautilus.png)

### Microsoft Word Online

Double-click a DOCX file in Nautilus to open the original
OneDrive document in a dedicated Edge app-style window.

![Microsoft Word Online on Ubuntu](screenshots/03-word.png)

### Microsoft PowerPoint Online

Open and edit PowerPoint presentations directly from Nautilus.

![Microsoft PowerPoint Online on Ubuntu](screenshots/04-powerpoint.png)

### Microsoft Excel Online

Open Excel workbooks without launching a conventional
browser window or uploading another copy of the file.

![Microsoft Excel Online on Ubuntu](screenshots/05-excel.png)

All three applications use the existing Microsoft account
session in Edge. Changes are saved to the original OneDrive
documents.

