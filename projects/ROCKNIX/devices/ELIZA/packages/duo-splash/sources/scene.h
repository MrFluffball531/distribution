/* SPDX-License-Identifier: GPL-2.0 */
#ifndef SCENE_H
#define SCENE_H
#include <stdint.h>

/* Panels, in the panel's own (native) pixel order */
#define TOP_NW 1080
#define TOP_NH 1920
#define BOT_W  1280
#define BOT_H  960

/* The logo animation takes this long; the loading screen follows on from it */
#define SCENE_END 4.2f
/* and from here on nothing is missing any more */
#define LOGO_DONE 3.0f

typedef struct {
    float t;            /* seconds since the first frame */
    float logo;         /* the same for the logo; below 0 it has yet to come */
    float load;         /* 0..1 how far the boot is, or -1 before that */
    float cue;          /* seconds since the main tune began, or -1 */
} Clock;

typedef struct Scene Scene;

/* Frames are XRGB8888 with a stride in bytes; draw the top before the bottom */
typedef struct {
    const char *name;   /* value of rocknix.splash.style */
    int load_fps;       /* leave the CPU to the boot while loading */
    Scene *(*create)(int first_boot);
    void (*top)(Scene *, const Clock *, uint8_t *dst, uint32_t stride);
    void (*bottom)(Scene *, const Clock *, uint8_t *dst, uint32_t stride);
    void (*destroy)(Scene *);
} Style;

extern const Style style_retro, style_8bit, style_smooth, style_plain;

/* Counts every hop, so that each one can be heard */
extern int splash_hops;

/* Something that hops from stop to stop as the boot goes on. Every hop takes
 * the same time however slow the boot is. */
typedef struct { int at, from; float since; } Hopper;

static inline float hop(Hopper *h, const Clock *c, int stops, float secs)
{
    int want = (int)(c->load * (stops - 1));
    if (c->load < 0) { h->at = h->from = 0; h->since = c->t; return 1; }
    if (want > h->at && c->t - h->since >= secs) {
        h->from = h->at++;
        splash_hops++;
        h->since = c->t;
    }
    float f = (c->t - h->since) / secs;
    return h->from == h->at || f >= 1 ? 1 : f < 0 ? 0 : f;     /* 1 = standing */
}
#endif
