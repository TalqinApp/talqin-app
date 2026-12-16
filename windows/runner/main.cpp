#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>
#include <shobjidl_core.h>

#include <cwchar>

#include "app_name.h"
#include "flutter_window.h"
#include "notices.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // How Windows knows the app: its reminders and its place in the taskbar (the installer's shortcut has the same id).
  ::SetCurrentProcessExplicitAppUserModelID(L"TalqinApp.Talqin");

  // The uninstaller (tool/windows/talqin.iss): the open one closed, the reminders it planned cancelled.
  if (::wcsstr(command_line, L"--forget")) {
    if (HWND open = ::FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW", kAppName)) {
      DWORD id = 0;
      ::GetWindowThreadProcessId(open, &id);
      HANDLE process = ::OpenProcess(SYNCHRONIZE, FALSE, id);
      ::PostMessageW(open, WM_CLOSE, 0, 0);
      if (process) {
        ::WaitForSingleObject(process, 8000);
        ::CloseHandle(process);
      }
    }
    ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
    ForgetNotices();
    ::CoUninitialize();
    return EXIT_SUCCESS;
  }

  // One window: opened again, the one already there comes to the front.
  ::CreateMutexW(nullptr, FALSE, L"TalqinApp.Talqin");
  if (::GetLastError() == ERROR_ALREADY_EXISTS) {
    if (HWND open = ::FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW", kAppName)) {
      if (::IsIconic(open)) ::ShowWindow(open, SW_RESTORE);
      ::SetForegroundWindow(open);
      return EXIT_SUCCESS;
    }
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 820);
  if (!window.Create(kAppName, origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}
