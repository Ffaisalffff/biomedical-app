package com.faisal.engineer;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.Xml;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.EditText;
import android.widget.GridLayout;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.SeekBar;
import android.widget.TextView;

import org.xmlpull.v1.XmlPullParser;

import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.TimeZone;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

public class MainActivity extends Activity {
    static final int BG = Color.rgb(0xEE, 0xF4, 0xF1);
    static final int TEXT = Color.rgb(0x10, 0x23, 0x1F);
    static final int MUTED = Color.rgb(0x5B, 0x72, 0x69);
    static final int BORDER = Color.rgb(0xD3, 0xE0, 0xDA);
    static final int PRIMARY = Color.rgb(0x00, 0x93, 0x6F);
    static final int PRIMARY_SOFT = Color.rgb(0xD9, 0xF2, 0xE8);
    static final int AMBER = Color.rgb(0xB9, 0x7A, 0x14);
    static final int AMBER_SOFT = Color.rgb(0xFB, 0xEE, 0xD3);
    static final int DANGER = Color.rgb(0xC2, 0x3B, 0x34);
    static final int DANGER_SOFT = Color.rgb(0xFB, 0xE3, 0xE1);
    static final int MONITOR = Color.rgb(0x06, 0x2A, 0x33);
    static final int MONITOR2 = Color.rgb(0x0A, 0x38, 0x44);
    static final int PULSE = Color.rgb(0x2E, 0xE6, 0xA8);
    static final int PULSE_TEXT = Color.rgb(0x9F, 0xD8, 0xC4);

    private static final String CODE_HASH =
            "fc47b34e36f4032acd1ca2192a7b9b097011ccbfe3d8e27b04bb6999e000578d";

    private final String[] sections = {"اليوم", "وظائف", "خارطة", "صيانة", "مواقع",
            "محاكاة", "أجهزة", "مشاريع", "مذاكرة", "قائمتي"};
    private final String[] sectionIcons = {"📰", "💼", "🗺", "🔧", "🌐", "📈", "🩺", "💡", "🎓", "☑"};

    private int section = 0;
    private LinearLayout content;
    private final List<Button> tabButtons = new ArrayList<>();
    private String code = "";
    private TextView dotsView;
    private TextView lockError;

    private final FeedState todayFeed = new FeedState(true);
    private final FeedState jobsFeed = new FeedState(false);
    private String todayFilter = "الكل";
    private int studyIndex = 0;
    private boolean studyRevealed = false;
    private int bpm = 72;
    private final ExecutorService executor = Executors.newFixedThreadPool(4);

    static class FeedItem {
        String title, link, source, category;
        long date;
    }

    static class FeedState {
        final boolean today;
        List<FeedItem> items = new ArrayList<>();
        boolean loading = false;
        boolean failed = false;
        boolean loadedOnce = false;
        long lastUpdated = 0;
        FeedState(boolean today) { this.today = today; }
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        showLock();
    }

    @Override
    protected void onDestroy() {
        executor.shutdownNow();
        super.onDestroy();
    }

    private int dp(int v) {
        return Math.round(v * getResources().getDisplayMetrics().density);
    }

    private GradientDrawable round(int color, int radius) {
        GradientDrawable d = new GradientDrawable();
        d.setColor(color);
        d.setCornerRadius(dp(radius));
        return d;
    }

    private GradientDrawable cardBg() {
        GradientDrawable d = round(Color.WHITE, 16);
        d.setStroke(dp(1), BORDER);
        return d;
    }

    private TextView tv(String s, float size, int color, boolean bold) {
        TextView t = new TextView(this);
        t.setText(s);
        t.setTextSize(size);
        t.setTextColor(color);
        t.setLineSpacing(0, 1.25f);
        if (bold) t.setTypeface(Typeface.DEFAULT_BOLD);
        return t;
    }

    private LinearLayout col(int spacing) {
        LinearLayout l = new LinearLayout(this);
        l.setOrientation(LinearLayout.VERTICAL);
        l.setLayoutDirection(View.LAYOUT_DIRECTION_RTL);
        if (spacing > 0) l.setDividerPadding(dp(spacing));
        return l;
    }

    private LinearLayout.LayoutParams matchWrap(int bottomMargin) {
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        p.bottomMargin = dp(bottomMargin);
        return p;
    }

    private LinearLayout card() {
        LinearLayout c = col(0);
        c.setPadding(dp(16), dp(16), dp(16), dp(16));
        c.setBackground(cardBg());
        return c;
    }

    private TextView pill(String s, boolean amber, boolean danger) {
        TextView t = tv(s, 12, danger ? DANGER : amber ? AMBER : PRIMARY, true);
        t.setPadding(dp(10), dp(4), dp(10), dp(4));
        t.setBackground(round(danger ? DANGER_SOFT : amber ? AMBER_SOFT : PRIMARY_SOFT, 20));
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        p.bottomMargin = dp(8);
        t.setLayoutParams(p);
        return t;
    }

