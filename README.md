# SportsHealthCangjieProject

HarmonyOS ArkUI (Cangjie) demo app.

## Build

```bash
python .agents/skills/harmonyos-build/build.py --project-root .
```

HAP output:

- `entry/build/default/outputs/default/entry-default-signed.hap`

## Install / Run (device)

```bash
"./hdc.bat" install "entry/build/default/outputs/default/entry-default-signed.hap"
"./hdc.bat" shell aa start -b com.example.sportshealthcangjieproject -a EntryAbility
```

## UI Smoke Test (device)

```bash
python .agents/skills/harmonyos-ui-inspect/ui_capture.py \
  --project . \
  --hap "entry/build/default/outputs/default/entry-default-signed.hap" \
  --out "ui_capture_output_smoke" \
  --reset-app \
  --scenario "ui_scenarios/smoke_all_tabs.json"
```

Notes:

- If `hdc` is not in PATH, the script auto-detects repo-local `hdc.bat`.
- UI capture outputs are generated under `ui_capture_output*` (ignored by git).
