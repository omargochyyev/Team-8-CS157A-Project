package courselane;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;

public class ReviewThemes {

    private static final String[][] THEME_KEYWORDS = {
        {"clarity", "clear", "clarity", "organized", "explain", "explanations", "understandable", "structured"},
        {"workload", "workload", "homework", "assignments", "project", "time consuming", "heavy", "pace"},
        {"grading", "grading", "grade", "rubric", "fair", "curve", "criteria"},
        {"exams", "exam", "exams", "test", "quiz", "midterm", "final exanm", "finals"},
        {"attendance", "attendance", "participation", "mandatory"},
        {"availability", "office hours", "available", "responsive", "helpful", "approachable", "feedback"}
    };
    
    private static final String[] POS = {"clear","great","helpful","fair","engaging","organized","approachable","useful","solid","improved","best"};
    private static final String[] NEG = {"disorganized","unclear","hard","heavy","tough","dropped","difficult","rough","confusing","time consuming"};

    /** true if some word in text starts with kw ("explains" matches "explain", "unfair" does not match "fair") */
    private static boolean has(String text, String kw) {
        return Pattern.compile("\\b" + Pattern.quote(kw)).matcher(text).find();
    }

    public static Map<String, Integer> summarize(List<ProfessorProfile.ReviewItem> reviews) {
        Map<String, Integer> counts = new LinkedHashMap<>();
        for (String[] theme : THEME_KEYWORDS) counts.put(theme[0], 0);
        for (ProfessorProfile.ReviewItem review : reviews) {
            if (review.text == null) continue;
            String text = review.text.toLowerCase();
            for (String[] theme : THEME_KEYWORDS) {
                for (int i = 1; i < theme.length; i++) {
                    if (has(text, theme[i])) {
                        counts.put(theme[0], counts.get(theme[0]) + 1);
                        break;
                    }
                }
            }
        }
        return counts;
    }
    
    /** returns {positive, neutral, negative} review counts */
    public static int[] sentiment(List<ProfessorProfile.ReviewItem> reviews) {
        int[] out = new int[3];
        for (ProfessorProfile.ReviewItem r : reviews) {
            String t = r.text == null ? "" : r.text.toLowerCase();
            int score = 0;
            for (String w : POS) if (has(t, w)) score++;
            for (String w : NEG) if (has(t, w)) score--;
            out[score > 0 ? 0 : score < 0 ? 2 : 1]++;
        }
        return out;
    }
}
