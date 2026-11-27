#pragma once

#include <windows.h>

// The game has one top-level window. Both the maximize button and F11 use
// the same transition, including on a secondary monitor.
namespace game_fullscreen {
inline WINDOWPLACEMENT placement = {};
inline LONG_PTR windowed_style = 0;
inline bool active = false;

inline void Toggle(HWND hwnd) {
  if (active) {
    active = false;
    SetWindowLongPtr(hwnd, GWL_STYLE, windowed_style);
    SetWindowPlacement(hwnd, &placement);
    SetWindowPos(hwnd, nullptr, 0, 0, 0, 0, SWP_FRAMECHANGED | SWP_NOZORDER |
                 SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
    return;
  }
  placement.length = sizeof(placement);
  MONITORINFO monitor = {};
  monitor.cbSize = sizeof(monitor);
  if (!GetMonitorInfo(MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST), &monitor) ||
      !GetWindowPlacement(hwnd, &placement)) return;
  windowed_style = GetWindowLongPtr(hwnd, GWL_STYLE);
  active = true;
  SetWindowLongPtr(hwnd, GWL_STYLE, windowed_style & ~WS_OVERLAPPEDWINDOW);
  const RECT& rect = monitor.rcMonitor;
  SetWindowPos(hwnd, HWND_TOP, rect.left, rect.top, rect.right - rect.left,
               rect.bottom - rect.top, SWP_FRAMECHANGED | SWP_NOOWNERZORDER);
}
}  // namespace game_fullscreen
