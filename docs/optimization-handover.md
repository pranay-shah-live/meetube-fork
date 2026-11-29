# MeeTune performance work — handover

Date: 2026-11-29. Branch: `main`. Current cleanup is based on source review;
the attempted device benchmark was invalid and must not be treated as evidence.

## Context
User asked to reduce MeeTune's resource usage without rewriting major parts or dropping
features. Evaluation identified four changes, ordered by risk:

1. Event-driven player UI (not implemented; only tiny guards retained)
2. Deferred/partial next-song prefetch (NOT started — user confirmed no metered-network gating wanted)
3. Lazy lyric rows + cancelling stale lookups (NOT started)
4. Pause canvas decoder when cover unseen (not retained)

## Source review of the attempted optimization
File: `mobile/src/stmobile/java/com/newtube/mobile/ui/playback/MeeTunePlayerSkin.java`

- The first queue fingerprint was a regression: `refreshQueue()` runs only while the queue page
  is open, and the existing `mQueueKey` already avoids adapter updates for unchanged rows. The
  added fingerprint performed another full traversal/string construction. It has been removed.
- The original canvas pause attempt called player methods from `followArt()`, which runs from
  the pre-draw callback. That per-frame call path has been removed.
- Canvas, heart and clock changes were reverted to the known prior behavior. The canvas idea
  changes visible playback and needs a complete lifecycle design before another attempt.
- The lyric-tap-to-seek feature in commit `fb2d049` is retained; it is independent of this
  optimization review.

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
not possible. CI builds on push to `main` in `pranay-shah-live/meetube-fork`.

The ad-hoc benchmark attempt was flawed: different songs, unlike cache/process states, Battery
Saver was on during part of the run, playback/foreground state was not consistently controlled,
and the script's checks were incorrect. Its memory, CPU and gfxinfo values are **invalid for
comparing builds**. The script was removed. Do not use those values to justify keeping or
reverting a change.

## Clean baseline
The previous build at commit `fb2d049` is the known-good source baseline for the lyric-seek
feature. The post-`fb2d049` optimization commits should not be shipped as performance gains.
Do not reset history or force-push: retain commits, and make any cleanup as a normal commit.
