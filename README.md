# mat-nano

MATLAB code that tracks a nanomotor in a microscope video and measures its
position, speed and rotation.

The original scripts were written in 2017 at the University of Hong Kong, under
the supervision of Prof. Jinyao Tang. This is a cleaned-up version. The
originals are in [`legacy/`](legacy).

## Quick start

You need MATLAB R2021a or later with the Image Processing Toolbox.

```matlab
addpath("examples")
run_demo
```

This tracks two demo clips and saves a table and plots for each in `results/`.

To track your own video, draw a box around the nanomotor when asked:

```matlab
results = track_nanomotor("clip.avi", RotationMethod="imregtform", OutputFolder="results");
```

`results` has one row per frame. Run `help track_nanomotor` for the columns and
all the options.

## How it works

1. An adaptive threshold separates the particle from the background.
2. The largest object in the box is taken as the nanomotor, and the box moves
   with it to the next frame.
3. Aligning each outline with the previous one gives the rotation.
4. Differentiating position and angle gives speed and angular velocity.

Rotation can be measured in two ways:

- `"iat"` (default) is the alignment method used in 2017. It needs the Image
  Alignment Toolbox (IAT) by Georgios Evangelidis, which is not included here
  and is not covered by the automatic tests.
- `"imregtform"` needs only the Image Processing Toolbox.

## Good to know

- Results are in pixels. Multiply by your microscope scale to get micrometres.
- Speeds depend on the frame rate stored in the video. If it is wrong, set
  `FrameRate`.
- Rotation is anticlockwise positive. The 2017 scripts did not record direction,
  so their angles can differ from these.
- Trails or labels drawn on a video can pull the tracker off the particle.

## Tests

```matlab
runtests("tests")
```

The tests compare the tracker with a generated clip whose true path and rotation
are known. They run on GitHub for every pull request.

## Credits

`data/janus_particle.avi` is cropped and converted from `movie5.mpg` in
[Supporting data to the publication: Impact of surface charge on the motion of
light-activated Janus micromotors](https://doi.org/10.14278/rodare.878) by
Larysa Baraban, licensed under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
