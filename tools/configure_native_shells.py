#!/usr/bin/env python3
"""Idempotent branding/orientation of Flutter-created native platform shells."""
from pathlib import Path
root=Path(__file__).resolve().parents[1]/'flutter_app'
manifest=root/'android/app/src/main/AndroidManifest.xml'
if manifest.exists():
    text=manifest.read_text('utf-8')
    text=text.replace('android:label="query_kabayan"', 'android:label="Query, Kabayan!"')
    if 'android:screenOrientation="landscape"' not in text:
        text=text.replace('<activity\n', '<activity\n            android:screenOrientation="landscape"\n',1)
    manifest.write_text(text,'utf-8')
    print('Android: application label and landscape orientation set')
windows=root/'windows/runner/main.cpp'
if windows.exists():
    text=windows.read_text('utf-8').replace('L"query_kabayan"', 'L"Query, Kabayan!"')
    windows.write_text(text,'utf-8')
    print('Windows: window title set')
