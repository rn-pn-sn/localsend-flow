#include "flow_clipboard_notice.h"

#include <windows.h>
#include <mmsystem.h>

#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <string>

namespace {

constexpr wchar_t kWindowClass[] = L"FlowClipboardNotice";
constexpr UINT_PTR kTimerId = 1;
constexpr UINT kTimeoutMs = 4000;

HWND g_hwnd = nullptr;
std::wstring g_text;
HFONT g_font = nullptr;
UINT g_dpi = 96;
bool g_class_registered = false;

std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> g_channel;

std::wstring Utf8ToWide(const std::string& utf8) {
  if (utf8.empty()) {
    return L"";
  }
  const int size = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, utf8.data(),
                                        static_cast<int>(utf8.size()), nullptr, 0);
  if (size <= 0) {
    return L"";
  }
  std::wstring wide(size, L'\0');
  MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, utf8.data(),
                      static_cast<int>(utf8.size()), wide.data(), size);
  return wide;
}

void DestroyNoticeWindow() {
  if (g_hwnd != nullptr) {
    DestroyWindow(g_hwnd);
  }
}

LRESULT CALLBACK NoticeWndProc(HWND hwnd, UINT message, WPARAM wparam, LPARAM lparam) {
  switch (message) {
    case WM_TIMER:
      DestroyNoticeWindow();
      return 0;
    case WM_PAINT: {
      PAINTSTRUCT ps;
      HDC hdc = BeginPaint(hwnd, &ps);
      RECT rc;
      GetClientRect(hwnd, &rc);
      HBRUSH brush = CreateSolidBrush(RGB(32, 32, 32));
      FillRect(hdc, &rc, brush);
      DeleteObject(brush);
      SetBkMode(hdc, TRANSPARENT);
      SetTextColor(hdc, RGB(255, 255, 255));
      HGDIOBJ previous = g_font == nullptr ? nullptr : SelectObject(hdc, g_font);
      RECT text = rc;
      const int pad = MulDiv(16, static_cast<int>(g_dpi), 96);
      text.left += pad;
      text.right -= pad;
      text.top += pad;
      text.bottom -= pad;
      DrawTextW(hdc, g_text.c_str(), -1, &text, DT_LEFT | DT_WORDBREAK | DT_NOPREFIX | DT_END_ELLIPSIS);
      if (previous != nullptr) {
        SelectObject(hdc, previous);
      }
      EndPaint(hwnd, &ps);
      return 0;
    }
    case WM_DESTROY:
      KillTimer(hwnd, kTimerId);
      if (g_font != nullptr) {
        DeleteObject(g_font);
        g_font = nullptr;
      }
      g_hwnd = nullptr;
      return 0;
  }
  return DefWindowProcW(hwnd, message, wparam, lparam);
}

void EnsureWindowClass() {
  if (g_class_registered) {
    return;
  }
  WNDCLASSEXW window_class = {};
  window_class.cbSize = sizeof(window_class);
  window_class.lpfnWndProc = NoticeWndProc;
  window_class.hInstance = GetModuleHandleW(nullptr);
  window_class.hCursor = LoadCursor(nullptr, IDC_ARROW);
  window_class.lpszClassName = kWindowClass;
  RegisterClassExW(&window_class);
  g_class_registered = true;
}

void PlaceNotice(HWND hwnd) {
  RECT work{};
  if (!SystemParametersInfoW(SPI_GETWORKAREA, 0, &work, 0)) {
    return;
  }
  RECT rc{};
  GetWindowRect(hwnd, &rc);
  const int width = rc.right - rc.left;
  const int height = rc.bottom - rc.top;
  const int margin = MulDiv(16, static_cast<int>(g_dpi), 96);
  SetWindowPos(hwnd, HWND_TOPMOST, work.right - width - margin, work.bottom - height - margin, 0, 0,
               SWP_NOSIZE | SWP_NOACTIVATE | SWP_SHOWWINDOW);
}

void ShowNotice(const std::string& utf8) {
  g_text = Utf8ToWide(utf8);
  g_dpi = GetDpiForSystem();
  EnsureWindowClass();
  if (g_hwnd == nullptr) {
    const int width = MulDiv(440, static_cast<int>(g_dpi), 96);
    const int height = MulDiv(88, static_cast<int>(g_dpi), 96);
    g_hwnd = CreateWindowExW(WS_EX_NOACTIVATE | WS_EX_TOPMOST | WS_EX_TOOLWINDOW, kWindowClass, L"", WS_POPUP, 0, 0,
                             width, height, nullptr, nullptr, GetModuleHandleW(nullptr), nullptr);
    if (g_hwnd == nullptr) {
      return;
    }
    g_font = CreateFontW(-MulDiv(16, static_cast<int>(g_dpi), 96), 0, 0, 0, FW_NORMAL, FALSE, FALSE, FALSE, DEFAULT_CHARSET,
                         OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS, CLEARTYPE_QUALITY, DEFAULT_PITCH | FF_DONTCARE, L"Segoe UI");
  }
  PlaceNotice(g_hwnd);
  ShowWindow(g_hwnd, SW_SHOWNOACTIVATE);
  InvalidateRect(g_hwnd, nullptr, TRUE);
  SetTimer(g_hwnd, kTimerId, kTimeoutMs, nullptr);
  PlaySoundW(L"Notification.Default", nullptr, SND_ALIAS | SND_ASYNC);
}

}  // namespace

void RegisterFlowClipboardNotice(flutter::BinaryMessenger* messenger) {
  g_channel = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, "org.localsend.localsend_flow/clipboard_notice", &flutter::StandardMethodCodec::GetInstance());
  g_channel->SetMethodCallHandler([](const flutter::MethodCall<flutter::EncodableValue>& call,
                                     std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
    if (call.method_name() != "show") {
      result->NotImplemented();
      return;
    }
    const auto* text = std::get_if<std::string>(call.arguments());
    if (text == nullptr) {
      result->Error("INVALID_ARGUMENT", "Expected a string", flutter::EncodableValue());
      return;
    }
    ShowNotice(*text);
    result->Success();
  });
}

void ResetFlowClipboardNotice() {
  g_channel.reset();
  DestroyNoticeWindow();
}
