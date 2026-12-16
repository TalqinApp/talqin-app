#ifndef RUNNER_NOTICES_H_
#define RUNNER_NOTICES_H_

// Windows drops the planned notifications of an app that has never shown one itself (measured on Windows 11, 2026-12):
// the first time, one that does not pop up and goes by itself. Also the app's icon on its notifications, and that a click on one
// opens the app.
void MakeNoticesKnown();

// The planned ones cancelled and those shown taken away: the app is being uninstalled (Windows would still show them).
void ForgetNotices();

#endif  // RUNNER_NOTICES_H_
