// The reciters' audio played faster or slower keeps its voice. audioplayers changes the speed with a GStreamer
// rate seek, which on its own plays the sound faster like a tape (higher, a child's voice); the scaletempo filter
// keeps the pitch, as Android, Windows and the browsers do. The plugin makes its own playbin, so each playbin gets
// the filter as its first source is set up (before its sound is linked), when it has none.
#include "tempo.h"

#include <gst/gst.h>

static gboolean on_source_setup(GSignalInvocationHint*, guint, const GValue* params, gpointer) {
  GstElement* playbin = GST_ELEMENT(g_value_get_object(&params[0]));
  GstElement* filter = nullptr;
  g_object_get(playbin, "audio-filter", &filter, NULL);
  if (filter != nullptr) {
    gst_object_unref(filter);
    return TRUE;
  }
  GstElement* tempo = gst_element_factory_make("scaletempo", NULL);
  if (tempo != nullptr) g_object_set(playbin, "audio-filter", tempo, NULL);
  return TRUE;  // for every playbin
}

void keep_voice_at_any_speed() {
  gst_init(NULL, NULL);
  GstElementFactory* factory = gst_element_factory_find("playbin");
  if (factory == nullptr) return;
  GstPluginFeature* loaded = gst_plugin_feature_load(GST_PLUGIN_FEATURE(factory));
  gst_object_unref(factory);
  if (loaded == nullptr) return;
  GType type = gst_element_factory_get_element_type(GST_ELEMENT_FACTORY(loaded));
  gst_object_unref(loaded);
  g_type_class_ref(type);  // its signals are made with its class: kept for the app's life
  guint id = g_signal_lookup("source-setup", type);
  if (id != 0) g_signal_add_emission_hook(id, 0, on_source_setup, NULL, NULL);
}
