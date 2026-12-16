#include "flutter_window.h"

#include <optional>

#include "generated_plugin_registrant.h"
#include "notices.h"

namespace {
constexpr const wchar_t kKey[] = L"Software\\TalqinApp\\Talqin";
constexpr const wchar_t kPlace[] = L"WindowPlace";
constexpr int kMinWidth = 420, kMinHeight = 560;  // logical pixels
}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      flutter_controller_->engine()->messenger(), "talqin/window",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler([this](const auto& call, auto result) {
    if (call.method_name() == "front") {
      if (::IsIconic(GetHandle())) ::ShowWindow(GetHandle(), SW_RESTORE);
      ::SetForegroundWindow(GetHandle());
      return result->Success();
    }
    if (call.method_name() == "notices") {
      MakeNoticesKnown();
      return result->Success();
    }
    const auto* full = std::get_if<bool>(call.arguments());
    if (call.method_name() != "fullscreen" || !full) return result->NotImplemented();
    SetFullScreen(*full);
    result->Success();
  });

  flutter_controller_->engine()->SetNextFrameCallback([this]() { RestorePlace(); });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::SetFullScreen(bool full) {
  HWND window = GetHandle();
  if (full == full_screen_ || !window) return;
  if (full) {
    MONITORINFO screen = {sizeof(MONITORINFO)};
    if (!::GetWindowPlacement(window, &placement_) ||
        !::GetMonitorInfo(::MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST), &screen)) {
      return;
    }
    full_screen_ = true;
    style_ = ::GetWindowLongPtr(window, GWL_STYLE);
    ::SetWindowLongPtr(window, GWL_STYLE, style_ & ~WS_OVERLAPPEDWINDOW);
    const RECT& r = screen.rcMonitor;
    ::SetWindowPos(window, HWND_TOP, r.left, r.top, r.right - r.left, r.bottom - r.top,
                   SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
  } else {
    full_screen_ = false;
    ::SetWindowLongPtr(window, GWL_STYLE, style_);
    ::SetWindowPlacement(window, &placement_);
    ::SetWindowPos(window, nullptr, 0, 0, 0, 0,
                   SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
  }
}

void FlutterWindow::RestorePlace() {
  HWND window = GetHandle();
  WINDOWPLACEMENT place = {};
  DWORD size = sizeof(place);
  // where it was, unless that screen is gone; the first time: the whole screen's room
  if (::RegGetValueW(HKEY_CURRENT_USER, kKey, kPlace, RRF_RT_REG_BINARY, nullptr, &place, &size) == ERROR_SUCCESS &&
      size == sizeof(place) && place.length == sizeof(place) &&
      ::MonitorFromRect(&place.rcNormalPosition, MONITOR_DEFAULTTONULL)) {
    place.showCmd = place.showCmd == SW_SHOWMAXIMIZED ? SW_SHOWMAXIMIZED : SW_SHOWNORMAL;
    ::SetWindowPlacement(window, &place);
  } else {
    ::ShowWindow(window, SW_SHOWMAXIMIZED);
  }
}

void FlutterWindow::SavePlace() {
  WINDOWPLACEMENT place = placement_;  // in full screen: the one before it
  if (!full_screen_ && !::GetWindowPlacement(GetHandle(), &place)) return;
  ::RegSetKeyValueW(HKEY_CURRENT_USER, kKey, kPlace, REG_BINARY, &place, sizeof(place));
}

void FlutterWindow::OnDestroy() {
  if (flutter_controller_) {
    channel_ = nullptr;
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_CLOSE:
      SavePlace();
      break;
    case WM_GETMINMAXINFO: {
      const double scale = ::GetDpiForWindow(hwnd) / 96.0;
      auto* info = reinterpret_cast<MINMAXINFO*>(lparam);
      info->ptMinTrackSize = {static_cast<LONG>(kMinWidth * scale), static_cast<LONG>(kMinHeight * scale)};
      return 0;
    }
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
