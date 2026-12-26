# GMSyphon

Live video between a GameMaker game and other programs on the same Mac, with [Syphon](https://syphon.github.io): OBS,
VDMX, Resolume, MadMapper, TouchDesigner. macOS only. For Windows there is **GMSpout**, with the same functions and the
prefix `spout_` instead of `syphon_`.

- **Send** any surface each frame under a name of your choice: size, frame-rate limit and alpha handling are settings.
- **Receive** another program's picture into a surface, with its alpha.
- **List** what other programs are sending, and get events when sources, receivers and senders change.
- **On the GPU**: the picture never goes through main memory.
- Buffers work too, for pictures you make or read as bytes (these do go through the CPU).

## When to use it

**A good choice for:**

- Sending a clean game picture with transparency to programs that read Syphon on the same Mac.
- Stage shows and art pieces that mix live pictures from several Mac programs, all on the graphics card.

**Better with something else:**

- Normal streaming of a game: OBS can capture the game by itself, with no code and no extension.
- Any window or monitor whose program doesn't send Syphon: use GMScreenCapture. On Windows, use GMSpout.
- Shows that can't risk surprises: test first, since we never tried it with OBS, VDMX or Resolume themselves.

## Quick start

```gml
// Create
tx = syphon_sender_create("My game", undefined);
syphon_sender_set_alpha(tx, SyphonAlpha.Opaque);   // the application surface's alpha is leftovers of blending

// Post-Draw (or any event where the surface is finished)
syphon_sender_send_surface(tx, application_surface);

// Clean Up
syphon_sender_destroy(tx);
```

```gml
// Create: "" takes the first picture another program sends; or give an id of syphon_get_sources()
surf = -1;
rx = syphon_receiver_create("", function(_e)
{
    if (_e.kind == SyphonReceiverEventKind.Connected) show_debug_message("Connected to " + _e.name + " of " + _e.app);
});

// Draw: always keep what the function returns
surf = syphon_receiver_receive_surface(rx, surf);
if (surface_exists(surf)) draw_surface(surf, 0, 0);

// Clean Up
syphon_receiver_destroy(rx);
if (surface_exists(surf)) surface_free(surf);
```

In OBS, add a *Syphon Client* source and pick the sender's name.

## Good to know

- Events arrive through the callbacks you pass, on the game's thread, on a later frame.
- Functions that do something return a `SyphonError`: 0 is Ok, failures are negative. `syphon_last_error()` says it in words.
- A sender shows up in other programs with its **first frame**, not when it is created.
- A receiver can be made before its source exists. It waits, and connects again when the source comes back.
- `syphon_receiver_receive_surface` makes the surface, and makes it again when the picture's size changes. While there is
  nothing new the surface keeps the last picture.
- Two senders may have the same name; Syphon tells them apart by id (`syphon_get_sources().sources[i].id`).
- Syphon tells whether someone is watching, not how many: `syphon_sender_get_receiver_count` is 0 or 1. With 0 you may
  skip sending.
- The size of a source is only known after connecting to it: it is 0 in `syphon_get_sources()`.
- Pictures are always 8 bits per channel. Syphon's are stored bottom row first; GMSyphon turns them both ways.
- Alpha: `Keep` sends what is in the surface. VJ programs usually expect see-through pictures premultiplied: use
  `Premultiply` if edges look too bright. For an opaque game picture use `Opaque`.

The whole API, with comments: `source/GMSyphon_gml/extensions/GMSyphon/source/spec.gmidl`. The surface and buffer functions are in
the `GMSyphon_Tools` script.

## Status (2026-12-11)

macOS universal (arm64 and x86_64), tested on a Mac mini with an Apple M1 and macOS 27.2.1, GameMaker runtime
2024.14.4.268. Autotest: **107 of 107 pass**.

| What | Verified by |
|---|---|
| Send and receive, pixel for pixel, with alpha and the right way up | a loopback in one game, and a separate program made only with the official Syphon sources, in both directions |
| Shared on the GPU | always, through an IOSurface; 100 sends of 1920x1080 take about 22 ms of the game's time |
| Alpha modes, scaling, odd sizes, buffers, frame-rate limit, reconnecting, events, every error code | the loopback |

Not verified:
- **OBS, VDMX, Resolume or any other finished program**: none is installed on the test Mac.
- An Intel Mac (the x86_64 half is built, not run).
- A signed `.app` made by GameMaker's *Create Executable*: the test runs the game in GameMaker's own runner, because
  signing needs an unlocked keychain.
- A core-profile OpenGL context. GameMaker uses OpenGL 2.1; the code for newer contexts is there but has never run.

## The demo

`source/GMSyphon_gml/GMSyphon.yyp`: a menu, a page that sends an animated scene, a page that shows another program's picture, and
the autotest page. Put the extension in your game with the `GMSyphon` extension, the `GMSyphon_API` and `GMSyphon_Tools` scripts and the
`ExtensionCore` extension with its scripts.

## Building

- `tools/mac/run_mac.sh -ref` builds `libGMSyphon.dylib` and the demo and runs the autotest. `-ref` runs
  `tools/ref/syphon_ref.m` beside it, a program made only with the official Syphon sources (build it with
  `tools/mac/ref_build.sh`).
- The API glue is generated by extgen from `spec.gmidl`: `tools/extgen.sh`.

## Support

GMSyphon is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licences

GMSyphon: free to use, also in games you sell. Your game's credits must say "Uses GMSyphon by Kaguva Games". See [LICENSE](LICENSE).

GMSyphon contains the Syphon framework's sources, Copyright 2010 bangnoise (Tom Butterworth) and vade (Anton Marini), under
the simplified BSD licence (`source/GMSyphon_gml/extensions/GMSyphon/source/third_party/Syphon/License.txt`). A game that
ships it must include that notice.
