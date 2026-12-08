package kr.retools.alloshell;

import java.net.URI;
import java.net.URISyntaxException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;

public final class RequestGuard {
    // POST endpoints that only compute and return data (no order, booking, post or account change).
    // The live site serves everything under /ops, so both the old and the /ops paths are listed.
    // To undo, remove a path here: the shell then answers 403 for it again.
    private static final Set<String> READ_ONLY_POSTS = new HashSet<>(Arrays.asList(
            "/api/guide/delivery-quote",
            "/ops/api/guide/delivery-quote",
            "/ops/api/trip/plan"));

    private RequestGuard() {
    }

    public static boolean isBlocked(String method, String url) {
        if (method == null || url == null) {
            return true;
        }
        if (url.equals("file:///android_asset/control.html")) {
            return false;
        }

        final URI uri;
        try {
            uri = new URI(url);
        } catch (URISyntaxException e) {
            return true;
        }

        String scheme = uri.getScheme();
        String host = uri.getHost();
        if (scheme == null || host == null
                || !(scheme.equalsIgnoreCase("http") || scheme.equalsIgnoreCase("https"))) {
            return true;
        }

        String normalizedMethod = method.toUpperCase(Locale.ROOT);
        String normalizedHost = host.toLowerCase(Locale.ROOT);
        boolean isAllo = normalizedHost.equals("allthatlocal.com")
                || normalizedHost.endsWith(".allthatlocal.com");
        boolean readMethod = normalizedMethod.equals("GET") || normalizedMethod.equals("HEAD");

        if (!isAllo) {
            return !readMethod;
        }

        if (readMethod || normalizedMethod.equals("OPTIONS")) {
            return false;
        }

        return !(normalizedMethod.equals("POST") && READ_ONLY_POSTS.contains(uri.getPath()));
    }
}
