@ HC1703L Plus - MP4 sample durations that never go negative. MIT License.
@ The stock MP4 writer (FUN_001e1ef2 in 57.0.8.0) gives each sample the duration "this timestamp - last
@ timestamp" and writes it to the track's stts table unchecked. Audio timestamps sometimes step back by a few
@ milliseconds, most often where the pre-recorded frames meet the live ones. The negative duration is stored as
@ an unsigned 32-bit value (-75 ms -> 4294967221), and VLC places all later audio about 49 days on: no sound after
@ that point. This block replaces the 26 bytes that compute the duration (0x1e23b0-0x1e23c9). A step back gives
@ duration 0 and keeps the last timestamp, so time never goes backwards and the next samples stay on the real
@ clock. patch_p2pcam.py builds the same code for 57.1.2.0, where the locals sit at #0x18 and #0x14.
@ Locals of the stock function (r7 frame): [r7,#8] timestamp (ms), [r7,#0x14] track, [r7,#0x10] duration.
@ Track: +4 last timestamp, +0xc pending stts duration, +0x2c samples written so far.
        .syntax unified
        .thumb
        .text
        .org 0
start:                          @ 0x1e23b0
        ldr  r0, [r7, #0x14]    @ track
        ldr  r1, [r0, #4]       @ last timestamp
        ldr  r2, [r7, #8]       @ this timestamp
        subs r3, r2, r1         @ duration
        bge  1f
        movs r3, #0             @ the timestamp went back: duration 0 ...
        str  r1, [r7, #8]       @ ... and the last (largest) timestamp stays
1:      str  r3, [r7, #0x10]
        ldr  r2, [r0, #0x2c]
        cmp  r2, #1             @ second sample: it only sets the pending duration
        bne  after              @ 0x1e23ca, stock code: compare with the pending duration
        str  r3, [r0, #0xc]
        b    join               @ 0x1e2404, stock code: last timestamp := [r7,#8]
after:
        .org 0x54
join:
        nop
