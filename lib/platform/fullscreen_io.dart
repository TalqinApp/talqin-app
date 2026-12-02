// A phone's full screen: the app hides its own bars only (the Quran page's, a lesson's); the system's status and
// navigation bars always stay, so they are never left hidden on the pages after.
void enterFullscreen(void Function() onLeft) {}

/// A browser's own full screen: none on a phone (the app turns the screen instead).
bool get canFullscreen => false;

void leaveFullscreen() {}
