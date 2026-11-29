# MeeTune performance work — handover

Date: 2026-11-29. Branch: `main`. Last commit: `c699d61`.

## Context
User asked to reduce MeeTune's resource usage without rewriting major parts or dropping
features. Evaluation identified four changes, ordered by risk:

1. Event-driven player UI (partly done)
2. Deferred/partial next-song prefetch (NOT started — user confirmed no metered-network gating wanted)
3. Lazy lyric rows + cancelling stale lookups (NOT started)
4. Pause canvas decoder when cover unseen (DONE)

## Done — commit c699d61
File: `mobile/src/stmobile/java/com/newtube/mobile/ui/playback/MeeTunePlayerSkin.java`

- **Canvas** (`followArt()` ~L472, `update()` ~L2538): the muted looping ExoPlayer that plays a
  moving cover now sets `PlayWhenReady` to `coverShown && mControls.playing()`. On the lyrics,
  queue and games pages `fade(mArt, false)` sets the cover `INVISIBLE`; the decoder now idles
  there instead of running behind it. `startCanvas()` still seeds `PlayWhenReady`; the preDraw
  listener corrects it on the next frame. Uses one consistent mechanism (`setPlayWhenReady`)
  throughout — do not mix in `pause()`/`play()`.
- **Heart icons**: new `@Nullable Boolean mWasLiked`; icons are re-set only when `liked()`
  changes. The 250 ms poll is retained on purpose — likes from Home/queue/notifications have
  no callback into this view.
- **Clock text**: new `mElapsedText`/`mRemainingText` caches; `showTimes()` skips `setText`
  when the formatted second is unchanged. The countdown↔total swap animation is untouched.
- **Queue**: new `mQueueInputKey` fingerprint (query, current song, playlist ids + `fromQueue`,
  upNext/related ids) computed before building rows. An unchanged queue no longer allocates
  `QueueRow` objects every tick. `mQueueKey` is kept as a second safety net; anywhere that
  resets `mQueueKey` must also reset `mQueueInputKey` (two sites updated: `setMode()` and
  `commitQueueOrder()`).

Not changed: the hardware-volume-key poll (`getStreamVolume` + `setProgress`) — removing it
would let the slider drift from reality, which the source comment explicitly guards against.

## Remaining work

### 3. Lazy lyric rows + cancelling stale lookups — medium/high risk
Relevant code: `MeeTunePlayerSkin.showLyrics()` (~L1500), `followLyrics()` (~L1600),
`fetchLyrics()` (~L1410); `Lyrics.find()`/`fetch()` in `ui/playback/Lyrics.java`.

Constraints:
- `followLyrics()` highlights **by child index**: `mLyricLines.getChildAt(sung)`, with a source
  `TextView` appended after the lines. The user's just-shipped **tap-a-lyric-to-seek** feature
  also relies on index `i` ↔ `mLyrics.times[i]`. Any lazy creation needs an explicit
  index→view mapping (or a RecyclerView conversion) or both features break.
- The line-over-the-seek-bar (`mLine`) shows the current sung line while the lyrics page is
  closed — that must keep working **without** building the full list. Keep the `times[]` array.
- `Lyrics.find()` cancels unfinished provider futures after choosing an answer; the provider
  chooser keeps finished answers via `song.answer(i, ...)`. Cancel only truly in-flight work
  for an abandoned song, never finished answers.
- `offerGames()` fires when `mLyricsAsked && no lyrics && mMode == NORMAL` — don't delay it.
- Suggested split: share/cache in-flight lookups per song; attach a per-song "no consumers"
  signal that cancels when the skin binds a different video; build full rows on entering
  LYRICS mode, keep compact line from the same data.

### 2. Deferred/partial next-song prefetch — highest risk, do last
Relevant code: `MeeTunePlayerSkin.update()` triggers `MeeTuneSongCache.fetch()` at >8 s
(~L2575); `ui/meetune/MeeTuneSongCache.java` does whole-file chunked caching; consumers are
`MeeTune.known()` (sets `localUri`) and `CarMusic.cachedUri()` (Android Auto), both gated on
`cache.isCached(key, 0, length)` — i.e. **whole file**. `MeeTuneSongCache.songs()` (Library >
Cached songs shelf) uses the same check.

Constraints:
- User explicitly does **not** want metered-network gating — no Wi-Fi-only condition.
- Caching only the head of the file makes partially-cached songs vanish from **all three**
  consumers (player skip, Android Auto, Cached songs shelf). Either keep caching the whole file
  but start later / dedupe more tightly, or introduce an explicit "complete" marker and teach
  consumers about partials. Do not silently change `isCached(key, 0, length)` semantics.
- `remember()` already notes the playing song once it fills the cache, and `fetch()` dedupes
  by `sTarget` and skips already-cached bytes. Verify any change against next-track startup
  time and offline availability before/after.

## Verification notes
No Android SDK is installed in the AntiGem Linux environment, so local Gradle compilation is
not possible. CI builds on push to `main` in `pranay-shah-live/meetube-fork`. A simple brace /
paren balance check was used locally; rely on CI for real compilation.

Suggested before/after scenarios: long queue left open, ten rapid skips, Canvas track with
cover visible vs lyrics open vs screen off. Watch retained RAM after repeated switches to
distinguish a leak from a cache that plateaus.
