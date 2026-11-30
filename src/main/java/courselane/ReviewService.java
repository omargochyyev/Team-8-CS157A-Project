package courselane;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class ReviewService {

    public static class SectionOption {
        public int professorId;
        public String subject;
        public String number;
        public String title;
        public int year;
        public String semester;
        public String section;

        public String value() {
            return subject + "|" + number + "|" + year + "|" + semester + "|" + section;
        }
        public String label() {
            return subject + " " + number + " · " + semester + " " + year + " · section " + section;
        }
    }

    public static List<SectionOption> sectionsTaught(int professorId) throws SQLException {
        List<SectionOption> out = new ArrayList<>();
        String sql = "SELECT s.professor_id, s.subject_code, s.course_number, c.title, s.year, s.semester, s.section_number"
            + " FROM Section s JOIN Course c ON c.subject_code = s.subject_code AND c.course_number = s.course_number"
            + " WHERE s.professor_id = ? ORDER BY s.year DESC, FIELD(s.semester, 'Spring', 'Summer', 'Fall') DESC";
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, professorId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    SectionOption o = new SectionOption();
                    o.professorId = rs.getInt(1);
                    o.subject = rs.getString(2);
                    o.number = rs.getString(3);
                    o.title = rs.getString(4);
                    o.year = rs.getInt(5);
                    o.semester = rs.getString(6);
                    o.section = rs.getString(7);
                    out.add(o);
                }
            }
        }
        return out;
    }

    public static boolean taughtSectionExists(int professorId, String subject, String number,
            int year, String semester, String section) throws SQLException {
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(
                 "SELECT 1 FROM Section WHERE professor_id = ? AND subject_code = ? AND course_number = ?"
               + " AND year = ? AND semester = ? AND section_number = ?")) {
            ps.setInt(1, professorId);
            ps.setString(2, subject);
            ps.setString(3, number);
            ps.setInt(4, year);
            ps.setString(5, semester);
            ps.setString(6, section);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public static void submit(int professorId, String subject, String number, int year,
            String semester, String section, double quality, double difficulty,
            Double workloadHours, String text) throws SQLException {
        if (quality < 0 || quality > 5 || difficulty < 0 || difficulty > 5) {
            throw new IllegalArgumentException("Ratings must be between 0 and 5.");
        }
        if (workloadHours != null && (workloadHours < 0 || workloadHours > 40)) {
            throw new IllegalArgumentException("Workload hours must be between 0 and 40.");
        }
        if (!taughtSectionExists(professorId, subject, number, year, semester, section)) {
            throw new IllegalArgumentException("That professor did not teach the selected course section.");
        }
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(
                 "INSERT INTO Review (professor_id, subject_code, course_number, year, semester, section_number,"
               + " quality_rating, difficulty_rating, workload_hours, review_text, review_date, is_visible, flagged)"
               + " VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, 0)")) {
            ps.setInt(1, professorId);
            ps.setString(2, subject);
            ps.setString(3, number);
            ps.setInt(4, year);
            ps.setString(5, semester);
            ps.setString(6, section);
            ps.setDouble(7, quality);
            ps.setDouble(8, difficulty);
            if (workloadHours == null) ps.setNull(9, java.sql.Types.DECIMAL); else ps.setDouble(9, workloadHours);
            ps.setString(10, text);
            ps.setDate(11, Date.valueOf(LocalDate.now()));
            ps.executeUpdate();
        }
    }
}
