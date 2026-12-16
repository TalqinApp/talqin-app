#include "notices.h"

#include <windows.h>

#include <winrt/Windows.Data.Xml.Dom.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Foundation.Collections.h>
#include <winrt/Windows.UI.Notifications.h>

#include <chrono>
#include <string>

namespace {
// the same id as in main.cpp, the installer and lib/data/reminders.dart
constexpr wchar_t kId[] = L"TalqinApp.Talqin";

constexpr wchar_t kActivator[] = L"{7c1f5a3e-52d4-4c0e-9d0b-3a6e8f21b7c4}";

void SetText(const std::wstring& key, const wchar_t* name, const std::wstring& text) {
  ::RegSetKeyValueW(HKEY_CURRENT_USER, key.c_str(), name, REG_SZ, text.c_str(),
                    static_cast<DWORD>((text.size() + 1) * sizeof(wchar_t)));
}

// The icon, and the program a click on a notification starts when the app is closed (the plugin then hears the click).
void Register() {
  wchar_t path[MAX_PATH];
  const DWORD n = ::GetModuleFileNameW(nullptr, path, MAX_PATH);
  if (n == 0 || n == MAX_PATH) return;
  const std::wstring exe(path, n);
  SetText(std::wstring(L"Software\\Classes\\AppUserModelId\\") + kId, L"IconUri",
          exe.substr(0, exe.find_last_of(L'\\') + 1) + L"talqin.png");
  SetText(std::wstring(L"Software\\Classes\\CLSID\\") + kActivator + L"\\LocalServer32", nullptr, L"\"" + exe + L"\"");
}

// Windows writes this at an app's first notification.
bool Known() {
  const std::wstring key =
      std::wstring(L"Software\\Microsoft\\Windows\\CurrentVersion\\Notifications\\Settings\\") + kId;
  return ::RegGetValueW(HKEY_CURRENT_USER, key.c_str(), L"LastNotificationAddedTime", RRF_RT_ANY, nullptr, nullptr,
                        nullptr) == ERROR_SUCCESS;
}
}  // namespace

void MakeNoticesKnown() {
  using namespace winrt::Windows::UI::Notifications;
  Register();
  if (Known()) return;
  try {
    winrt::Windows::Data::Xml::Dom::XmlDocument text;
    text.LoadXml(
        L"<toast><visual><binding template=\"ToastGeneric\"><text>Talqin</text></binding></visual>"
        L"<audio silent=\"true\"/></toast>");
    ToastNotification first(text);
    first.SuppressPopup(true);
    first.ExpirationTime(winrt::clock::now() + std::chrono::seconds(3));
    ToastNotificationManager::CreateToastNotifier(kId).Show(first);
  } catch (const winrt::hresult_error&) {
    // notifications turned off: nothing to make known
  }
}

void ForgetNotices() {
  using namespace winrt::Windows::UI::Notifications;
  try {
    const auto notifier = ToastNotificationManager::CreateToastNotifier(kId);
    for (const auto& planned : notifier.GetScheduledToastNotifications()) notifier.RemoveFromSchedule(planned);
    ToastNotificationManager::History().Clear(kId);
  } catch (const winrt::hresult_error&) {
    // never shown any
  }
}
