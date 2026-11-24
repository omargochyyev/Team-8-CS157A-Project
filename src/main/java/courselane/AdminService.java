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
