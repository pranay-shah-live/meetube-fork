# Upstream Sync Plan: Fork → v3.7.0 "Fuego"

## Current State
- **Fork HEAD**: `4792b23` (v3.6.8 Fury) - 25 commits behind upstream `main`
- **Upstream HEAD**: `54f8b44` (v3.7.0 Fuego)
- **Custom fork changes** (7 commits since divergence):
  1. Shuffle/repeat/autoplay toast labels (`MeeTunePlayerSkin.java`)
  2. Cast→Speed button swap in player (`activity_mobile_playback.xml`, `MobilePlaybackActivity.java`)
  3. Comments button in You panel (`activity_mobile_browse.xml`, `MobileBrowseActivity.java`)
  4. CI: arm64-v8a only single APK (`.github/workflows/build.yml`, `mobile/build.gradle`)
  5. `Video.isMusic` fix → `MediaItem.TYPE_MUSIC` (`Video.java`)
  6. MediaServiceCore submodule → `dd9aae5b` (AGP 9.2/Kotlin 2.3 compatible)
  7. Version bump: 3.6.8 Fury

---

## Upstream Commits Analysis (25 commits, newest first)

### 1. `54f8b44b` - Frosted glass captions + MeeTune artist page + Home preview 403 recovery
**Files**: `PlayerData.java`, `colors.xml`, `strings.xml`, `HomePreviewPlayer.java`, `Media3SubtitleManager.java`, `HomePreview.java`, `MeeTuneActivity.java`, `MeeTuneSongMenu.java`, `MusicApi.java`, `MobilePlaybackActivity.java`
**Risk**: LOW - New features, minimal overlap with fork changes

### 2. `79c16ca9` - MeeTune pill widget button cutoff fix
**Files**: `widget_meetune_pill.xml`
**Risk**: NONE - Widget layout, no fork overlap

### 3. `ceffb8b2` - Seekbar tap-to-seek + vibration
**Files**: `PlayerTimeBar.java`
**Risk**: MEDIUM - Modifies `PlayerTimeBar.java`; fork doesn't touch this but `MobilePlaybackActivity.java` (fork change #2) interacts with player UI

