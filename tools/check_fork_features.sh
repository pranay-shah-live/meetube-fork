#!/usr/bin/env bash
# MEETUBE(fork): fail if a fork feature silently disappears (e.g. in an upstream merge).
# One present-token per feature; run locally before pushing a merge, and in CI (build.yml).
# When a feature is intentionally removed, update AGENTS.md's fork-feature list AND this script together.
set -u
cd "$(dirname "$0")/.." || exit 1

fail=0
need() { # <file> <literal token> <feature>
    if ! grep -qF -- "$2" "$1" 2>/dev/null; then
        echo "MISSING fork feature: $3 (no '$2' in $1)"
        fail=1
    fi
}
must_not() { # <file> <literal token> <feature>
    if grep -qF -- "$2" "$1" 2>/dev/null; then
        echo "REMOVED-BY-FORK feature is back: $3 (found '$2' in $1)"
        fail=1
    fi
}

PLAY=activity_mobile_playback.xml
SKIN=MeeTunePlayerSkin.java
ACT=MobilePlaybackActivity.java
BROWSE_L=activity_mobile_browse.xml
BROWSE_J=MobileBrowseActivity.java
BASE=mobile/src/stmobile
LAY=$BASE/res/layout
JAVA=$BASE/java/com/newtube/mobile/ui

# Speed<->Cast swaps (a2fe8fa9, 7ea21a84, c875f4a3)
need "$LAY/$PLAY" '@+id/mobile_player_speed' 'Speed in watch-player top trio'
must_not "$LAY/$PLAY" '@+id/mobile_player_cast' 'Cast back in watch-player top trio'
need "$JAVA/playback/$ACT" 'mSpeedButton = findViewById(R.id.mobile_player_speed)' 'Speed top-trio wiring'
need "$JAVA/playback/$ACT" 'R.drawable.ic_mobile_cast, R.string.mobile_cast_button' 'Cast in gear menu'
need "$LAY/meetune_player.xml" 'meetune_player_speed' 'MeeTune below-volume Speed button'
must_not "$LAY/meetune_player.xml" 'meetune_player_cast' 'Cast back below MeeTune volume bar'
need "$JAVA/playback/$SKIN" 'void speed();' 'MeeTune Controls.speed()'
need "$JAVA/playback/$SKIN" 'mControls::speed' 'MeeTune Speed button wiring'
need "$JAVA/playback/$ACT" 'public void speed()' 'Speed button implementation'

# You-panel Comments button + shuffle-mode toast (a2fe8fa9)
need "$LAY/$BROWSE_L" 'mobile_you_comments' 'You-panel Comments button (layout)'
need "$JAVA/browse/$BROWSE_J" 'R.id.mobile_you_comments' 'You-panel Comments button (click)'
need "$JAVA/playback/$SKIN" 'chat-bubble label above the mode button' 'Shuffle-mode toast label'

# MeeTune launch default (4e095916), personalized Home, audio picker, lyric jump, volume (post-3.7.5 delta)
need "$JAVA/browse/$BROWSE_J" 'default to MeeTune on cold launch' 'MeeTune launch default'
need "$JAVA/meetune/MeeTune.java" 'injectTunedShelves' 'Personalized MeeTune Home shelves'
need "$JAVA/meetune/MeeTune.java" 'i < 40 && rows.size() < 5' 'becauseYouPlayed wider limits'
need "$JAVA/playback/$SKIN" 'showAudioQualityPicker' 'Audio quality picker'
need "$JAVA/playback/$SKIN" 'scrollToLyric(' 'Jump to current lyric line'
need "$JAVA/playback/$SKIN" 'setMax(38)' '200% volume bar sync'
need "$JAVA/playback/$ACT" 'MUSIC_SPEED_PRESETS' 'Music/podcast speed presets'
need "$JAVA/playback/NowPlayingWidget.java" 'PlaybackStateCompat.STATE_PLAYING' 'Widget play/pause from session state'

# Spotify Recently Played + Top Tracks import (d773698d et al.)
need "$JAVA/meetune/MeeTuneSpotify.java" 'RECENT_ID' 'Spotify Recently Played entry'
need "$JAVA/meetune/MeeTuneSpotify.java" 'recentTracks(' 'Spotify recentTracks()'
need "$JAVA/meetune/MeeTuneSpotify.java" 'topTracks(' 'Spotify topTracks()'

# Own-repo updates (2549e623, d5b75967)
need "common/src/main/res/values/update_urls.xml" 'pranay-shah-live/meetube-fork/releases' 'update_urls own repo'
need "tools/update_manifest.py" 'pranay-shah-live/meetube-fork' 'update_manifest own repo'

# No Games (946189d1, 014c50d6)
must_not "$JAVA/playback/$SKIN" 'GamesPage' 'Games code in MeeTunePlayerSkin'
must_not "$LAY/meetune_player.xml" 'meetune_player_games_stub' 'Games stub in MeeTune player'
if [ -e "$JAVA/meetune/games/GamesPage.java" ]; then
    echo "REMOVED-BY-FORK feature is back: Games package"
    fail=1
fi

[ "$fail" -eq 0 ] && echo "All fork features present."
exit "$fail"
