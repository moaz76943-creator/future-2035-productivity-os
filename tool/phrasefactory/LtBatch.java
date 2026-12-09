// Reads lines "lang<TAB>id<TAB>text" on stdin, prints one JSON line per text that LanguageTool flags.
// Build/run: see lt_check.py. LanguageTool is LGPL-2.1 and is only a checking tool: no LanguageTool text ships in packs.
import java.io.*;
import java.util.*;
import org.languagetool.*;
import org.languagetool.rules.RuleMatch;

public class LtBatch {
    public static void main(String[] a) throws Exception {
        BufferedReader in = new BufferedReader(new InputStreamReader(System.in, "UTF-8"));
        PrintStream out = new PrintStream(System.out, true, "UTF-8");
        Map<String, JLanguageTool> tools = new HashMap<>();
        Set<String> unsupported = new HashSet<>();
        String line;
        while ((line = in.readLine()) != null) {
            String[] p = line.split("\t", 3);
            if (p.length < 3 || unsupported.contains(p[0])) continue;
            JLanguageTool lt = tools.get(p[0]);
            if (lt == null) {
                try { lt = new JLanguageTool(Languages.getLanguageForShortCode(p[0])); tools.put(p[0], lt); }
                catch (Exception e) { unsupported.add(p[0]); out.println("{\"unsupported\":\"" + p[0] + "\"}"); continue; }
            }
            for (RuleMatch m : lt.check(p[2])) {
                String rid = m.getRule().getId();
                if (rid.contains("UPPERCASE_SENTENCE_START") || rid.contains("PUNCTUATION") || rid.equals("SENTENCE_WHITESPACE")) continue; // our phrases are fragments without end punctuation
                out.println("{\"lang\":\"" + p[0] + "\",\"id\":\"" + p[1] + "\",\"rule\":\"" + rid + "\",\"msg\":" + quote(m.getMessage()) + "}");
            }
        }
    }
    static String quote(String s) { return "\"" + s.replace("\\", "\\\\").replace("\"", "'").replace("\n", " ") + "\""; }
}
