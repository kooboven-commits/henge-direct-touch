/* SPDX-License-Identifier: GPL-2.0-or-later */
#include <assert.h>
#include <stdio.h>
#define HV_TABLET_DESCRIPTORS
#include "touch_tablet.h"

int main(void) {
    HvTablet t = {0};
    assert(tablet_device_desc[17] == 1 && tablet_strings[2] != NULL);
    assert(tablet_config_desc[25] == sizeof tablet_report_desc);
    assert(tablet_config_desc[31] == HV_ABS_PACKET);
    unsigned bits = 0, size = 0, count = 0;
    for (size_t i = 0; i < sizeof tablet_report_desc;) {
        unsigned key = tablet_report_desc[i++];
        unsigned len = key & 3;
        if (len == 3) len = 4;
        assert(i + len <= sizeof tablet_report_desc);
        if (key == 0x75) size = tablet_report_desc[i];
        if (key == 0x95) count = tablet_report_desc[i];
        if (key == 0x81) {
            bits += size * count;
            if (size == 16) assert(tablet_report_desc[i] == 2 && count == 2);
        }
        i += len;
    }
    assert(bits == 8 * HV_ABS_PACKET);
    hv_tablet_push(&t, -1, 45000, 0, 204, -156);
    const uint8_t expected[] = {0,0,0,255,127,127,129};
    assert(memcmp(hv_tablet_pop(&t), expected, HV_ABS_PACKET) == 0);
    assert(!t.current[5] && !t.current[6]);
    assert(!hv_tablet_pop(&t));
    for (unsigned mask = 1; mask <= 2; mask++) {
        hv_tablet_push(&t, 100, 200, 0, 0, 0);
        hv_tablet_push(&t, 100, 200, mask, 0, 0);
        for (int i = 0; i < 2000; ++i) hv_tablet_push(&t, i, i, mask, 0, 0);
        hv_tablet_push(&t, 1999, 1999, 0, 0, 0);
        assert(hv_tablet_pop(&t)[0] == 0);
        const uint8_t *first = hv_tablet_pop(&t);
        assert(first[0] == mask && first[1] == 100 && first[3] == 200);
        const uint8_t *last = hv_tablet_pop(&t);
        assert(last[0] == mask && (last[1] | last[2]<<8) == 1999);
        assert(!hv_tablet_pop(&t)[0] && !hv_tablet_pop(&t));
    }
    t.head = t.tail = UINT32_MAX - 18;
    for (unsigned i = 0; i < 512; i++) hv_tablet_push(&t, i, 255, i % 2, 0, 0);
    hv_tablet_push(&t, 795, 795, 0, 0, 0);
    assert(t.tail - t.head <= HV_ABS_DEPTH);
    int last = -1;
    const uint8_t *p;
    while ((p = hv_tablet_pop(&t))) last = p[0];
    assert(last == 0);
    puts("PASS: USB descriptor, bounds, buttons, coalescing, overflow and release");
}