    private void addHeader(LinearLayout parent, String title, String subtitle) {
        TextView t = tv(title, 20, TEXT, true);
        parent.addView(t, matchWrap(2));
        parent.addView(tv(subtitle, 14, MUTED, false), matchWrap(12));
    }

    // ---------- Lock ----------
    private void showLock() {
        code = "";
        LinearLayout root = col(0);
        root.setGravity(Gravity.CENTER_HORIZONTAL);
        root.setPadding(dp(24), dp(40), dp(24), dp(24));
        root.setBackgroundColor(MONITOR);

        TextView lock = tv("🔒", 34, PULSE, false);
        lock.setGravity(Gravity.CENTER);
        lock.setBackground(round(Color.argb(36, 0x2E, 0xE6, 0xA8), 24));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(dp(84), dp(84));
        lp.bottomMargin = dp(22);
        root.addView(lock, lp);

        root.addView(tv("Faisal Engineer App", 26, Color.WHITE, true), matchWrap(8));
        TextView sub = tv("أدخل رمز الدخول لفتح التطبيق", 15, PULSE_TEXT, false);
        sub.setGravity(Gravity.CENTER);
        root.addView(sub, matchWrap(20));

        dotsView = tv("○  ○  ○", 22, PULSE, true);
        dotsView.setGravity(Gravity.CENTER);
        dotsView.setLayoutDirection(View.LAYOUT_DIRECTION_LTR);
        root.addView(dotsView, matchWrap(8));

        lockError = tv("", 14, Color.rgb(0xFF, 0x8A, 0x80), false);
        lockError.setGravity(Gravity.CENTER);
        root.addView(lockError, matchWrap(16));

        String[][] rows = {{"1", "2", "3"}, {"4", "5", "6"}, {"7", "8", "9"}, {"", "0", "⌫"}};
        for (String[] row : rows) {
            LinearLayout r = new LinearLayout(this);
            r.setOrientation(LinearLayout.HORIZONTAL);
            r.setGravity(Gravity.CENTER);
            r.setLayoutDirection(View.LAYOUT_DIRECTION_LTR);
            for (String key : row) {
                Button b = new Button(this);
                b.setText(key);
                b.setTextSize(20);
                b.setTextColor(Color.WHITE);
                b.setAllCaps(false);
                b.setBackground(key.isEmpty() ? null : round(Color.argb(26, 255, 255, 255), 32));
                b.setEnabled(!key.isEmpty());
                final String k = key;
                b.setOnClickListener(v -> tapKey(k));
                LinearLayout.LayoutParams bp = new LinearLayout.LayoutParams(dp(64), dp(64));
                bp.setMargins(dp(9), dp(7), dp(9), dp(7));
                r.addView(b, bp);
            }
            root.addView(r);
        }

        ScrollView scroll = new ScrollView(this);
        scroll.setBackgroundColor(MONITOR);
        scroll.addView(root);
        setContentView(scroll);
    }

    private void tapKey(String key) {
        lockError.setText("");
        if (key.equals("⌫")) {
            if (!code.isEmpty()) code = code.substring(0, code.length() - 1);
        } else if (code.length() < 3) {
            code += key;
        }
        StringBuilder dots = new StringBuilder();
        for (int i = 0; i < 3; i++) {
            if (i > 0) dots.append("  ");
            dots.append(i < code.length() ? "●" : "○");
        }
        dotsView.setText(dots.toString());
        if (code.length() == 3) {
            if (sha256(code).equals(CODE_HASH)) {
                showHome();
            } else {
                lockError.setText("الرمز غير صحيح");
                code = "";
                dotsView.setText("○  ○  ○");
            }
        }
    }

