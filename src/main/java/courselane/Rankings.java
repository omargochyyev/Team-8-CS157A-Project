package courselane;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class Rankings {

    public static class ProfessorRow {
        public int id;
        public String name;
        public int reviewCount;
        public double avgQuality;
        public double avgDifficulty;
    }

    public static class CourseRow {
        public String subject;
        public String number;
        public String title;
        public int reviewCount;
        public double avgDifficulty;
        public double avgWorkload;
    }

    //professors ranked by average quality. Only professors with at least minReviews visible reviews.
    public static List<ProfessorRow> topProfessors(int minReviews, int limit) throws SQLException {
        String sql =
            "SELECT p.professor_id, CONCAT(p.first_name, ' ', p.last_name) AS name, "
          + "       COUNT(*) AS review_count, "
          + "       ROUND(AVG(r.quality_rating), 2) AS avg_quality, "
          + "       ROUND(AVG(r.difficulty_rating), 2) AS avg_difficulty "
          + "FROM Review r JOIN Professor p ON p.professor_id = r.professor_id "
          + "WHERE r.is_visible = 1 "
          + "GROUP BY p.professor_id, p.first_name, p.last_name "
          + "HAVING COUNT(*) >= ? "
          + "ORDER BY avg_quality DESC, review_count DESC "
          + "LIMIT ?";

        List<ProfessorRow> rows = new ArrayList<>();
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, minReviews);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ProfessorRow row = new ProfessorRow();
                    row.id = rs.getInt("professor_id");
                    row.name = rs.getString("name");
                    row.reviewCount = rs.getInt("review_count");
                    row.avgQuality = rs.getDouble("avg_quality");
                    row.avgDifficulty = rs.getDouble("avg_difficulty");
                    rows.add(row);
                }
            }
        }
        return rows;
    }

    //courses ranked by average difficulty. hardestFirst = false lists the lightest courses first.
    public static List<CourseRow> coursesByDifficulty(boolean hardestFirst, int limit) throws SQLException {
        String order = hardestFirst ? "DESC" : "ASC";
        String sql =
            "SELECT c.subject_code, c.course_number, c.title, "
          + "       COUNT(*) AS review_count, "
          + "       ROUND(AVG(r.difficulty_rating), 2) AS avg_difficulty, "
          + "       ROUND(AVG(r.workload_hours), 1) AS avg_workload "
          + "FROM Review r JOIN Course c "
          + "  ON c.subject_code = r.subject_code AND c.course_number = r.course_number "
          + "WHERE r.is_visible = 1 "
          + "GROUP BY c.subject_code, c.course_number, c.title "
          + "ORDER BY avg_difficulty " + order + ", review_count DESC "
          + "LIMIT ?";

        List<CourseRow> rows = new ArrayList<>();
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CourseRow row = new CourseRow();
                    row.subject = rs.getString("subject_code");
                    row.number = rs.getString("course_number");
                    row.title = rs.getString("title");
                    row.reviewCount = rs.getInt("review_count");
                    row.avgDifficulty = rs.getDouble("avg_difficulty");
                    row.avgWorkload = rs.getDouble("avg_workload");
                    rows.add(row);
                }
            }
        }
        return rows;
    }
}