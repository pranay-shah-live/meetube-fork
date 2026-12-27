#!/usr/bin/env bash
# MEETUBE(fork): fail only when a fork feature has been REMOVED, never when it is updated.
#
# Each feature is checked by presence signals (resource ids, method names) with
# any-of alternatives: a feature passes if ANY of its signals survives, so
# refactors, renames of internals, and tuning changes do not trip the guard.
# It fails only when every signal is gone - i.e. the feature itself is gone
# (the classic upstream-merge accident this guard exists to catch, b057d599).
#
# Protocol:
# - Updating a feature: if your update removes every old signal, add the new
#   signal as an alternative in the same commit. Do not delete the check.
# - Removing a feature on purpose: delete its check AND its bullet in
#   AGENTS.md ("Current state") in the same commit.
# - The must_not checks are the fork decisions that ARE an absence (no Games);
#   reversing one is a deliberate feature change - update guard + AGENTS together.
set -u
cd "$(dirname "$0")/.." || exit 1

fail=0
# need_any <feature> <token>^<file> [<token>^<file> ...]  (passes if any token found)
need_any() {
    local name=$1 spec tok file found=0
    shift
    for spec in "$@"; do
        tok=${spec%%^*}
        file=${spec#*^}
        if grep -qF -- "$tok" "$file" 2>/dev/null; then found=1; break; fi
    done
    if [ "$found" -eq 0 ]; then
        echo "MISSING fork feature: $name (no presence signal found - removed, or update the signals in this script)"
        fail=1
    fi
}
must_not() { # <file> <literal token> <feature>
    if grep -qF -- "$2" "$1" 2>/dev/null; then
        echo "REMOVED-BY-FORK feature is back: $3 (found '$2' in $1)"
        fail=1
    fi
}

LAY=mobile/src/stmobile/res/layout
JAVA=mobile/src/stmobile/java/com/newtube/mobile/ui
ACT=$JAVA/playback/MobilePlaybackActivity.java
SKIN=$JAVA/playback/MeeTunePlayerSkin.java
BROWSE_J=$JAVA/browse/MobileBrowseActivity.java
MEETUNE_J=$JAVA/meetune/MeeTune.java
SPOTIFY_J=$JAVA/meetune/MeeTuneSpotify.java

# Speed/Cast placement (a2fe8fa9, 7ea21a84, c875f4a3): speed must keep its
# prominent spots; cast must stay reachable from a menu. (Cast reappearing
# alongside speed is an update, not a removal, so it is not blocked.)
need_any 'Speed in watch-player top trio' \
    '@+id/mobile_player_speed"^'"$LAY"'/activity_mobile_playback.xml' \
    'mSpeedButton^'"$ACT"
need_any 'Cast reachable from gear/song menu' \
    'openCastPicker^'"$ACT" \
    'mobile_cast_button^'"$ACT" \
    'meetune_cast^'"$ACT"
need_any 'MeeTune below-volume Speed button' \
    'meetune_player_speed^'"$LAY"'/meetune_player.xml' \
    'meetune_player_speed^'"$SKIN" \
    'mControls::speed^'"$SKIN" \
    'void speed()^'"$SKIN"

# You-panel Comments button + shuffle-mode label (a2fe8fa9)
need_any 'You-panel Comments button' \
    'mobile_you_comments^'"$LAY"'/activity_mobile_browse.xml' \
    'mobile_you_comments^'"$BROWSE_J"
need_any 'Shuffle/repeat mode label toast' \
    'Toast.makeText^'"$SKIN" \
    'chat-bubble label^'"$SKIN" \
    'Snackbar^'"$SKIN"

# MeeTune launch default, personalized Home, audio picker, lyric follow,
# volume sync, speed presets, widget state (fork delta, kept through 3.7.8)
need_any 'MeeTune launch default' \
    'MeeTuneActivity.class^'"$BROWSE_J" \
    'default to MeeTune^'"$BROWSE_J"
need_any 'Personalized MeeTune Home' \
    'injectTunedShelves^'"$MEETUNE_J" \
    'recordPlayedArtist^'"$MEETUNE_J" \
    'playedArtists^'"$MEETUNE_J"
need_any 'Audio quality picker' \
    'showAudioQualityPicker^'"$SKIN" \
    'audioFormats^'"$SKIN" \
    'audioFormats^'"$ACT"
need_any 'Lyric follow/jump to current line' \
    'scrollToLyric^'"$SKIN" \
    'followLyrics^'"$SKIN"
need_any 'MeeTune volume bar sync' \
    'applyPlayerVolume^'"$SKIN" \
    'setMax(38)^'"$SKIN" \
    'getStreamVolume(AudioManager.STREAM_MUSIC)^'"$SKIN"
need_any 'Music/podcast speed presets' \
    'MUSIC_SPEED_PRESETS^'"$ACT" \
    'PODCAST_SPEED_PRESETS^'"$ACT"
need_any 'Widget play/pause from session state' \
    'STATE_PLAYING^'"$JAVA/playback/NowPlayingWidget.java" \
    'getPlaybackState^'"$JAVA/playback/NowPlayingWidget.java"

# Spotify Recently Played + Top Tracks import (d773698d et al.)
need_any 'Spotify Recently Played import' \
    'RECENT_ID^'"$SPOTIFY_J" \
    'recentTracks^'"$SPOTIFY_J" \
    'Recently Played^'"$SPOTIFY_J"
need_any 'Spotify Top Tracks import' \
    'TOP_ID^'"$SPOTIFY_J" \
    'topTracks^'"$SPOTIFY_J" \
    'Top Tracks^'"$SPOTIFY_J"

# Own-repo updates (2549e623, d5b75967): the repo slug IS the feature.
need_any 'update_urls own repo' \
    'pranay-shah-live/meetube-fork^common/src/main/res/values/update_urls.xml'
need_any 'update_manifest own repo' \
    'pranay-shah-live/meetube-fork^tools/update_manifest.py'

# No Games (946189d1, 014c50d6): absence is the fork decision.
must_not "$SKIN" 'GamesPage' 'Games code in MeeTunePlayerSkin'
must_not "$LAY/meetune_player.xml" 'meetune_player_games_stub' 'Games stub in MeeTune player'
if [ -e "$JAVA/meetune/games/GamesPage.java" ]; then
    echo "REMOVED-BY-FORK feature is back: Games package"
    fail=1
fi

[ "$fail" -eq 0 ] && echo "All fork features present (presence signals found)."
exit "$fail"
