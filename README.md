# GitHub Release Variant

Folder layout:

- `setup\bootstrap-installer.ps1`
- `setup\bootstrap-config.json`
- `scripts\bootstrap-common.ps1`
- `scripts\prepare-package.ps1`
- `out\`

Generate the GitHub upload package:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup\github-release\scripts\prepare-package.ps1
```

Upload these to a GitHub Release:

- `out\deskcs-hub-lite-win32-x64-1.0.0.zip`
- `out\deskcs-hub-lite-win32-x64-1.0.0.zip.sha256`

Then replace `packageUrl` in `setup\bootstrap-config.json`.
