package com.newtube.mobile.ui.meetune;

import android.content.Context;

import com.liskovsoft.smartyoutubetv2.tv.R;

import java.util.List;

/**
 * Handles dynamic recommendation shelves for MeeTune Home.
 * Shelves are built from artists the user has actually played,
 * not from a static curated list.
 */
public final class MeeTuneTaste {
    private MeeTuneTaste() {}

    /**
     * Seeds a shelf based on artists the user has actually played this run.
     * Added at index 0 of Home shelves.
     */
    public static void injectTunedShelves(Context context, List<MusicApi.Shelf> shelves) {
        List<String> played = MeeTune.playedArtists();
        if (played.isEmpty()) return;

        MusicApi.Shelf playedShelf = new MusicApi.Shelf();
        playedShelf.title = context.getString(com.liskovsoft.smartyoutubetv2.tv.R.string.meetune_based_on_played);
        int maxArtists = Math.min(played.size(), 5);
        for (int i = 0; i < maxArtists && playedShelf.items.size() < 15; i++) {
            String artistName = played.get(i);
            try {
                for (MusicApi.Shelf shelf : MusicApi.search(context, artistName, MusicApi.FILTERS[1])) {
                    for (MusicApi.Item item : shelf.items) {
                        if (item.kind == MusicApi.SONG && item.videoId != null) {
                            playedShelf.items.add(item);
                            if (playedShelf.items.size() >= 15) break;
                        }
                    }
                    if (playedShelf.items.size() >= 15) break;
                }
            } catch (Exception ignored) {}
        }
        if (!playedShelf.items.isEmpty()) {
            shelves.add(0, playedShelf);
        }
    }
}