    private String sha256(String s) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256")
                    .digest(s.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : digest) sb.append(String.format(Locale.US, "%02x", b));
            return sb.toString();
        } catch (Exception e) {
            return "";
        }
    }

    // ---------- Home ----------
    private void showHome() {
        LinearLayout root = col(0);
        root.setPadding(dp(14), dp(14), dp(14), dp(24));
        root.setBackgroundColor(BG);
        root.addView(banner(), matchWrap(14));
        root.addView(tabsCard(), matchWrap(14));
        content = col(0);
        root.addView(content);
        ScrollView scroll = new ScrollView(this);
        scroll.setBackgroundColor(BG);
        scroll.addView(root);
        setContentView(scroll);
        renderSection();
    }

    private View banner() {
        LinearLayout b = col(0);
        b.setPadding(dp(18), dp(18), dp(18), dp(18));
        GradientDrawable g = new GradientDrawable(
                GradientDrawable.Orientation.TL_BR, new int[]{MONITOR, MONITOR2});
        g.setCornerRadius(dp(24));
        b.setBackground(g);

        LinearLayout top = new LinearLayout(this);
        top.setOrientation(LinearLayout.HORIZONTAL);
        top.setGravity(Gravity.CENTER_VERTICAL);
        TextView city = tv("الرياض", 12, PULSE_TEXT, true);
        top.addView(city, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1));
        Button lockBtn = new Button(this);
        lockBtn.setText("🔒 اقفل");
        lockBtn.setTextSize(12);
        lockBtn.setTextColor(Color.WHITE);
        lockBtn.setAllCaps(false);
        lockBtn.setBackground(round(Color.argb(31, 255, 255, 255), 20));
        lockBtn.setOnClickListener(v -> showLock());
        top.addView(lockBtn);
        b.addView(top, matchWrap(10));

        b.addView(tv("كل شي يخص تخصصك، في مكان واحد", 22, Color.WHITE, true), matchWrap(4));
        b.addView(tv("Faisal Engineer App — الهندسة الطبية الحيوية", 14,
                Color.rgb(0xCF, 0xE8, 0xDE), false), matchWrap(8));
        WaveView wave = new WaveView(PULSE);
        b.addView(wave, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, dp(44)));

        LinearLayout chips = new LinearLayout(this);
        chips.setOrientation(LinearLayout.HORIZONTAL);
        String[] chipTexts = {Data.DEVICES.length + " جهاز",
                Data.ROADMAP.length + " خطوة مهنية",
                Data.QUESTIONS.length + " سؤال مذاكرة"};
        for (String c : chipTexts) {
            TextView chip = tv(c, 12, Color.WHITE, true);
            chip.setPadding(dp(10), dp(5), dp(10), dp(5));
            chip.setBackground(round(Color.argb(31, 255, 255, 255), 20));
            LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            p.setMarginEnd(dp(8));
            p.topMargin = dp(10);
            chips.addView(chip, p);
        }
        b.addView(chips);
        return b;
    }

    private View tabsCard() {
        GridLayout grid = new GridLayout(this);
        grid.setColumnCount(5);
        grid.setLayoutDirection(View.LAYOUT_DIRECTION_RTL);
        grid.setPadding(dp(8), dp(8), dp(8), dp(8));
        grid.setBackground(cardBg());
        tabButtons.clear();
        for (int i = 0; i < sections.length; i++) {
            final int idx = i;
            Button b = new Button(this);
            b.setText(sectionIcons[i] + "\n" + sections[i]);
            b.setTextSize(11);
            b.setAllCaps(false);
            b.setPadding(dp(2), dp(8), dp(2), dp(8));
            b.setOnClickListener(v -> {
                section = idx;
                renderSection();
            });
            GridLayout.LayoutParams p = new GridLayout.LayoutParams();
            p.width = 0;
            p.columnSpec = GridLayout.spec(GridLayout.UNDEFINED, 1f);
            p.setMargins(dp(3), dp(3), dp(3), dp(3));
            grid.addView(b, p);
            tabButtons.add(b);
        }
        return grid;
    }

    private void styleTabs() {
        for (int i = 0; i < tabButtons.size(); i++) {
            Button b = tabButtons.get(i);
            boolean active = i == section;
            b.setBackground(active ? round(PRIMARY, 12) : round(Color.TRANSPARENT, 12));
            b.setTextColor(active ? Color.WHITE : MUTED);
        }
    }

    private void renderSection() {
        styleTabs();
        content.removeAllViews();
        switch (section) {
            case 0: renderToday(); break;
            case 1: renderJobs(); break;
            case 2: renderRoadmap(); break;
            case 3: renderMaintenance(); break;
            case 4: renderSites(); break;
            case 5: renderSimulation(); break;
            case 6: renderDevices(); break;
            case 7: renderProjects(); break;
            case 8: renderStudy(); break;
            default: renderMyList(); break;
        }
    }

    private void openUrl(String url) {
        try {
            startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(url)));
        } catch (Exception ignored) {
        }
    }

    private View linkCard(String title, String subtitle, String url, String pillText) {
        LinearLayout c = card();
        if (pillText != null) c.addView(pill(pillText, true, false));
        c.addView(tv(title, 16, TEXT, true), matchWrap(4));
        c.addView(tv(subtitle, 14, MUTED, false), matchWrap(8));
        c.addView(tv("افتح الموقع الرسمي ↗", 14, PRIMARY, true));
        c.setOnClickListener(v -> openUrl(url));
        LinearLayout wrap = col(0);
        wrap.addView(c, matchWrap(12));
        return wrap;
    }

    // ---------- Live feeds ----------
    private String[][] feedQueries(boolean today) {
        if (today) return new String[][]{
                {"أخبار", "\"أجهزة طبية\" السعودية"},
                {"أخبار", "\"هندسة طبية حيوية\""},
                {"أخبار", "\"ذكاء اصطناعي\" طبي أجهزة"},
                {"مؤتمرات", "مؤتمر أجهزة طبية السعودية"},
                {"مؤتمرات", "مؤتمر هندسة طبية حيوية الرياض"},
                {"مؤتمرات", "ملتقى صحي مؤتمر الرياض أجهزة"}};
        return new String[][]{
                {"وظائف", "وظائف فني أجهزة طبية الرياض"},
                {"وظائف", "وظائف مهندس طبي حيوي السعودية"},
                {"تدريب", "تدريب أجهزة طبية تمهير"},
                {"وظائف", "biomedical engineer jobs Riyadh Saudi"}};
    }

    private void loadFeed(FeedState state) {
        if (state.loading) return;
        state.loading = true;
        state.failed = false;
        renderSection();
        executor.execute(() -> {
            List<FeedItem> all = new ArrayList<>();
            for (String[] q : feedQueries(state.today)) {
                all.addAll(fetchFeed(q[0], q[1]));
            }
            Collections.sort(all, (a, b) -> Long.compare(b.date, a.date));
            Set<String> seen = new HashSet<>();
            List<FeedItem> unique = new ArrayList<>();
            for (FeedItem item : all) {
                if (seen.add(item.link)) unique.add(item);
                if (unique.size() >= 40) break;
            }
            runOnUiThread(() -> {
                state.loading = false;
                state.loadedOnce = true;
                state.lastUpdated = System.currentTimeMillis();
                if (unique.isEmpty()) {
                    state.failed = true;
                } else {
                    state.items = unique;
                }
                if ((state.today && section == 0) || (!state.today && section == 1)) {
                    renderSection();
                }
            });
        });
    }

    private List<FeedItem> fetchFeed(String category, String query) {
        List<FeedItem> result = new ArrayList<>();
        HttpURLConnection conn = null;
        try {
            String url = "https://news.google.com/rss/search?q="
                    + URLEncoder.encode(query, "UTF-8") + "&hl=ar&gl=SA&ceid=SA:ar";
            conn = (HttpURLConnection) new URL(url).openConnection();
            conn.setConnectTimeout(20000);
            conn.setReadTimeout(20000);
            conn.setRequestProperty("User-Agent", "Mozilla/5.0");
            try (InputStream in = conn.getInputStream()) {
                XmlPullParser parser = Xml.newPullParser();
                parser.setInput(in, "UTF-8");
                FeedItem current = null;
                String field = null;
                int event = parser.getEventType();
                while (event != XmlPullParser.END_DOCUMENT) {
                    if (event == XmlPullParser.START_TAG) {
                        field = parser.getName();
                        if ("item".equals(field)) current = new FeedItem();
                    } else if (event == XmlPullParser.TEXT && current != null && field != null) {
                        String text = parser.getText().trim();
                        if (!text.isEmpty()) {
                            switch (field) {
                                case "title": current.title = text; break;
                                case "link": current.link = text; break;
                                case "source": current.source = text; break;
                                case "pubDate": current.date = parseDate(text); break;
                            }
                        }
                    } else if (event == XmlPullParser.END_TAG) {
                        if ("item".equals(parser.getName()) && current != null) {
                            if (current.title != null && current.link != null
                                    && current.link.startsWith("http")) {
                                current.category = category;
                                if (current.source == null) current.source = "Google News";
                                result.add(current);
                            }
                            current = null;
                        }
                        field = null;
                    }
                    event = parser.next();
                }
            }
        } catch (Exception ignored) {
        } finally {
            if (conn != null) conn.disconnect();
        }
        return result;
    }

    private long parseDate(String s) {
        try {
            SimpleDateFormat f = new SimpleDateFormat(
                    "EEE, dd MMM yyyy HH:mm:ss zzz", Locale.US);
            Date d = f.parse(s);
            return d == null ? 0 : d.getTime();
        } catch (Exception e) {
            return 0;
        }
    }

    private String formatDate(long millis) {
        SimpleDateFormat f = new SimpleDateFormat("d MMM، h:mm a", new Locale("ar", "SA"));
        f.setTimeZone(TimeZone.getTimeZone("Asia/Riyadh"));
        return f.format(new Date(millis));
    }

    private View refreshBar(FeedState state) {
        LinearLayout c = card();
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        row.setGravity(Gravity.CENTER_VERTICAL);
        Button b = new Button(this);
        b.setText(state.loading ? "يحدّث…" : "↻ حدّث الآن");
        b.setTextColor(Color.WHITE);
        b.setAllCaps(false);
        b.setBackground(round(PRIMARY, 24));
        b.setEnabled(!state.loading);
        b.setOnClickListener(v -> loadFeed(state));
        row.addView(b);
        TextView last = tv("آخر تحديث\n" + (state.lastUpdated == 0
                ? "لسا ما تحدّث" : formatDate(state.lastUpdated)), 12, MUTED, false);
        last.setGravity(Gravity.END);
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(
                0, ViewGroup.LayoutParams.WRAP_CONTENT, 1);
        p.setMarginStart(dp(12));
        row.addView(last, p);
        c.addView(row);
        LinearLayout wrap = col(0);
        wrap.addView(c, matchWrap(12));
        return wrap;
    }

    private View liveItemCard(FeedItem item) {
        LinearLayout c = card();
        LinearLayout meta = new LinearLayout(this);
        meta.setOrientation(LinearLayout.HORIZONTAL);
        meta.setGravity(Gravity.CENTER_VERTICAL);
        TextView p = pill(item.category, !item.category.equals("أخبار"), false);
        meta.addView(p);
        TextView src = tv(item.source + (item.date > 0 ? " • " + formatDate(item.date) : ""),
                12, MUTED, false);
        LinearLayout.LayoutParams sp = new LinearLayout.LayoutParams(
                0, ViewGroup.LayoutParams.WRAP_CONTENT, 1);
        sp.setMarginStart(dp(8));
        meta.addView(src, sp);
        c.addView(meta);
        c.addView(tv(item.title, 16, TEXT, true), matchWrap(8));
        c.addView(tv("افتح الخبر ↗", 14, PRIMARY, true));
        c.setOnClickListener(v -> openUrl(item.link));
        LinearLayout wrap = col(0);
        wrap.addView(c, matchWrap(12));
        return wrap;
    }

    private void addFeedStatus(FeedState state, String loadingText, String failText) {
        if (state.loading && state.items.isEmpty()) {
            LinearLayout c = card();
            c.addView(tv(loadingText, 15, TEXT, false));
            content.addView(c, matchWrap(12));
        } else if (state.failed && state.items.isEmpty()) {
            LinearLayout c = card();
            c.addView(tv(failText, 15, DANGER, false));
            content.addView(c, matchWrap(12));
        }
    }

    private void renderToday() {
        addHeader(content, "خلاصة اليوم",
                "أخبار الأجهزة الطبية والذكاء الطبي والمؤتمرات");
        content.addView(refreshBar(todayFeed));
        LinearLayout filters = new LinearLayout(this);
        filters.setOrientation(LinearLayout.HORIZONTAL);
        for (String f : new String[]{"الكل", "أخبار", "مؤتمرات"}) {
            Button b = new Button(this);
            b.setText(f);
            b.setAllCaps(false);
            boolean active = f.equals(todayFilter);
            b.setBackground(active ? round(PRIMARY, 24) : cardBg());
            b.setTextColor(active ? Color.WHITE : MUTED);
            b.setOnClickListener(v -> {
                todayFilter = f;
                renderSection();
            });
            LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            p.setMarginEnd(dp(8));
            p.bottomMargin = dp(12);
            filters.addView(b, p);
        }
        content.addView(filters);
        addFeedStatus(todayFeed, "نجيب أحدث الأخبار والمؤتمرات…",
                "ما قدرنا نجيب الأخبار، تأكد من النت واضغط حدّث الآن.");
        int shown = 0;
        for (FeedItem item : todayFeed.items) {
            if (todayFilter.equals("الكل") || item.category.equals(todayFilter)) {
                content.addView(liveItemCard(item));
                shown++;
            }
        }
        if (shown == 0 && todayFeed.loadedOnce && !todayFeed.loading && !todayFeed.failed) {
            LinearLayout c = card();
            c.addView(tv("ما فيه عناصر بهذا القسم حالياً، جرّب التحديث.", 15, MUTED, false));
            content.addView(c, matchWrap(12));
        }
        if (!todayFeed.loadedOnce && !todayFeed.loading) loadFeed(todayFeed);
    }

    private void renderJobs() {
        addHeader(content, "الوظائف وفرص التدريب", "فرص حية بالسعودية");
        content.addView(refreshBar(jobsFeed));
        addFeedStatus(jobsFeed, "نجيب أحدث الوظائف والتدريب…",
                "ما قدرنا نجيب الفرص، تأكد من النت واضغط حدّث الآن.");
        for (FeedItem item : jobsFeed.items) content.addView(liveItemCard(item));
        addHeader(content, "بوابات رسمية", "اضغط أي بطاقة لفتح الموقع الرسمي");
        content.addView(linkCard("جدارات — بوابة التوظيف الحكومي",
                "وظائف القطاعين العام والخاص بالرياض", "https://jadarat.sa/", "فرصة"));
        content.addView(linkCard("تمهير — التدريب على رأس العمل",
                "فرص تدريب الخريجين عبر طاقات", "https://www.taqat.sa/", "فرصة"));
        content.addView(linkCard("مستشفى الملك فيصل التخصصي — التوظيف",
                "وظائف وتدريب بالرياض", "https://www.kfshrc.edu.sa/careers", "فرصة"));
        if (!jobsFeed.loadedOnce && !jobsFeed.loading) loadFeed(jobsFeed);
    }

    // ---------- Static sections ----------
    private void renderRoadmap() {
        addHeader(content, "خارطة طريقك المهنية بالرياض",
                "شهادات وتدريب ووظائف مرتبة بالأولوية");
        for (String[] item : Data.ROADMAP) {
            LinearLayout c = card();
            LinearLayout row = new LinearLayout(this);
            row.setOrientation(LinearLayout.HORIZONTAL);
            row.setGravity(Gravity.CENTER_VERTICAL);
            TextView num = tv(item[0], 15, Color.WHITE, true);
            num.setGravity(Gravity.CENTER);
            num.setBackground(round(MONITOR, 15));
            row.addView(num, new LinearLayout.LayoutParams(dp(30), dp(30)));
            TextView title = tv(item[1], 16, TEXT, true);
            LinearLayout.LayoutParams tp = new LinearLayout.LayoutParams(
                    0, ViewGroup.LayoutParams.WRAP_CONTENT, 1);
            tp.setMarginStart(dp(10));
            row.addView(title, tp);
            row.addView(pill(item[2], false, false));
            c.addView(row, matchWrap(8));
            c.addView(tv(item[3], 14, MUTED, false), matchWrap(8));
            c.addView(tv("◀ " + item[4], 14, PRIMARY, true));
            content.addView(c, matchWrap(12));
        }
    }

    private void renderMaintenance() {
        addHeader(content, "صيانة الأجهزة", "أعطال شائعة وخطوات فحص لكل جهاز");
        LinearLayout warn = col(0);
        warn.setPadding(dp(14), dp(14), dp(14), dp(14));
        warn.setBackground(round(DANGER_SOFT, 16));
        warn.addView(tv("⚠ السلامة أولاً: افصل الطاقة وتحقق قبل أي فحص داخلي.",
                14, DANGER, true));
        content.addView(warn, matchWrap(12));

        EditText search = new EditText(this);
        search.setHint("ابحث عن جهاز");
        search.setSingleLine(true);
        search.setPadding(dp(14), dp(12), dp(14), dp(12));
        search.setBackground(cardBg());
        content.addView(search, matchWrap(12));

        LinearLayout list = col(0);
        content.addView(list);
        Runnable fill = () -> {
            list.removeAllViews();
            String q = search.getText().toString().trim();
            for (int i = 0; i < Data.DEVICES.length; i++) {
                if (!q.isEmpty() && !Data.DEVICES[i][0].contains(q)) continue;
                final int idx = i;
                LinearLayout c = card();
                LinearLayout row = new LinearLayout(this);
                row.setOrientation(LinearLayout.HORIZONTAL);
                row.setGravity(Gravity.CENTER_VERTICAL);
                row.addView(deviceIcon());
                TextView name = tv(Data.DEVICES[i][0], 16, TEXT, true);
                LinearLayout.LayoutParams np = new LinearLayout.LayoutParams(
                        0, ViewGroup.LayoutParams.WRAP_CONTENT, 1);
                np.setMarginStart(dp(12));
                row.addView(name, np);
                row.addView(tv("‹", 22, MUTED, false));
                c.addView(row);
                c.setOnClickListener(v -> renderDeviceDetail(idx, 3));
                list.addView(c, matchWrap(12));
            }
        };
        fill.run();
        search.addTextChangedListener(new TextWatcher() {
            public void beforeTextChanged(CharSequence s, int a, int b, int c) {}
            public void onTextChanged(CharSequence s, int a, int b, int c) { fill.run(); }
            public void afterTextChanged(Editable s) {}
        });
    }

    private TextView deviceIcon() {
        TextView icon = tv("🩺", 20, PULSE, false);
        icon.setGravity(Gravity.CENTER);
        icon.setBackground(round(MONITOR, 12));
        icon.setLayoutParams(new LinearLayout.LayoutParams(dp(44), dp(44)));
        return icon;
    }

    private void renderDevices() {
        addHeader(content, "موسوعة الأجهزة الطبية",
                "مبدأ العمل والمكونات والأعطال والصيانة");
        for (int i = 0; i < Data.DEVICES.length; i++) {
            final int idx = i;
            LinearLayout c = card();
            LinearLayout row = new LinearLayout(this);
            row.setOrientation(LinearLayout.HORIZONTAL);
            row.addView(deviceIcon());
            LinearLayout texts = col(0);
            texts.addView(tv(Data.DEVICES[i][0], 16, TEXT, true), matchWrap(4));
            TextView principle = tv(Data.DEVICES[i][1], 14, MUTED, false);
            principle.setMaxLines(2);
            texts.addView(principle);
            LinearLayout.LayoutParams tp = new LinearLayout.LayoutParams(
                    0, ViewGroup.LayoutParams.WRAP_CONTENT, 1);
            tp.setMarginStart(dp(12));
            row.addView(texts, tp);
            c.addView(row);
            c.setOnClickListener(v -> renderDeviceDetail(idx, 6));
            content.addView(c, matchWrap(12));
        }
    }

    private void renderDeviceDetail(int idx, int backSection) {
        content.removeAllViews();
        Button back = new Button(this);
        back.setText("رجوع ›");
        back.setAllCaps(false);
        back.setTextColor(PRIMARY);
        back.setBackground(round(PRIMARY_SOFT, 20));
        back.setOnClickListener(v -> {
            section = backSection;
            renderSection();
        });
        LinearLayout.LayoutParams bp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        bp.bottomMargin = dp(12);
        content.addView(back, bp);
        addHeader(content, Data.DEVICES[idx][0], "مبدأ العمل والأعطال وخطوات الفحص والسلامة");

        LinearLayout c1 = card();
        c1.addView(pill("مبدأ العمل", false, false));
        c1.addView(tv(Data.DEVICES[idx][1], 15, TEXT, false));
        content.addView(c1, matchWrap(12));

        LinearLayout c2 = card();
        c2.addView(pill("الأعطال الشائعة", false, true));
        for (String fault : Data.DEVICES[idx][2].split("\\|")) {
            c2.addView(tv("⚠ " + fault, 15, DANGER, false), matchWrap(6));
        }
        content.addView(c2, matchWrap(12));

        LinearLayout c3 = card();
        c3.addView(pill("خطوات الفحص", false, false));
        String[] checks = Data.DEVICES[idx][3].split("\\|");
        for (int i = 0; i < checks.length; i++) {
            c3.addView(tv((i + 1) + ". " + checks[i], 15, TEXT, false), matchWrap(6));
        }
        content.addView(c3, matchWrap(12));

        LinearLayout c4 = card();
        c4.addView(pill("السلامة", false, true));
        c4.addView(tv("🛡 " + Data.DEVICES[idx][4], 15, DANGER, false));
        content.addView(c4, matchWrap(12));
    }

    private void renderSites() {
        addHeader(content, "مواقع تفيدنا", "مواقع الهندسة الطبية محلياً وعالمياً");
        addHeader(content, "محلياً — السعودية", "جهات رسمية وبوابات توظيف وتدريب");
        for (String[] s : Data.LOCAL_SITES) {
            content.addView(linkCard(s[0], "وش يفيدك: " + s[1], s[2], "محلي"));
        }
        addHeader(content, "عالمياً", "جمعيات ومعايير وبيانات بحثية");
        for (String[] s : Data.GLOBAL_SITES) {
            content.addView(linkCard(s[0], "وش يفيدك: " + s[1], s[2], "عالمي"));
        }
    }

    private void renderSimulation() {
        addHeader(content, "محاكاة الإشارات الحيوية", "ECG وPPG وEEG على لوحة مراقبة");
        LinearLayout panel = col(0);
        panel.setPadding(dp(16), dp(16), dp(16), dp(16));
        panel.setBackground(round(MONITOR, 16));
        TextView bpmLabel = tv("ECG          " + bpm + " BPM", 16, PULSE, true);
        panel.addView(bpmLabel, matchWrap(6));
        panel.addView(new WaveView(PULSE), new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, dp(70)));
        panel.addView(tv("PPG", 12, Color.rgb(0xF0, 0xB4, 0x4A), true), matchWrap(4));
        panel.addView(new WaveView(Color.rgb(0xF0, 0xB4, 0x4A)),
                new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(44)));
        panel.addView(tv("EEG", 12, Color.rgb(0x7C, 0xC7, 0xFF), true), matchWrap(4));
        panel.addView(new WaveView(Color.rgb(0x7C, 0xC7, 0xFF)),
                new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(44)));
        content.addView(panel, matchWrap(12));

        LinearLayout c = card();
        TextView label = tv("النبض: " + bpm + " نبضة/دقيقة", 16, TEXT, true);
        c.addView(label, matchWrap(8));
        SeekBar seek = new SeekBar(this);
        seek.setMax(120);
        seek.setProgress(bpm - 40);
        seek.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener() {
            public void onProgressChanged(SeekBar s, int progress, boolean fromUser) {
                bpm = progress + 40;
                label.setText("النبض: " + bpm + " نبضة/دقيقة");
                bpmLabel.setText("ECG          " + bpm + " BPM");
            }
            public void onStartTrackingTouch(SeekBar s) {}
            public void onStopTrackingTouch(SeekBar s) {}
        });
        c.addView(seek);
        content.addView(c, matchWrap(12));
    }

    private void renderProjects() {
        addHeader(content, "مشاريع تخرج قابلة للتنفيذ", "أفكار بمكونات وخطة عمل");
        for (String[] p : Data.PROJECTS) {
            LinearLayout c = card();
            LinearLayout row = new LinearLayout(this);
            row.setOrientation(LinearLayout.HORIZONTAL);
            row.setGravity(Gravity.CENTER_VERTICAL);
            TextView title = tv(p[0], 16, TEXT, true);
            row.addView(title, new LinearLayout.LayoutParams(
                    0, ViewGroup.LayoutParams.WRAP_CONTENT, 1));
            row.addView(pill(p[1], true, false));
            c.addView(row);
            content.addView(c, matchWrap(12));
        }
    }

    private void renderStudy() {
        addHeader(content, "مذاكرة سؤال بسؤال", "تكتيك الحل قبل الإجابة");
        String[] q = Data.QUESTIONS[studyIndex];
        LinearLayout c = card();
        c.addView(pill(q[0], false, false));
        c.addView(tv(q[1], 19, TEXT, true), matchWrap(12));
        if (studyRevealed) {
            LinearLayout box = col(0);
            box.setPadding(dp(14), dp(14), dp(14), dp(14));
            box.setBackground(round(AMBER_SOFT, 14));
            box.addView(tv("💡 تكتيك الحل", 15, AMBER, true), matchWrap(6));
            box.addView(tv(q[2], 15, TEXT, false), matchWrap(8));
            box.addView(tv(q[3], 20, PRIMARY, true));
            c.addView(box, matchWrap(12));
        }
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        Button toggle = new Button(this);
        toggle.setText(studyRevealed ? "إخفاء الحل" : "أظهر التكتيك والحل");
        toggle.setAllCaps(false);
        toggle.setTextColor(Color.WHITE);
        toggle.setBackground(round(PRIMARY, 12));
        toggle.setOnClickListener(v -> {
            studyRevealed = !studyRevealed;
            renderSection();
        });
        row.addView(toggle);
        Button next = new Button(this);
        next.setText("السؤال التالي");
        next.setAllCaps(false);
        next.setTextColor(PRIMARY);
        next.setBackground(round(PRIMARY_SOFT, 12));
        next.setOnClickListener(v -> {
            studyIndex = (studyIndex + 1) % Data.QUESTIONS.length;
            studyRevealed = false;
            renderSection();
        });
        LinearLayout.LayoutParams np = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        np.setMarginStart(dp(10));
        row.addView(next, np);
        c.addView(row, matchWrap(10));
        c.addView(tv("سؤال " + (studyIndex + 1) + " من " + Data.QUESTIONS.length,
                13, MUTED, false));
        content.addView(c, matchWrap(12));
    }

    private void renderMyList() {
        addHeader(content, "قائمتي", "مهامك ومحفوظاتك ومشاريعك المختارة");
        LinearLayout row = new LinearLayout(this);
        row.setOrientation(LinearLayout.HORIZONTAL);
        String[][] stats = {
                {String.valueOf(Data.ROADMAP.length), "خطوة مهنية"},
                {String.valueOf(Data.DEVICES.length), "جهاز"},
                {String.valueOf(Data.QUESTIONS.length), "سؤال"}};
        for (String[] s : stats) {
            LinearLayout c = card();
            c.setGravity(Gravity.CENTER_HORIZONTAL);
            TextView v = tv(s[0], 26, PRIMARY, true);
            v.setGravity(Gravity.CENTER);
            c.addView(v);
            TextView l = tv(s[1], 13, MUTED, false);
            l.setGravity(Gravity.CENTER);
            c.addView(l);
            LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(
                    0, ViewGroup.LayoutParams.WRAP_CONTENT, 1);
            p.setMarginEnd(dp(8));
            p.bottomMargin = dp(12);
            row.addView(c, p);
        }
        content.addView(row);
        LinearLayout c = card();
        c.addView(tv("اختر قسماً من الأعلى وتابع تقدمك خطوة خطوة.", 15, TEXT, false));
        content.addView(c, matchWrap(12));
    }

    class WaveView extends View {
        private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
        WaveView(int color) {
            super(MainActivity.this);
            paint.setColor(color);
            paint.setStrokeWidth(dp(2));
            paint.setStyle(Paint.Style.STROKE);
            paint.setStrokeJoin(Paint.Join.ROUND);
        }
        @Override
        protected void onDraw(Canvas canvas) {
            super.onDraw(canvas);
            double[][] pts = {{0, .55}, {.18, .55}, {.24, .4}, {.30, .55}, {.36, .55},
                    {.40, .75}, {.44, .08}, {.48, .68}, {.52, .55}, {.62, .55},
                    {.68, .38}, {.74, .55}, {1, .55}};
            Path path = new Path();
            for (int i = 0; i < pts.length; i++) {
                float x = (float) (pts[i][0] * getWidth());
                float y = (float) (pts[i][1] * getHeight());
                if (i == 0) path.moveTo(x, y); else path.lineTo(x, y);
            }
            canvas.drawPath(path, paint);
        }
    }
}
