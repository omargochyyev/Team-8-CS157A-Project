package courselane;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Professor directory, details, rating history, trends, workload, and review themes. */
public class ProfessorProfile {

    private static final String TERM_ORDER = "FIELD(r.semester, 'Spring', 'Summer', 'Fall')";

    public static class Summary {
        public int id;
        public String name;
        public int reviewCount;
        public Double avgQuality;
        public Double avgDifficulty;
        public Double avgWorkload;
    }

    public static class CourseStat {
        public String course;
        public String title;
        public int reviewCount;
        public Double avgQuality;
        public Double avgWorkload;
    }

    public static class TermStat {
        public String course;
        public String label;
        public int reviewCount;
        public int ratedCount;
        public Double avgQuality;
        public Double avgDifficulty;
        public Double avgWorkload;
    }

    public static class ReviewItem {
        public String course;
        public String term;
        public Double quality;
        public Double difficulty;
        public Double workload;
        public String text;
        public Date date;
    }

    public static class Profile {
        public Summary summary;
        public List<CourseStat> courses = new ArrayList<>();
        public List<TermStat> history = new ArrayList<>();
        public List<TermStat> byTerm = new ArrayList<>();
        public List<TermStat> byYear = new ArrayList<>();
        public List<ReviewItem> reviews = new ArrayList<>();
        public Map<String, Integer> themes = new LinkedHashMap<>();
        public Map<String, Integer> timing = new LinkedHashMap<>();
        public int[] sentiment = new int[3];
        public Double trend;
        public Double slope;
        public String trendLabel = "Not enough data";
        public String latestTermLabel;
    }

    private static Double dbl(ResultSet rs, int col) throws SQLException {
        double v = rs.getDouble(col);
        return rs.wasNull() ? null : v;
    }

    private static double round2(double v) {
        return Math.round(v * 100.0) / 100.0;
    }

    public static String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    public static String fmt(Double d) {
        return d == null ? "n/a" : String.format("%.1f", d);
    }

    public static List<Summary> search(String text) throws SQLException {
        try (Connection con = Db.get()) {
            return summaries(con, null, text);
        }
    }
    
