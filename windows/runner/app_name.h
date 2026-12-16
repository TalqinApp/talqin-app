#ifndef RUNNER_APP_NAME_H_
#define RUNNER_APP_NAME_H_

// The name people see: "Talqin - " and the Arabic one. The same in Runner.rc, tool/windows/talqin.iss and
// lib/data/reminders.dart. As codes: the compiler reads this file as
// plain ASCII. (The program's file and the reader's folder stay "Talqin".)
constexpr wchar_t kAppName[] = L"Talqin - \u062A\u0644\u0642\u064A\u0646";

#endif  // RUNNER_APP_NAME_H_
