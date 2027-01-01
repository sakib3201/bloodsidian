// A pretended input method for tools/try-typing.sh. KWin starts it; it presses keys and sends letters to the app, step by step.
#include "input-method-unstable-v1-client-protocol.h"
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

// KWin's protocol for pretended keys, up to the request that is needed here.
static const struct wl_interface *none[3] = {0};
static const struct wl_message fake_requests[] = {
    {"authenticate", "ss", none}, {"pointer_motion", "ff", none}, {"button", "uu", none}, {"axis", "uf", none},
    {"touch_down", "2uff", none}, {"touch_motion", "2uff", none}, {"touch_up", "2u", none}, {"touch_cancel", "2", none},
    {"touch_frame", "2", none}, {"pointer_motion_absolute", "3ff", none}, {"keyboard_key", "4uu", none},
};
static const struct wl_interface fake_interface = {"org_kde_kwin_fake_input", 4, 11, fake_requests, 0, 0};

static struct zwp_input_method_context_v1 *ctx;
static struct zwp_input_method_v1 *method;
static struct wl_proxy *fake;
static uint32_t serial;
static int begun;

static void surrounding(void *d, struct zwp_input_method_context_v1 *c, const char *t, uint32_t a, uint32_t b) {}
static void reset(void *d, struct zwp_input_method_context_v1 *c) {}
static void content(void *d, struct zwp_input_method_context_v1 *c, uint32_t a, uint32_t b) {}
static void action(void *d, struct zwp_input_method_context_v1 *c, uint32_t a, uint32_t b) {}
static void state(void *d, struct zwp_input_method_context_v1 *c, uint32_t s) { serial = s; }
static void language(void *d, struct zwp_input_method_context_v1 *c, const char *l) {}
static const struct zwp_input_method_context_v1_listener ctx_l = {surrounding, reset, content, action, state, language};

static void on(void *d, struct zwp_input_method_v1 *m, struct zwp_input_method_context_v1 *c) {
    ctx = c; begun++;
    zwp_input_method_context_v1_add_listener(c, &ctx_l, 0);
    fprintf(stderr, "typist: on\n");
}
static void off(void *d, struct zwp_input_method_v1 *m, struct zwp_input_method_context_v1 *c) {
    if (ctx == c) ctx = 0;
    zwp_input_method_context_v1_destroy(c);
    fprintf(stderr, "typist: off\n");
}
static const struct zwp_input_method_v1_listener method_l = {on, off};

static void global(void *d, struct wl_registry *r, uint32_t name, const char *iface, uint32_t v) {
    if (!strcmp(iface, "zwp_input_method_v1")) {
        method = wl_registry_bind(r, name, &zwp_input_method_v1_interface, 1);
        zwp_input_method_v1_add_listener(method, &method_l, 0);
    }
    if (!strcmp(iface, "org_kde_kwin_fake_input")) {
        fake = wl_registry_bind(r, name, &fake_interface, 4);
        wl_proxy_marshal(fake, 0, "try-typing", "a test");
    }
}
static void gone(void *d, struct wl_registry *r, uint32_t name) {}
static const struct wl_registry_listener registry_l = {global, gone};

static long now_ms(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1000 + t.tv_nsec / 1000000; }

// Waits while events are heard.
static int rest(struct wl_display *dpy, long ms) {
    long end = now_ms() + ms;
    while (now_ms() < end) {
        wl_display_flush(dpy);
        struct pollfd p = {wl_display_get_fd(dpy), POLLIN, 0};
        if (poll(&p, 1, 20) > 0 && wl_display_dispatch(dpy) < 0) return 0;
    }
    return 1;
}

static void key(uint32_t code, uint32_t down) { wl_proxy_marshal(fake, 10, code, down); }

// "k<ctrl><code>" presses a key, "p<text>" shows letters that are not finished, "c<text>" sends finished ones, "w<ms>" waits.
int main(int argc, char **argv) {
    struct wl_display *dpy = wl_display_connect(0);
    if (!dpy) return 1;
    wl_registry_add_listener(wl_display_get_registry(dpy), &registry_l, 0);
    wl_display_roundtrip(dpy); wl_display_roundtrip(dpy);
    if (!method || !fake) { fprintf(stderr, "typist: KWin does not offer what is needed\n"); return 1; }
    FILE *steps = fopen(getenv("TYPIST_STEPS"), "r");
    char line[256];
    while (steps && fgets(line, sizeof line, steps)) {
        line[strcspn(line, "\n")] = 0;
        int ctrl = line[1] == '^', code = atoi(line + 1 + ctrl);
        if (line[0] == 'w') { if (!rest(dpy, atoi(line + 1))) return 0; continue; }
        if (line[0] == 'k') {
            if (ctrl) key(29, 1);
            key(code, 1); key(code, 0);
            if (ctrl) key(29, 0);
        } else if (!ctx) {
            fprintf(stderr, "typist: nobody listens to %s\n", line);
        } else if (line[0] == 'p') {
            zwp_input_method_context_v1_preedit_cursor(ctx, (int)strlen(line + 1));
            zwp_input_method_context_v1_preedit_string(ctx, serial, line + 1, line + 1);
        } else {
            zwp_input_method_context_v1_commit_string(ctx, serial, line + 1);
            // As real ones do: KWin writes what is left unfinished when the cursor goes away.
            zwp_input_method_context_v1_preedit_string(ctx, serial, "", "");
        }
        if (!rest(dpy, 400)) return 0;
    }
    fprintf(stderr, "typist: done, began %d times\n", begun);
    while (rest(dpy, 1000)) {}
    return 0;
}