    public static List<Summary> search(String text, String course, Double minQuality, String sort)
            throws SQLException {
        StringBuilder sql = new StringBuilder(
            "SELECT p.professor_id, p.first_name, p.last_name, COUNT(r.review_id), "
          + "AVG(r.quality_rating), AVG(r.difficulty_rating), AVG(r.workload_hours) "
          + "FROM Professor p LEFT JOIN Review r ON r.professor_id = p.professor_id AND r.is_visible = 1 WHERE 1=1 ");
        List<Object> args = new ArrayList<>();
        if (text != null && !text.isBlank()) {
            sql.append("AND CONCAT(p.first_name, ' ', p.last_name) LIKE ? ");
            args.add("%" + text.trim() + "%");
        }
        if (course != null && course.contains("|")) {
            String[] c = course.split("\\|");
            sql.append("AND EXISTS (SELECT 1 FROM Section s WHERE s.professor_id = p.professor_id "
                     + "AND s.subject_code = ? AND s.course_number = ?) ");
            args.add(c[0]); args.add(c[1]);
        }
        sql.append("GROUP BY p.professor_id, p.first_name, p.last_name ");
        if (minQuality != null) { sql.append("HAVING AVG(r.quality_rating) >= ? "); args.add(minQuality); }
        String order = switch (sort == null ? "" : sort) {          // whitelist: never concatenate user input
            case "quality" -> "AVG(r.quality_rating) DESC";
            case "easiest" -> "AVG(r.difficulty_rating) IS NULL, AVG(r.difficulty_rating) ASC";
            case "reviews" -> "COUNT(r.review_id) DESC";
            default -> "p.last_name, p.first_name";
        };
        sql.append("ORDER BY ").append(order);

        List<Summary> list = new ArrayList<>();
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < args.size(); i++) ps.setObject(i + 1, args.get(i));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Summary s = new Summary();
                    s.id = rs.getInt(1);
                    s.name = rs.getString(2) + " " + rs.getString(3);
                    s.reviewCount = rs.getInt(4);
                    s.avgQuality = dbl(rs, 5);
                    s.avgDifficulty = dbl(rs, 6);
                    s.avgWorkload = dbl(rs, 7);
                    list.add(s);
                }
            }
        }
        return list;
    }
    
    private static List<Summary> summaries(Connection con, Integer id, String text) throws SQLException {
        boolean hasText = id == null && text != null && !text.trim().isEmpty();
        String sql =
            "SELECT p.professor_id, p.first_name, p.last_name, COUNT(r.review_id), "
          + "       AVG(r.quality_rating), AVG(r.difficulty_rating), AVG(r.workload_hours) "
          + "FROM Professor p LEFT JOIN Review r ON r.professor_id = p.professor_id AND r.is_visible = 1 "
          + (id != null ? "WHERE p.professor_id = ? "
             : hasText ? "WHERE CONCAT(p.first_name, ' ', p.last_name) LIKE ? " : "")
          + "GROUP BY p.professor_id, p.first_name, p.last_name "
          + "ORDER BY p.last_name, p.first_name";

        List<Summary> list = new ArrayList<>();
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            if (id != null) ps.setInt(1, id);
            else if (hasText) ps.setString(1, "%" + text.trim() + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Summary s = new Summary();
                    s.id = rs.getInt(1);
                    s.name = rs.getString(2) + " " + rs.getString(3);
                    s.reviewCount = rs.getInt(4);
                    s.avgQuality = dbl(rs, 5);
                    s.avgDifficulty = dbl(rs, 6);
                    s.avgWorkload = dbl(rs, 7);
                    list.add(s);
                }
            }
        }
        return list;
    }

    public static Profile load(int professorId) throws SQLException {
        try (Connection con = Db.get()) {
            List<Summary> found = summaries(con, professorId, null);
            if (found.isEmpty()) return null;

            Profile p = new Profile();
            p.summary = found.get(0);

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT c.subject_code, c.course_number, c.title, COUNT(*), AVG(r.quality_rating), AVG(r.workload_hours) "
                  + "FROM Review r JOIN Course c "
                  + "  ON c.subject_code = r.subject_code AND c.course_number = r.course_number "
                  + "WHERE r.professor_id = ? AND r.is_visible = 1 "
                  + "GROUP BY c.subject_code, c.course_number, c.title ORDER BY 1, 2")) {
                ps.setInt(1, professorId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        CourseStat c = new CourseStat();
                        c.course = rs.getString(1) + " " + rs.getString(2);
                        c.title = rs.getString(3);
                        c.reviewCount = rs.getInt(4);
                        c.avgQuality = dbl(rs, 5);
                        c.avgWorkload = dbl(rs, 6);
                        p.courses.add(c);
                    }
                }
            }

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT r.subject_code, r.course_number, r.year, r.semester, COUNT(*), "
                  + "       COUNT(r.quality_rating), AVG(r.quality_rating), AVG(r.difficulty_rating), AVG(r.workload_hours) "
                  + "FROM Review r WHERE r.professor_id = ? AND r.is_visible = 1 "
                  + "GROUP BY r.subject_code, r.course_number, r.year, r.semester "
                  + "ORDER BY r.year DESC, " + TERM_ORDER + " DESC, r.subject_code, r.course_number")) {
                ps.setInt(1, professorId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        TermStat t = new TermStat();
                        t.course = rs.getString(1) + " " + rs.getString(2);
                        t.label = rs.getString(4) + " " + rs.getInt(3);
                        t.reviewCount = rs.getInt(5);
                        t.ratedCount = rs.getInt(6);
                        t.avgQuality = dbl(rs, 7);
                        t.avgDifficulty = dbl(rs, 8);
                        t.avgWorkload = dbl(rs, 9);
                        p.history.add(t);
                    }
                }
            }

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT r.year, r.semester, COUNT(*), COUNT(r.quality_rating), "
                  + "       AVG(r.quality_rating), AVG(r.difficulty_rating), AVG(r.workload_hours) "
                  + "FROM Review r WHERE r.professor_id = ? AND r.is_visible = 1 "
                  + "GROUP BY r.year, r.semester ORDER BY r.year, " + TERM_ORDER)) {
                ps.setInt(1, professorId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        TermStat t = new TermStat();
                        t.label = rs.getString(2) + " " + rs.getInt(1);
                        t.reviewCount = rs.getInt(3);
                        t.ratedCount = rs.getInt(4);
                        t.avgQuality = dbl(rs, 5);
                        t.avgDifficulty = dbl(rs, 6);
                        t.avgWorkload = dbl(rs, 7);
                        p.byTerm.add(t);
                    }
                }
            }

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT r.year, COUNT(*), COUNT(r.quality_rating), "
                  + "       AVG(r.quality_rating), AVG(r.difficulty_rating), AVG(r.workload_hours) "
                  + "FROM Review r WHERE r.professor_id = ? AND r.is_visible = 1 GROUP BY r.year ORDER BY r.year")) {
                ps.setInt(1, professorId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        TermStat t = new TermStat();
                        t.label = String.valueOf(rs.getInt(1));
                        t.reviewCount = rs.getInt(2);
                        t.ratedCount = rs.getInt(3);
                        t.avgQuality = dbl(rs, 4);
                        t.avgDifficulty = dbl(rs, 5);
                        t.avgWorkload = dbl(rs, 6);
                        p.byYear.add(t);
                    }
                }
            }

            for (String b : new String[]{"Before term", "During term", "Within 2 weeks after", "Later"}) p.timing.put(b, 0);
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT r.subject_code, r.course_number, r.year, r.semester, "
                  + "       r.quality_rating, r.difficulty_rating, r.workload_hours, r.review_text, r.review_date, "
                  + "       t.start_date, t.end_date "
                  + "FROM Review r JOIN Term t ON t.year = r.year AND t.semester = r.semester "
                  + "WHERE r.professor_id = ? AND r.is_visible = 1 "
                  + "ORDER BY r.review_date DESC, r.review_id DESC")) {
                ps.setInt(1, professorId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        ReviewItem r = new ReviewItem();
                        r.course = rs.getString(1) + " " + rs.getString(2);
                        r.term = rs.getString(4) + " " + rs.getInt(3);
                        r.quality = dbl(rs, 5);
                        r.difficulty = dbl(rs, 6);
                        r.workload = dbl(rs, 7);
                        r.text = rs.getString(8);
                        r.date = rs.getDate(9);
	                     Date start = rs.getDate(10), end = rs.getDate(11);
	                     String bucket = "Unknown";
	                     if (r.date != null && start != null && end != null) {
	                         java.time.LocalDate d = r.date.toLocalDate();
	                         if (d.isBefore(start.toLocalDate()))                      bucket = "Before term";
	                         else if (!d.isAfter(end.toLocalDate()))                   bucket = "During term";
	                         else if (!d.isAfter(end.toLocalDate().plusDays(14)))      bucket = "Within 2 weeks after";
	                         else                                                      bucket = "Later";
	                     }
                     p.timing.merge(bucket, 1, Integer::sum);
                        p.reviews.add(r);
                    }
                }
            }

            p.themes = ReviewThemes.summarize(p.reviews);
            p.sentiment = ReviewThemes.sentiment(p.reviews);
            computeTrend(p);
            return p;
        }
    }

    private static void computeTrend(Profile p) {
        List<TermStat> terms = new ArrayList<>();
        for (TermStat t : p.byTerm) {
            if (t.avgQuality != null) terms.add(t);
        }
        if (terms.size() < 2) return;
        
        if (terms.size() >= 3) {
            int n = terms.size();
            double sx = 0, sy = 0, sxy = 0, sxx = 0;
            for (int i = 0; i < n; i++) {
                double y = terms.get(i).avgQuality;
                sx += i; sy += y; sxy += i * y; sxx += (double) i * i;
            }
            p.slope = round2((n * sxy - sx * sy) / (n * sxx - sx * sx));
        }

        TermStat latest = terms.get(terms.size() - 1);
        double earlierSum = 0;
        int earlierCount = 0;
        for (int i = 0; i < terms.size() - 1; i++) {
            earlierSum += terms.get(i).avgQuality * terms.get(i).ratedCount;
            earlierCount += terms.get(i).ratedCount;
        }
        if (earlierCount == 0) return;

        p.trend = round2(latest.avgQuality - earlierSum / earlierCount);
        p.latestTermLabel = latest.label;
        if (p.trend > 0.1) p.trendLabel = "Improving";
        else if (p.trend < -0.1) p.trendLabel = "Declining";
        else p.trendLabel = "Steady";
    }
}
