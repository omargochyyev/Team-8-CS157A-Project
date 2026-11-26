package courselane;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class ReviewThemes {

    private static final String[][] THEME_KEYWORDS = {
        {"clarity", "clear", "clarity", "organized", "explain", "explanations", "understandable", "structured"},
        {"workload", "workload", "homework", "assignments", "project", "time consuming", "heavy", "pace"},
        {"grading", "grading", "grade", "rubric", "fair", "curve", "criteria"},
        {"exams", "exam", "exams", "test", "quiz", "midterm", "final"},
        {"attendance", "attendance", "participation", "mandatory"},
        {"availability", "office hours", "available", "responsive", "helpful", "approachable", "feedback"}
    };

    public static Map<String, Integer> summarize(List<ProfessorProfile.ReviewItem> reviews) {
        Map<String, Integer> counts = new LinkedHashMap<>();
        for (String[] theme : THEME_KEYWORDS) counts.put(theme[0], 0);
        for (ProfessorProfile.ReviewItem review : reviews) {
            if (review.text == null) continue;
            String text = review.text.toLowerCase();
            for (String[] theme : THEME_KEYWORDS) {
                for (int i = 1; i < theme.length; i++) {
                    if (text.contains(theme[i])) {
                        counts.put(theme[0], counts.get(theme[0]) + 1);
                        break;
                    }
                }
            }
        }
        return counts;
    }
}
