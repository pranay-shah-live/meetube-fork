package com.newtube.mobile.ui.meetune;

import android.app.Activity;
import android.content.Context;
import android.content.SharedPreferences;

import com.google.android.material.dialog.MaterialAlertDialogBuilder;
import com.liskovsoft.smartyoutubetv2.tv.R;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Handles artist-based recommendation seeding and feed resets for MeeTune.
 * Allows users to pick favorite artists to tune their Home feed algorithm.
 */
public final class MeeTuneTaste {
    private static final String PREF_DONE = "meetune_taste_setup_done";
    private static final String PREF_ARTISTS = "meetune_taste_artists";

    public static final class Artist {
        public final String name;
        public final String genre;
        public final String browseId;

        public Artist(String name, String genre, String browseId) {
            this.name = name;
            this.genre = genre;
            this.browseId = browseId;
        }
    }

    public static final Artist[] CURATED_ARTISTS = new Artist[] {
            new Artist("Pink Floyd", "Psychedelic / Classic Rock", "UCWjtpG8CoVfBud-Gm-Lj8RA"),
            new Artist("Queen", "Classic Rock", "UCiMhD4jzUqG-IgPzUmmytRQ"),
            new Artist("The Beatles", "Pop / Rock", "UC2XdaAVUannpujzv32jcouQ"),
            new Artist("Led Zeppelin", "Hard Rock", "UC5tT_3tdffrOCeFqP1W2a0A"),
            new Artist("Metallica", "Metal / Thrash", "UCGexNm_Kw44fqabCL46abFA"),
            new Artist("Iron Maiden", "Heavy Metal", "UC9f4Bvhx-r_H9Zt0Zz_kYyA"),
            new Artist("Linkin Park", "Alternative Rock", "UCvsswwq4E_G-s6Z8xO4P7rA"),
            new Artist("Coldplay", "Pop / Alternative", "UCCZ5eQf5jYv2P_eY1Rk9Y0A"),
            new Artist("Radiohead", "Alternative / Art Rock", "UCp_pGk2sFvF3aY-n_l3V_1Q"),
            new Artist("Eminem", "Hip-Hop / Rap", "UCfM3zsQsOnfWNUppiycmBuw"),
            new Artist("Taylor Swift", "Pop", "UCi_Yf_7nE2Jk4C3_R1y4Jkg"),
            new Artist("The Weeknd", "R&B / Pop", "UC0WP5P-ufpRfjbNrmOWwLBQ"),
            new Artist("Daft Punk", "Electronic / Dance", "UC_kRk3u-9g3Y0R1v-5E1n_g"),
            new Artist("Hans Zimmer", "Soundtracks / Classical", "UC-7pEwJ3WbVvQ9bZ_kG6M-A"),
            new Artist("A.R. Rahman", "Indian / World / Film", "UC6b_r3zR-lZ2m0Z6x2g_6wA")
    };

    private MeeTuneTaste() {}

    public static boolean isSetupDone(Context context) {
        return MeeTune.prefs(context).getBoolean(PREF_DONE, false);
    }

    public static void setSetupDone(Context context, boolean done) {
        MeeTune.prefs(context).edit().putBoolean(PREF_DONE, done).apply();
    }

    public static List<Artist> getFavoriteArtists(Context context) {
        List<Artist> list = new ArrayList<>();
        String raw = MeeTune.prefs(context).getString(PREF_ARTISTS, null);
        if (raw == null || raw.isEmpty()) return list;
        try {
            JSONArray arr = new JSONArray(raw);
            for (int i = 0; i < arr.length(); i++) {
                JSONObject o = arr.optJSONObject(i);
                if (o != null) {
                    list.add(new Artist(o.optString("name"), o.optString("genre"), o.optString("browseId")));
                }
            }
        } catch (Exception ignored) {}
        return list;
    }

