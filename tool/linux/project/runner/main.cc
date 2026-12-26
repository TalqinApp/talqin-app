#include "my_application.h"
#include "tempo.h"

int main(int argc, char** argv) {
  keep_voice_at_any_speed();  // the reciters faster or slower: their own voice
  g_autoptr(MyApplication) app = my_application_new();
  return g_application_run(G_APPLICATION(app), argc, argv);
}
