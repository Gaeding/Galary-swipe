# How Galary-Swipe works

Notes on how the app is put together and why. You don't need any of this to
run it, the [README](../README.md) covers that.

## Flutter + a bit of Kotlin

All the UI is Flutter. Anything that has to talk to Android goes through method
channels to three Kotlin classes in `android/app/src/main/kotlin/`:

- `MediaStoreBridge` - reads the gallery, decodes thumbnails, and handles
  trash / restore / delete
- `MediaPermissionBridge` - media permissions (they're different on basically
  every Android version since 10)
- `HapticsBridge` - vibration

There are plugins for most of this (photo_manager, permission_handler...). I
went with my own channels mainly because thumbnails, deleting and haptics are
the things I kept wanting to tweak, and doing that through someone else's
plugin gets annoying fast.

## Big galleries

The naive version would load every photo's info into a list on startup. That's
fine for a few hundred photos, not for tens of thousands, so it doesn't do
that.

What happens instead: one native call returns the id, file size and a few flags
(photo/video, screenshot, which album) for everything, as typed arrays. For 50k
items that's around 2 MB, and it's all you need to show the counts on the home
screen, the filters, the albums and the size of a session.

The actual details (date, dimensions, file name, video length) are only
fetched for the cards coming up next, 24 at a time, and kept in a small LRU
cache so undo doesn't have to fetch them again.

Thumbnails get decoded in Kotlin at the size the card needs (rounded up to a
few fixed sizes so the cache gets reused) and then go through Flutter's normal
`ImageCache`. The next few cards are always precached. The full resolution
image is only loaded in the full screen viewer and gets evicted when you close
it, since it's big.

## The swipe

I didn't use a swipe card package for this, the swipe is the whole app so I
wanted to control every bit of it.

`SwipeController` keeps the drag offset and works out everything else from it
(rotation, scale, how far towards keep/delete you are). A few details:

- Where you grab the card matters. Grab it near the top and it tilts one way,
  near the bottom and it tilts the other way, same as a real card would. Tiny
  movements don't tilt it at all.
- A fast flick counts even if you haven't dragged far. Flicking back towards
  the middle cancels, even past the line.
- If you let go too early it springs back using your actual release speed. If
  it commits, it turns into a separate flying card that keeps that speed and
  speeds up off screen.

The flying card being separate is the important bit - you can already grab the
next card while the last one is still leaving, so it never feels like you're
waiting for an animation.

Pull down to undo lives in the same controller. Undo brings the card back from
the side it went out.

During a drag nothing calls `setState`. The card, stamps, glow and buttons all
listen to the controller directly so only what moves gets repainted.

## Deleting

Swiping is meant to be fast, deleting is meant to be slow:

1. Swipe left = goes into a queue. The file isn't touched.
2. You can look through the queue and untick anything.
3. "Move to Trash" shows a summary, then Android shows its own confirm dialog
   (`MediaStore.createTrashRequest`).
4. It sits in Android's trash for 30 days. The Recently deleted screen in the
   app can restore it.

After the dialog closes I query MediaStore again to see what was actually
trashed instead of trusting the result code. The counts you see are always real.

Android 8-10 don't have a trash, so there it just deletes and the confirm
sheet says it's permanent.

One annoying thing: on my Realme the gallery app has its own "Recently deleted"
that only shows what you deleted *inside the gallery app*. Stuff trashed through
MediaStore doesn't show up there, which is the reason the app has its own trash
screen.

## Pausing

Progress is saved on every swipe, not only when you hit pause.

- Kept items go into a binary file (just a list of ids) so later sessions skip
  them.
- The current session (mode, delete queue, counts) is saved as JSON.

Writes are debounced and go to a `.tmp` file first which then gets renamed, so
if the app gets killed mid-write the old file is still fine. On the next launch
the home screen shows a "Continue" card. Anything that got deleted outside the
app in the meantime just gets dropped from the queue.

## Haptics

Flutter's `HapticFeedback` is weak or does nothing at all on a lot of phones,
so `HapticsBridge` uses the vibrator directly and picks whatever the phone
supports:

| Android | Uses |
| ------- | ---- |
| 12+ (if the phone supports primitives) | composed ticks / clicks |
| 10+ | the phone's built in tick / click / heavy click |
| 8, 9 | really short pulses |

Keep and delete feel slightly different, there's a tick when you get close to
the decision point and a click when you cross it. The same event can't fire
twice within 45 ms or fast drags turn into a buzz. If touch feedback is off in
system settings it doesn't vibrate at all.

## Video

Only one video player exists at a time (`VideoSlot`). It's created when you tap
a video, released when you swipe it away, and nothing autoplays. The full
screen viewer reuses the same player so the video doesn't restart when you open
it.

## Things I decided not to do

- No state management package. It's all `ChangeNotifier` and one
  `InheritedWidget`, the services are created once at startup and never change
  so there wasn't much for a package to do.
- Only one paused session at a time. If you start a different one it asks
  before throwing away the old selection.
- Nothing to do with Google Photos. Google doesn't let other apps delete from
  it, so Galary-Swipe only frees space on the phone and backed up copies stay in
  the cloud.
