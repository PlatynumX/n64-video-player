#include <libdragon.h>
#include <stdio.h>

#define VIDEO_PATH "sd://videos/night_of_the_lizard.h264"
#define AUDIO_PATH "sd://videos/night_of_the_lizard.wav64"
#define AUDIO_HZ   32000

static void playback_controls(void *ctx, int frame_idx, float time_sec, fmv_control_t *ctrl)
{
    (void)ctx;
    (void)frame_idx;

    joypad_poll();
    joypad_buttons_t pressed = joypad_get_buttons_pressed(JOYPAD_PORT_1);

    /* r1 intentionally does not use fmv pause: current preview only pauses
       the video loop, not the mixer channel, which would desync A/V. */
    if (pressed.start || pressed.b) {
        ctrl->stop(ctrl);
        return;
    }

    /* Seeking does synchronize the companion WAV64 track in current fmv.c. */
    if (pressed.d_left) {
        float target = time_sec - 10.0f;
        if (target < 0.0f) target = 0.0f;
        ctrl->seek_time(ctrl, target, false);
    }
    if (pressed.d_right) {
        ctrl->seek_time(ctrl, time_sec + 10.0f, false);
    }
}

static void require_file(const char *path)
{
    FILE *f = fopen(path, "rb");
    assertf(f, "Required SD file not found:\n%s\n\n"
               "Put both r1 media files in /videos on the SummerCart SD card.", path);
    fclose(f);
}

int main(void)
{
    /* This build is intentionally Expansion-Pak-only (8 MiB RDRAM). */
    assert_memory_expanded();

    joypad_init();
    debug_init_emulog();
    debug_init_usblog();

    bool sd_ok = debug_init_sdfs("sd:/", -1);
    assertf(sd_ok, "Could not mount the flashcart SD filesystem.\n"
                   "This r1 build is intended for SummerCart64 / SC64.");

    require_file(VIDEO_PATH);
    require_file(AUDIO_PATH);

    rdpq_init();
    yuv_init();
    audio_init(AUDIO_HZ, 4);
    mixer_init(8);

    /* H.264 support is currently on libdragon's preview branch. */
    video_register_codec(&h264_codec);

    debugf("N64Video r1: %d bytes RDRAM\n", get_memory_size());
    debugf("Playing %s with %s\n", VIDEO_PATH, AUDIO_PATH);

    fmv_play(VIDEO_PATH, &(fmv_parms_t){
        .audio_fn = AUDIO_PATH,
        .disable_subtitles = true,
        .loop = true,
        .osd_callback = playback_controls,
    });

    /* fmv_play closes its display when stopped. Hold here until reset. */
    for (;;) {
        wait_ms(1000);
    }
}