### 4. `5525e98f` - **MAJOR**: Nav bar settings page (3 styles, lens settings, transparency, blur)
**Files**: `MobileBrowseActivity.java`, `NavBloom.java`, `BounceOverscroll.java`, `GlassNavBar.java`, `GlassView.java`, `NavLens.java`, `NavStyle.java` (+622 lines!), `MeeTuneActivity.java`, `AppPages.java`, `SettingsPageFragment.java`, `SettingsPages.java`, multiple string resources
**Risk**: **HIGH** - Touches `MobileBrowseActivity.java` (fork change #3: comments button in You panel), `AppPages.java` (settings), nav bar system. Fork's comments button position may conflict with new nav bar styles.

### 5. `9f190b67` - Hyped rank fix, OG Mode nav bar greying, Android 11-15 edge-to-edge, MeeTune hide volume/audio quality
**Files**: `CLAUDE.md`, `MobileBrowseActivity.java`, `MobileActivity.java`, `MeeTune.java`, `MeeTuneSettings.java`, `MeeTunePlayerSkin.java`, `MobilePlaybackActivity.java`, `MobileSearchActivity.java`, `AppPages.java`, `MobileSettingsActivity.java`, `SettingsAdapter.java`, `Tiles.java`, `MobileWebSignInActivity.java`, string resources, `styles_mobile.xml`
**Risk**: **HIGH** - Modifies `MeeTunePlayerSkin.java` (fork change #1: shuffle toast labels), `MobilePlaybackActivity.java` (fork change #2: cast/speed buttons), `MobileBrowseActivity.java` (fork change #3), `AppPages.java` (settings)

### 6. `81a6c232` - Web sign-in retry + logging
**Files**: `MobileWebSignInActivity.java`, multiple string resources
**Risk**: LOW - Sign-in flow, no fork overlap

### 7. `daed6319` - Player notification dismiss on pause + custom app icon
**Files**: `MobilePlaybackService.java`
**Risk**: LOW - Service, no fork overlap

### 8. `afd7690b` - Frosted buttons stay frosted on 60fps, fallback to smooth path
**Files**: `MobilePlaybackActivity.java`, `strings_mobile.xml`
**Risk**: MEDIUM - Modifies `MobilePlaybackActivity.java` (fork change #2)

### 9. `f3d9e870` - MeeTune canvas from music.youtube.com links
**Files**: `MeeTuneActivity.java`, `MeeTuneCanvas.java`, `MeeTuneSpotify.java`, `MeeTunePlayerSkin.java`
**Risk**: MEDIUM - Modifies `MeeTunePlayerSkin.java` (fork change #1)

### 10. `52dc24ce` - MeeTune "Because you played" rows, watchtime reporting, autoplay fix
**Files**: `SuggestionsController.java`, `PlaybackView.java`, `MeeTune.java`, `MeeTuneAdapter.java`, `MeeTuneWatchtime.java` (NEW), `MusicApi.java`, `MobilePlaybackActivity.java`, `meetune_shelf_title.xml`, `strings_meetune.xml`
**Risk**: MEDIUM - Modifies `MobilePlaybackActivity.java` (fork change #2)

### 11. `979fb54c` - You tab History row instant load + smooth updates, MeeTune mini player prev-song bounce
**Files**: `MobileBrowseActivity.java`, `PopInItemAnimator.java` (NEW), `MeeTuneMiniPill.java`, `MiniPlayerBridge.java`, `MobilePlaybackActivity.java`
**Risk**: MEDIUM - Modifies `MobileBrowseActivity.java` (fork change #3), `MobilePlaybackActivity.java` (fork change #2)

### 12. `4fafe7f5` - **MAJOR**: MeeTune player Comments button + Customize bottom row toggles + Lyrics icon + plain lyrics pill
**Files**: `MeeTune.java`, `MeeTuneSettings.java`, `MeeTunePlayerSkin.java` (+276 lines), `MobilePlaybackActivity.java`, `Tiles.java`, `ic_meetune_lyrics.xml` (NEW), `meetune_player.xml`, `strings_meetune.xml`
**Risk**: **HIGH** - Major rewrite of `MeeTunePlayerSkin.java` (fork change #1: shuffle toast labels), touches `MobilePlaybackActivity.java` (fork change #2)

### 13. `4b96675d` - Playlist card scroll fix + Shuffle button + one-finger pan on zoomed video
**Files**: `SuggestionsController.java`, `PlaybackView.java`, `MobilePlaybackActivity.java` (+75 lines), `PinchZoomLayout.java`, `activity_mobile_playback.xml`
**Risk**: **HIGH** - Modifies `activity_mobile_playback.xml` (fork change #2: cast/speed button layout), `MobilePlaybackActivity.java` (fork change #2), `PinchZoomLayout.java`

### 14. `43f831ea` - Downloaded videos playback fix, instant next, offline downloads queue, download cover art, keep downloads out of Gallery
**Files**: `SuggestionsController.java`, `VideoLoaderController.java`, `DownloadFolder.java`, `DownloadJob.java`, `DownloadMenu.java`, `DownloadStorage.java`, `Media3SourceFactory.java`, `MeeTune.java`, `MeeTuneActivity.java`, `MobilePlaybackActivity.java`, `DownloadPages.java`, `strings_settings.xml`, `provider_paths.xml`
**Risk**: MEDIUM - Modifies `MobilePlaybackActivity.java` (fork change #2), download system

### 15. `a682dd15` - Shorts Ambient mode sharp edges + seekbar tap-to-seek/vibration toggle
**Files**: `AmbientGlow.java`, `MobilePlaybackActivity.java`, `PinchZoomLayout.java`, `PlayerTimeBar.java`, `AppPages.java`, `PlayerPages.java`, `strings_settings.xml`
**Risk**: MEDIUM - Modifies `MobilePlaybackActivity.java` (fork change #2), `PinchZoomLayout.java` (fork change #13), `PlayerTimeBar.java` (fork change #3)

### 16. `84e42d7c` - Settings vibration on overscroll + "Reset nav bar to default" row
**Files**: `NavBloom.java`, `NavTabs.java`, `BounceOverscroll.java`, `NavStyle.java`, `AppPages.java`, `strings_settings.xml`
**Risk**: LOW - Nav bar settings, fork doesn't touch these

### 17. `0206a53a` - You tab account picture + ring, reset nav bar lens zoom
**Files**: `MobileBrowseActivity.java`, `AvatarIcon.java` (NEW), `NavStyle.java`, `AppPages.java`, `strings_mobile.xml`
**Risk**: MEDIUM - Modifies `MobileBrowseActivity.java` (fork change #3), `AppPages.java`

### 18. `7b39579b` - Settings edge-to-edge under gesture bar, MeeTune settings top bar
**Files**: `MeeTuneActivity.java`, `MobileSettingsActivity.java`, `SettingsPageFragment.java`, `SettingsSearchFragment.java`
**Risk**: LOW - Settings layout, no fork overlap

### 19. `f6d46bc5` - Ambient glow speed picker (Instant/Fast/Normal/Slow)
**Files**: `MeeTune.java`, `MeeTuneSettings.java`, `MeeTuneSongMenu.java`, `AmbientGlow.java`, `MeeTunePlayerSkin.java`, `MobilePlaybackActivity.java`, `PlayerPages.java`, `SettingsAdapter.java`, `SettingsRow.java`, `strings_meetune.xml`, `strings_settings.xml`
**Risk**: MEDIUM - Modifies `MeeTunePlayerSkin.java` (fork change #1), `MobilePlaybackActivity.java` (fork change #2)

### 20. `9d299967` - Tab glow glides with lens transition
**Files**: `MobileBrowseActivity.java`, `NavBloom.java`
**Risk**: LOW - Modifies `MobileBrowseActivity.java` (fork change #3) but minimal

### 21. `b26a8641` - New Sheet styles (Glass/AMOLED/Mist) for comments, lyrics, transcript, video menu, settings, Shorts
**Files**: `SheetGlass.java`, `AppPages.java`, `Tiles.java`, `colors_mobile.xml` (night/day), `strings_settings.xml`
**Risk**: LOW - New sheet styles, `AppPages.java` touched but fork doesn't modify

### 22. `0c205e52` - Version bump to 3.7.0 Fuego
**Files**: `CHANGELOG.md`, `mobile/build.gradle`
**Risk**: **CONFLICT** - Fork has `versionName "3.6.8 Fury"` at `mobile/build.gradle:343`; upstream sets `3.7.0 Fuego`

### 23. `12e831b0` - Changelog community thanks
**Files**: `CHANGELOG.md`
**Risk**: LOW - Changelog only

### 24. `1ddf64d2` - README new features list
**Files**: `README.md`
**Risk**: NONE - Documentation only

---

## Conflict Summary & User Decisions

| Fork Change | Upstream Commits That Conflict | Severity | **Decision** |
|-------------|-------------------------------|----------|--------------|
| #1 Shuffle toast labels (`MeeTunePlayerSkin.java`) | 12, 19, 9, 5 | **HIGH** | **PRESERVE** - apply upstream then re-apply toast labels |
| #2 Cast→Speed swap (`activity_mobile_playback.xml`, `MobilePlaybackActivity.java`) | 13, 15, 14, 11, 10, 19, 12, 8, 5, 4 | **HIGH** | **PRESERVE** - apply upstream then re-apply cast/speed swap |
| #3 Comments button You panel (`activity_mobile_browse.xml`, `MobileBrowseActivity.java`) | 4, 11, 20, 17, 5 | **HIGH** | **ADOPT UPSTREAM** - discard fork's comments button; upstream has new You tab layout with account picture |
| #4 CI arm64-only (`.github/workflows/build.yml`, `mobile/build.gradle`) | 22 (version), potentially none on CI | **MEDIUM** (version only) | **PRESERVE** - keep arm64-v8a single APK |
| #5 `Video.isMusic` fix (`Video.java`) | None directly | **NONE** | **KEEP FORK FIX** - apply on top of upstream (bug fix, no upstream equivalent) |
| #6 MediaServiceCore submodule (`dd9aae5b`) | Upstream may have moved submodule | **MEDIUM** | **ADOPT UPSTREAM** - use upstream's submodule commit |
| #7 Version 3.6.8 Fury (`mobile/build.gradle`) | 22 (3.7.0 Fuego) | **CONFLICT** | **ADOPT UPSTREAM** - use 3.7.0 Fuego |

---

## Recommended Strategy: **Rebase with Manual Conflict Resolution**

### Why Rebase over Merge?
- Cleaner history (fork commits replayed on top of v3.7.0)
- Easier to verify each custom change applies correctly
- Avoids merge commit clutter
- Better for future upstream syncs

### Rebase Order (replay fork commits on upstream):
1. `c7bb20ee` - Video.isMusic fix (low risk, independent)
2. `8ca2ac16` - MediaServiceCore submodule update (check if upstream also updated)
3. `16ab5430` - Revert MediaServiceCore (part of submodule fix)
4. `37526487` - Revert MediaServiceCore (part of submodule fix)
5. `4792b23e` - Version bump 3.6.8 Fury (will conflict with 3.7.0)
6. Custom UI commits (shuffle toast, cast/speed, comments button) - **highest conflict risk**

---

## Conflict Resolution Plan

### For each high-risk conflict:

#### 1. `MeeTunePlayerSkin.java` (fork #1 vs upstream 12, 19, 9, 5) — **PRESERVE FORK CHANGE**
- **Upstream 12** adds Comments button, Lyrics icon, bottom row customization (+276 lines)
- **Upstream 19** adds Ambient glow speed settings
- **Upstream 9** fixes canvas from music.youtube.com
- **Upstream 5** hides Focus arrow, shrinks lyric line
- **Fork #1** adds shuffle/repeat/autoplay toast labels at lines 353-370
- **Resolution**: After rebase applies upstream changes, manually re-apply fork's toast label logic to upstream's rewritten `MeeTunePlayerSkin.java`. Locate the mode toggle handlers (shuffle/repeat/autoplay) and add toast display.

#### 2. `MobilePlaybackActivity.java` + `activity_mobile_playback.xml` (fork #2 vs upstream 13, 15, 14, 11, 10, 19, 12, 8, 5, 4) — **PRESERVE FORK CHANGE**
- **Upstream 13** adds playlist card shuffle button, one-finger pan (+75 lines)
- **Upstream 15** adds Shorts sharp edges, seekbar vibration toggle
- **Upstream 14** fixes downloads, instant next video
- **Upstream 11** adds History row, mini player bounce
- **Upstream 10** adds watchtime reporting
- **Upstream 19** adds Ambient glow speed
- **Upstream 12** adds MeeTune Comments button
- **Upstream 8** frosted buttons 60fps logic
- **Upstream 5** OG Mode edge-to-edge, hide volume/audio quality
- **Upstream 4** nav bar settings
- **Fork #2** moves Cast button to gear menu, adds Speed selector to player top-right (line 6049-6053)
- **Resolution**: This is the **most complex conflict**. After rebase applies upstream:
  - Preserve fork's Speed button in player top-right
  - Preserve fork's Cast button in gear menu (overflow)
  - Integrate with upstream's new playlist Shuffle button, Ambient glow speed, frosted button logic, etc.
  - May need to re-implement fork's UI changes on top of upstream's new player layout

#### 3. `MobileBrowseActivity.java` + `activity_mobile_browse.xml` (fork #3 vs upstream 4, 11, 20, 17, 5) — **ADOPT UPSTREAM**
- **Upstream 4** major nav bar settings rewrite
- **Upstream 11** instant History row load
- **Upstream 20** tab glow glide
- **Upstream 17** You tab account picture + ring
- **Upstream 5** OG Mode edge-to-edge
- **Fork #3** adds Comments button in You panel actions row (line 2320-2331, XML at line 304)
- **Resolution**: **Discard fork's comments button**. Upstream v3.7.0 has a redesigned You tab with account picture and new nav bar system. The comments feature may be accessible elsewhere in upstream (e.g., MeeTune player now has Comments button per upstream commit 12).

#### 4. `mobile/build.gradle` version (fork #7 vs upstream 22) — **ADOPT UPSTREAM**
- **Fork**: `versionName "3.6.8 Fury"`
- **Upstream**: `versionName "3.7.0 Fuego"`
- **Resolution**: Use upstream's `3.7.0 Fuego`. Update `CHANGELOG.md` with fork's changes noted under 3.7.0.

#### 5. MediaServiceCore submodule (fork #6 vs upstream) — **ADOPT UPSTREAM**
- **Fork**: Pinned to `dd9aae5b` (AGP 9.2/Kotlin 2.3 compatible)
- **Upstream**: Check what commit upstream `main` uses
- **Resolution**: Update submodule to upstream's commit. Verify AGP 9.2/Kotlin 2.3 compatibility.

#### 6. `Video.isMusic` fix (fork #5) — **KEEP FORK FIX** ✓
- **Fork**: Fixed `Video.isMusic` → `item.getType() == MediaItem.TYPE_MUSIC` in `Video.java:189`
- **Upstream**: No such fix in 25 commits
- **Decision**: **Keep the fix** (apply on top of upstream). It's a genuine bug fix with no upstream equivalent.

---

## Validation Steps

1. **Pre-merge**: Verify current fork builds and tests pass
2. **During rebase**: After each conflict resolution, run `./gradlew :mobile:assembleStmobileDebug` to verify compile
3. **Post-merge**: 
   - Full debug build
   - Run existing tests
   - Manual UI verification:
     - Shuffle/repeat/autoplay toast labels appear
     - Cast button in gear menu, Speed button in player top-right
     - Comments button in You panel
     - New upstream features work (nav bar styles, Ambient glow speed, MeeTune Comments button, etc.)
4. **CI**: Push to test branch, verify GitHub Actions build succeeds
5. **Release**: Tag v3.7.0-fork (or v3.7.0-fury), trigger release workflow

---

## Open Questions

1. **Version naming**: Adopt upstream "Fuego" (v3.7.0 Fuego) as decided.
2. **MediaServiceCore**: Adopt upstream's submodule commit as decided.
3. **CI config**: Keep arm64-v8a only single APK as decided.
4. **Rebase vs Merge**: Rebase confirmed (cleaner history).
5. ~~**Video.isMusic fix**: Resolved - keep fork fix.~~

---

## Recommended Next Steps

1. **Start rebase**: `git rebase upstream/main`
2. **Resolve conflicts** in priority order:
   - `mobile/build.gradle` (version) - easiest: adopt upstream 3.7.0 Fuego
   - `MeeTunePlayerSkin.java` - medium: apply upstream, then re-add shuffle/repeat/autoplay toast labels
   - `MobilePlaybackActivity.java` + `activity_mobile_playback.xml` - hardest: apply upstream, then re-add Cast→Speed swap (Cast to gear menu, Speed to player top-right)
   - `MobileBrowseActivity.java` + `activity_mobile_browse.xml` - **discard fork's comments button** (adopt upstream You tab layout)
   - `Video.java` - keep fork's `Video.isMusic` fix (apply on top)
   - MediaServiceCore submodule: update to upstream's commit
   - CI workflow: preserve arm64-v8a single APK config
3. **Test build** after each resolution: `./gradlew :mobile:assembleStmobileDebug`
4. **Final verification** and push