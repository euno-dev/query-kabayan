#!/usr/bin/env python3
"""Idempotent branding/orientation of Flutter-created native platform shells."""
from pathlib import Path
import sys

root = (Path(sys.argv[1]).resolve() if len(sys.argv) > 1
        else Path(__file__).resolve().parents[1] / 'flutter_app')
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
    runner = windows.parent
    (runner/'game_fullscreen.h').write_bytes((root/'tool/game_fullscreen.h').read_bytes())
    def insert_once(source, anchor, patch):
        if patch in source:
            return source
        if anchor not in source:
            raise ValueError(f'Unsupported Flutter Windows runner: missing {anchor}')
        return source.replace(anchor, patch + anchor, 1)
    include = '#include "game_fullscreen.h"\n'
    text = insert_once(text, '#include "flutter_window.h"', include)
    text = insert_once(text, '    ::TranslateMessage(&msg);', """    if (msg.message == WM_KEYDOWN &&
        (msg.wParam == VK_F11 || (msg.wParam == VK_ESCAPE && game_fullscreen::active))) {
      if (!(msg.lParam & (1L << 30))) game_fullscreen::Toggle(window.GetHandle());
      continue;
    }
""")
    handler = runner/'flutter_window.cpp'
    cpp = insert_once(handler.read_text('utf-8'), '#include "flutter_window.h"', include)
    cpp = insert_once(cpp, '  // Give Flutter, including plugins,', """  if (message == WM_SYSCOMMAND && (wparam & 0xfff0) == SC_MAXIMIZE) {
    game_fullscreen::Toggle(hwnd);
    return 0;
  }
""")
    handler.write_text(cpp, 'utf-8')
    windows.write_text(text,'utf-8')
    print('Windows: window title and fullscreen controls configured')
