# Nanomotor tracking in MATLAB

[![tests](https://github.com/yashmandowara/mat-nano/actions/workflows/tests.yml/badge.svg)](https://github.com/yashmandowara/mat-nano/actions/workflows/tests.yml)

Follows a nanomotor through a microscope video and measures its position, speed
and rotation.

![Tracking a generated rod and a real Janus particle](docs/tracking.gif)

This began as a 2017 research project at the University of Hong Kong, supervised
by Prof. Jinyao Tang, where I used video processing to measure how nanomotors
move. I rewrote it in 2026 as one documented, tested function. The original
scripts are in [`legacy/`](legacy).

## Results

| Clip | Result |
| --- | --- |
| Generated rod with a known path | Position within 4 px and rotation within 5° in every measured frame |
| Real microscope clip of a Janus particle | Followed through all 303 frames |

![Path, speed and rotation of the generated rod](docs/rod_results.png)

The gap in the plots is a simulated lamp flash. The tracker skips it and picks
the rod up again.

## How it works

1. **Segment:** an adaptive threshold separates the particle from an unevenly
   lit background.
2. **Follow:** the largest object in the box is the nanomotor, and the box moves
   with it.
3. **Measure rotation:** each outline is aligned with the previous one.
4. **Differentiate:** a five-point difference gives speed and angular velocity.

The rewrite also fixed a bug in the original: it calculated angles with `acos`,
so it could not tell clockwise from anticlockwise.

## Try it

You need MATLAB R2021a or later and the Image Processing Toolbox.

```matlab
addpath("examples")
run_demo                                   % both clips above

results = track_nanomotor("clip.avi");     % your own video: draw a box to start
```

`results` is a table with one row per frame. See `help track_nanomotor` for the
options, and run the tests with `runtests("tests")`.

## Limits

- It follows one particle at a time, and results are in pixels.
- Trails or labels drawn on a video can pull the tracker off the particle.
- Speed is noisy from frame to frame because it is not smoothed.
- `RotationMethod="iat"` uses the alignment method from 2017. It needs the
  separate Image Alignment Toolbox and is not covered by the tests.

## Credits

The Janus particle clip is cropped and converted from `movie5.mpg` in
[Supporting data to the publication: Impact of surface charge on the motion of
light-activated Janus micromotors](https://doi.org/10.14278/rodare.878) by
Larysa Baraban, licensed under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The tracking overlay
in the animation was added here.
