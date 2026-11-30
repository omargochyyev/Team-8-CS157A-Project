package courselane;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

public class AdminService {

    private static void strings(PreparedStatement ps, int start, String... values) throws SQLException {
        for (int i = 0; i < values.length; i++) ps.setString(start + i, values[i]);
    }

    public static List<String[]> courses() throws SQLException {
        return rows("SELECT subject_code, course_number, title, units, COALESCE(requirement_category,''), COALESCE(description,'') FROM Course ORDER BY 1, 2", 6);
    }

    public static void addCourse(String subject, String number, String title, int units,
            String description, String category) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "INSERT INTO Course (subject_code, course_number, title, units, description, requirement_category) VALUES (?, ?, ?, ?, ?, ?)")) {
            strings(ps, 1, subject, number, title);
            ps.setInt(4, units);
            ps.setString(5, description);
            ps.setString(6, category);
            ps.executeUpdate();
        }
    }

    public static void updateCourse(String subject, String number, String title, int units,
            String description, String category) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "UPDATE Course SET title = ?, units = ?, description = ?, requirement_category = ? WHERE subject_code = ? AND course_number = ?")) {
            ps.setString(1, title);
            ps.setInt(2, units);
            ps.setString(3, description);
            ps.setString(4, category);
            ps.setString(5, subject);
            ps.setString(6, number);
            ps.executeUpdate();
        }
    }

    public static void deleteCourse(String subject, String number) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "DELETE FROM Course WHERE subject_code = ? AND course_number = ?")) {
            ps.setString(1, subject);
            ps.setString(2, number);
            ps.executeUpdate();
        }
    }

    public static List<String[]> professors() throws SQLException {
        return rows("SELECT professor_id, first_name, last_name FROM Professor ORDER BY last_name, first_name", 3);
    }

    public static void addProfessor(String first, String last) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "INSERT INTO Professor (first_name, last_name) VALUES (?, ?)")) {
            ps.setString(1, first); ps.setString(2, last); ps.executeUpdate();
        }
    }

    public static void updateProfessor(int id, String first, String last) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "UPDATE Professor SET first_name = ?, last_name = ? WHERE professor_id = ?")) {
            ps.setString(1, first); ps.setString(2, last); ps.setInt(3, id); ps.executeUpdate();
        }
    }

    public static void deleteProfessor(int id) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "DELETE FROM Professor WHERE professor_id = ?")) {
            ps.setInt(1, id); ps.executeUpdate();
        }
    }

    public static List<String[]> terms() throws SQLException {
        return rows("SELECT year, semester, start_date, end_date FROM Term ORDER BY year, FIELD(semester, 'Spring', 'Summer', 'Fall')", 4);
    }

    public static void addTerm(int year, String semester, String start, String end) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "INSERT INTO Term (year, semester, start_date, end_date) VALUES (?, ?, ?, ?)")) {
            ps.setInt(1, year); ps.setString(2, semester);
            ps.setDate(3, Date.valueOf(start)); ps.setDate(4, Date.valueOf(end));
            ps.executeUpdate();
        }
    }

    public static void updateTerm(int year, String semester, String start, String end) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "UPDATE Term SET start_date = ?, end_date = ? WHERE year = ? AND semester = ?")) {
            ps.setDate(1, Date.valueOf(start)); ps.setDate(2, Date.valueOf(end));
            ps.setInt(3, year); ps.setString(4, semester); ps.executeUpdate();
        }
    }

    public static void deleteTerm(int year, String semester) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "DELETE FROM Term WHERE year = ? AND semester = ?")) {
            ps.setInt(1, year); ps.setString(2, semester); ps.executeUpdate();
        }
    }

    public static List<String[]> sections() throws SQLException {
        return rows("SELECT s.subject_code, s.course_number, s.year, s.semester, s.section_number,"
            + " CONCAT(p.first_name, ' ', p.last_name), s.professor_id, COALESCE(s.meeting_days,''),"
            + " COALESCE(TIME_FORMAT(s.start_time, '%H:%i'),''), COALESCE(TIME_FORMAT(s.end_time, '%H:%i'),''),"
            + " COALESCE(s.capacity,''), COALESCE(s.seats_available,'')"
            + " FROM Section s JOIN Professor p ON p.professor_id = s.professor_id"
            + " ORDER BY s.year DESC, FIELD(s.semester, 'Fall', 'Summer', 'Spring'), s.subject_code, s.course_number", 12);
    }

    public static void addSection(String subject, String number, int year, String semester,
            String section, int professorId, String days, String start, String end,
            Integer capacity, Integer seats) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "INSERT INTO Section (subject_code, course_number, year, semester, section_number, professor_id,"
              + " meeting_days, start_time, end_time, capacity, seats_available) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)")) {
            ps.setString(1, subject); ps.setString(2, number); ps.setInt(3, year);
            ps.setString(4, semester); ps.setString(5, section); ps.setInt(6, professorId);
            ps.setString(7, days);
            ps.setString(8, start == null || start.isBlank() ? null : start + (start.length() == 5 ? ":00" : ""));
            ps.setString(9, end == null || end.isBlank() ? null : end + (end.length() == 5 ? ":00" : ""));
            if (capacity == null) ps.setNull(10, Types.INTEGER); else ps.setInt(10, capacity);
            if (seats == null) ps.setNull(11, Types.INTEGER); else ps.setInt(11, seats);
            ps.executeUpdate();
        }
    }

    public static void updateSection(String subject, String number, int year, String semester,
            String section, int professorId, String days, String start, String end,
            Integer capacity, Integer seats) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "UPDATE Section SET professor_id = ?, meeting_days = ?, start_time = ?, end_time = ?,"
              + " capacity = ?, seats_available = ? WHERE subject_code = ? AND course_number = ?"
              + " AND year = ? AND semester = ? AND section_number = ?")) {
            ps.setInt(1, professorId);
            ps.setString(2, days);
            ps.setString(3, start == null || start.isBlank() ? null : start + (start.length() == 5 ? ":00" : ""));
            ps.setString(4, end == null || end.isBlank() ? null : end + (end.length() == 5 ? ":00" : ""));
            if (capacity == null) ps.setNull(5, Types.INTEGER); else ps.setInt(5, capacity);
            if (seats == null) ps.setNull(6, Types.INTEGER); else ps.setInt(6, seats);
            ps.setString(7, subject); ps.setString(8, number); ps.setInt(9, year);
            ps.setString(10, semester); ps.setString(11, section);
            ps.executeUpdate();
        }
    }

    public static void deleteSection(String subject, String number, int year, String semester, String section) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "DELETE FROM Section WHERE subject_code = ? AND course_number = ? AND year = ? AND semester = ? AND section_number = ?")) {
            ps.setString(1, subject); ps.setString(2, number); ps.setInt(3, year);
            ps.setString(4, semester); ps.setString(5, section); ps.executeUpdate();
        }
    }

    public static List<String[]> prerequisites() throws SQLException {
        return rows("SELECT subject_code, course_number, prereq_subject_code, prereq_course_number,"
            + " COALESCE(minimum_grade,''), COALESCE(alternative_group,'') FROM Requires ORDER BY 1, 2, 3, 4", 6);
    }

    public static void addPrerequisite(String subject, String number, String preSubject,
            String preNumber, String minimumGrade, Integer group) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "INSERT INTO Requires (subject_code, course_number, prereq_subject_code, prereq_course_number, minimum_grade, alternative_group)"
              + " VALUES (?, ?, ?, ?, ?, ?)")) {
            ps.setString(1, subject); ps.setString(2, number); ps.setString(3, preSubject); ps.setString(4, preNumber);
            ps.setString(5, minimumGrade);
            if (group == null) ps.setNull(6, Types.INTEGER); else ps.setInt(6, group);
            ps.executeUpdate();
        }
    }

    public static void deletePrerequisite(String subject, String number, String preSubject, String preNumber) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "DELETE FROM Requires WHERE subject_code = ? AND course_number = ? AND prereq_subject_code = ? AND prereq_course_number = ?")) {
            ps.setString(1, subject); ps.setString(2, number); ps.setString(3, preSubject); ps.setString(4, preNumber);
            ps.executeUpdate();
        }
    }

    public static List<String[]> moderationReviews() throws SQLException {
        return rows("SELECT r.review_id, CONCAT(p.first_name, ' ', p.last_name),"
            + " CONCAT(r.subject_code, ' ', r.course_number), CONCAT(r.semester, ' ', r.year),"
            + " r.quality_rating, LEFT(COALESCE(r.review_text,''), 180), r.is_visible, r.flagged"
            + " FROM Review r JOIN Professor p ON p.professor_id = r.professor_id"
            + " ORDER BY r.flagged DESC, r.review_date DESC", 8);
    }

    public static void setReviewVisibility(int reviewId, boolean visible) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "UPDATE Review SET is_visible = ?, flagged = 0 WHERE review_id = ?")) {
            ps.setBoolean(1, visible); ps.setInt(2, reviewId); ps.executeUpdate();
        }
    }

    public static void deleteReview(int reviewId) throws SQLException {
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(
                "DELETE FROM Review WHERE review_id = ?")) {
            ps.setInt(1, reviewId); ps.executeUpdate();
        }
    }

    private static List<String[]> rows(String sql, int columns) throws SQLException {
        List<String[]> out = new ArrayList<>();
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String[] row = new String[columns];
                for (int i = 1; i <= columns; i++) row[i - 1] = rs.getString(i);
                out.add(row);
            }
        }
        return out;
    }
}