    public static void saveFavoriteArtists(Context context, List<Artist> artists) {
        JSONArray arr = new JSONArray();
        for (Artist a : artists) {
            try {
                JSONObject o = new JSONObject();
                o.put("name", a.name);
                o.put("genre", a.genre);
                o.put("browseId", a.browseId);
                arr.put(o);
            } catch (Exception ignored) {}
        }
        MeeTune.prefs(context).edit()
                .putString(PREF_ARTISTS, arr.toString())
                .putBoolean(PREF_DONE, true)
                .apply();
    }

    /** Reset the recommendation algorithm and feed cache completely. */
    public static void resetFeed(Context context) {
        MeeTune.prefs(context).edit()
                .remove(PREF_DONE)
                .remove(PREF_ARTISTS)
                .apply();
        MeeTune.clearHome();
    }

    /** Prompts user to pick favorite artists to tune their feed. */
    public static void showTuneDialog(Activity activity, Runnable onComplete) {
        String[] names = new String[CURATED_ARTISTS.length];
        boolean[] checked = new boolean[CURATED_ARTISTS.length];
        List<Artist> existing = getFavoriteArtists(activity);
        Set<String> existingNames = new HashSet<>();
        for (Artist ea : existing) existingNames.add(ea.name);

        for (int i = 0; i < CURATED_ARTISTS.length; i++) {
            Artist a = CURATED_ARTISTS[i];
            names[i] = a.name + " (" + a.genre + ")";
            if (existingNames.contains(a.name)) checked[i] = true;
        }

        new MaterialAlertDialogBuilder(activity, R.style.MobileAlertDialog_GlassCheck)
                .setTitle(R.string.meetune_tune_feed_title)
                .setMultiChoiceItems(names, checked, (dialog, which, isChecked) -> checked[which] = isChecked)
                .setPositiveButton(R.string.meetune_tune_feed_apply, (dialog, which) -> {
                    List<Artist> selected = new ArrayList<>();
                    for (int i = 0; i < checked.length; i++) {
                        if (checked[i]) selected.add(CURATED_ARTISTS[i]);
                    }
                    saveFavoriteArtists(activity, selected);
                    MeeTune.clearHome();
                    if (onComplete != null) onComplete.run();
                })
                .setNegativeButton(android.R.string.cancel, (dialog, which) -> {
                    setSetupDone(activity, true);
                    if (onComplete != null) onComplete.run();
                })
                .show();
    }

    /**
     * Seeds personalized shelves based on selected favorite artists into Home.
     * Also adds a shelf from artists the user has actually played (dynamic recommendations).
     */
    public static void injectTunedShelves(Context context, List<MusicApi.Shelf> shelves) {
        // Dynamic: artists the user has actually played this run
        List<String> played = MeeTune.playedArtists();
        if (!played.isEmpty()) {
            MusicApi.Shelf playedShelf = new MusicApi.Shelf();
            playedShelf.title = context.getString(R.string.meetune_based_on_played);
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

        // Curated: favorite artists from taste setup
        List<Artist> favorites = getFavoriteArtists(context);
        if (favorites.isEmpty()) return;

        MusicApi.Shelf tunedShelf = new MusicApi.Shelf();
        tunedShelf.title = context.getString(R.string.meetune_tuned_shelf_title);

        for (Artist artist : favorites) {
            try {
                List<MusicApi.Shelf> artistShelves = MusicApi.browse(context, artist.browseId, null);
                for (MusicApi.Shelf s : artistShelves) {
                    if (s.items != null && !s.items.isEmpty()) {
                        for (MusicApi.Item it : s.items) {
                            if (it.videoId != null) {
                                tunedShelf.items.add(it);
                                if (tunedShelf.items.size() >= 15) break;
                            }
                        }
                    }
                    if (tunedShelf.items.size() >= 15) break;
                }
            } catch (Exception ignored) {}
            if (tunedShelf.items.size() >= 15) break;
        }

        if (!tunedShelf.items.isEmpty()) {
            shelves.add(tunedShelf);
        }
    }
}
