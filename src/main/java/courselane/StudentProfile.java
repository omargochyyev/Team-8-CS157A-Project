package courselane;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

public class StudentProfile {

    public static class Student {
        public int id;
        public String firstName;
        public String lastName;
        public String email;
        public String passwordHash;
        public String role;
        public String major;
        public Integer degreeProgramId;
        public String degreeProgramName;
        public Integer preferredCredits;
        public Integer gradYear;
        public String gradSemester;

        public boolean isAdmin() { return "admin".equalsIgnoreCase(role); }
        public String displayName() { return firstName + " " + lastName; }
    }

    public static class Enrollment {
        public String subject;
        public String number;
        public String title;
        public int year;
        public String semester;
        public String section;
        public String status;
        public String grade;

        public String courseKey() { return subject + " " + number; }
        public String termLabel() { return semester + " " + year; }
    }

    public static class SectionOption {
        public String subject;
        public String number;
        public String title;
        public int year;
        public String semester;
        public String section;
        public String professor;
        public String meeting;

        public String value() {
            return subject + "|" + number + "|" + year + "|" + semester + "|" + section;
        }
        public String label() {
            return subject + " " + number + " - " + title + " · " + semester + " " + year
                + " · section " + section + " · " + professor;
        }
    }

    private static Student mapStudent(ResultSet rs) throws SQLException {
        Student s = new Student();
        s.id = rs.getInt("student_id");
        s.firstName = rs.getString("first_name");
        s.lastName = rs.getString("last_name");
        s.email = rs.getString("email");
        s.passwordHash = rs.getString("password_hash");
        s.role = rs.getString("role");
        s.major = rs.getString("major");
        if (s.major == null) s.major = "Computer Science";
        int program = rs.getInt("degree_program_id");
        s.degreeProgramId = rs.wasNull() ? null : program;
        try {
            s.degreeProgramName = rs.getString("program_name");
        } catch (SQLException ignored) {
            s.degreeProgramName = null;
        }
        int pref = rs.getInt("preferred_credits_per_term");
        s.preferredCredits = rs.wasNull() ? null : pref;
        int gy = rs.getInt("grad_year");
        s.gradYear = rs.wasNull() ? null : gy;
        s.gradSemester = rs.getString("grad_semester");
        return s;
    }

    private static String studentSelect() {
        return "SELECT s.*, dp.program_name FROM Student s"
            + " LEFT JOIN DegreeProgram dp ON dp.program_id = s.degree_program_id";
    }

    public static Student findById(int id) throws SQLException {
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(studentSelect() + " WHERE s.student_id = ?")) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapStudent(rs) : null;
            }
        }
    }

    public static Student findByEmail(String email) throws SQLException {
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(studentSelect() + " WHERE s.email = ?")) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapStudent(rs) : null;
            }
        }
    }

    public static Student authenticate(String email, String password) throws SQLException {
        Student s = findByEmail(email == null ? "" : email.trim());
        return s != null && Passwords.verify(password, s.passwordHash) ? s : null;
    }

    public static List<Student> listAll() throws SQLException {
        List<Student> out = new ArrayList<>();
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(studentSelect() + " ORDER BY s.last_name, s.first_name");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) out.add(mapStudent(rs));
        }
        return out;
    }

    public static List<String[]> listTerms() throws SQLException {
        List<String[]> terms = new ArrayList<>();
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(
                 "SELECT year, semester FROM Term ORDER BY year DESC, FIELD(semester, 'Fall', 'Summer', 'Spring')");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                terms.add(new String[] { String.valueOf(rs.getInt("year")), rs.getString("semester") });
            }
        }
        return terms;
    }

    public static int create(String firstName, String lastName, String email,
            String plainPassword, String major, Integer preferredCredits,
            Integer gradYear, String gradSemester) throws SQLException {
        return create(firstName, lastName, email, plainPassword, major, null,
            preferredCredits, gradYear, gradSemester);
    }

    public static int create(String firstName, String lastName, String email,
            String plainPassword, String major, Integer degreeProgramId, Integer preferredCredits,
            Integer gradYear, String gradSemester) throws SQLException {
        if (findByEmail(email) != null) {
            throw new SQLException("Email is already registered: " + email);
        }
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(
                 "INSERT INTO Student (first_name, last_name, email, password_hash, role, major,"
               + " degree_program_id, preferred_credits_per_term, grad_year, grad_semester)"
               + " VALUES (?, ?, ?, ?, 'student', ?, ?, ?, ?, ?)")) {
            ps.setString(1, firstName);
            ps.setString(2, lastName);
            ps.setString(3, email);
            ps.setString(4, Passwords.hash(plainPassword));
            ps.setString(5, major == null || major.isBlank() ? "Computer Science" : major.trim());
            if (degreeProgramId == null) ps.setNull(6, Types.INTEGER); else ps.setInt(6, degreeProgramId);
            if (preferredCredits == null) ps.setNull(7, Types.INTEGER); else ps.setInt(7, preferredCredits);
            if (gradYear == null) ps.setNull(8, Types.INTEGER); else ps.setInt(8, gradYear);
            ps.setString(9, gradSemester);
            ps.executeUpdate();
        }
        Student created = findByEmail(email);
        return created == null ? -1 : created.id;
    }

    public static void update(int id, String firstName, String lastName, String email,
            String plainPassword, String major, Integer preferredCredits,
            Integer gradYear, String gradSemester) throws SQLException {
        update(id, firstName, lastName, email, plainPassword, major, null,
            preferredCredits, gradYear, gradSemester);
    }

    public static void update(int id, String firstName, String lastName, String email,
            String plainPassword, String major, Integer degreeProgramId, Integer preferredCredits,
            Integer gradYear, String gradSemester) throws SQLException {
        Student existing = findByEmail(email);
        if (existing != null && existing.id != id) {
            throw new SQLException("Email is already registered: " + email);
        }
        Student current = findById(id);
        if (current == null) throw new SQLException("Student not found.");
        String hash = (plainPassword == null || plainPassword.isBlank())
            ? current.passwordHash : Passwords.hash(plainPassword);
        if (degreeProgramId == null) degreeProgramId = current.degreeProgramId;
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(
                 "UPDATE Student SET first_name = ?, last_name = ?, email = ?, password_hash = ?,"
               + " major = ?, degree_program_id = ?, preferred_credits_per_term = ?,"
               + " grad_year = ?, grad_semester = ? WHERE student_id = ?")) {
            ps.setString(1, firstName);
            ps.setString(2, lastName);
            ps.setString(3, email);
            ps.setString(4, hash);
            ps.setString(5, major == null || major.isBlank() ? "Computer Science" : major.trim());
            if (degreeProgramId == null) ps.setNull(6, Types.INTEGER); else ps.setInt(6, degreeProgramId);
            if (preferredCredits == null) ps.setNull(7, Types.INTEGER); else ps.setInt(7, preferredCredits);
            if (gradYear == null) ps.setNull(8, Types.INTEGER); else ps.setInt(8, gradYear);
            ps.setString(9, gradSemester);
            ps.setInt(10, id);
            ps.executeUpdate();
        }
    }

    public static List<Enrollment> history(int studentId) throws SQLException {
        List<Enrollment> out = new ArrayList<>();
        String sql = "SELECT t.subject_code, t.course_number, c.title,"
            + " t.year, t.semester, t.section_number, t.status, t.grade"
            + " FROM Takes t JOIN Course c"
            + " ON c.subject_code = t.subject_code AND c.course_number = t.course_number"
            + " WHERE t.student_id = ? ORDER BY t.year, FIELD(t.semester, 'Spring', 'Summer', 'Fall'), t.subject_code";
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Enrollment e = new Enrollment();
                    e.subject = rs.getString(1);
                    e.number = rs.getString(2);
                    e.title = rs.getString(3);
                    e.year = rs.getInt(4);
                    e.semester = rs.getString(5);
                    e.section = rs.getString(6);
                    e.status = rs.getString(7);
                    e.grade = rs.getString(8);
                    out.add(e);
                }
            }
        }
        return out;
    }

    public static List<SectionOption> availableSections() throws SQLException {
        List<SectionOption> out = new ArrayList<>();
        String sql = "SELECT s.subject_code, s.course_number, c.title, s.year, s.semester, s.section_number,"
            + " CONCAT(p.first_name, ' ', p.last_name),"
            + " CONCAT(COALESCE(s.meeting_days, ''), ' ', COALESCE(TIME_FORMAT(s.start_time, '%H:%i'), ''),"
            + "       IF(s.end_time IS NULL, '', CONCAT('-', TIME_FORMAT(s.end_time, '%H:%i'))))"
            + " FROM Section s JOIN Course c ON c.subject_code = s.subject_code AND c.course_number = s.course_number"
            + " JOIN Professor p ON p.professor_id = s.professor_id"
            + " ORDER BY s.year, FIELD(s.semester, 'Spring', 'Summer', 'Fall'), s.subject_code, s.course_number";
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                SectionOption o = new SectionOption();
                o.subject = rs.getString(1);
                o.number = rs.getString(2);
                o.title = rs.getString(3);
                o.year = rs.getInt(4);
                o.semester = rs.getString(5);
                o.section = rs.getString(6);
                o.professor = rs.getString(7);
                o.meeting = rs.getString(8).trim();
                out.add(o);
            }
        }
        return out;
    }

    public static void upsertEnrollment(int studentId, String subject, String number, int year,
            String semester, String section, String status, String grade) throws SQLException {
        if (!"Completed".equals(status) && !"In Progress".equals(status) && !"Transfer".equals(status)) {
            throw new IllegalArgumentException("Status must be Completed, In Progress, or Transfer.");
        }
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(
                 "INSERT INTO Takes (student_id, subject_code, course_number, year, semester, section_number, status, grade)"
               + " VALUES (?, ?, ?, ?, ?, ?, ?, ?)"
               + " ON DUPLICATE KEY UPDATE status = VALUES(status), grade = VALUES(grade)")) {
            ps.setInt(1, studentId);
            ps.setString(2, subject);
            ps.setString(3, number);
            ps.setInt(4, year);
            ps.setString(5, semester);
            ps.setString(6, section);
            ps.setString(7, status);
            if ("Transfer".equals(status) && (grade == null || grade.isBlank())) grade = "TR";
            if (grade == null || grade.isBlank()) ps.setNull(8, Types.VARCHAR); else ps.setString(8, grade);
            ps.executeUpdate();
        }
    }

    public static void deleteEnrollment(int studentId, String subject, String number, int year,
            String semester, String section) throws SQLException {
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(
                 "DELETE FROM Takes WHERE student_id = ? AND subject_code = ? AND course_number = ?"
               + " AND year = ? AND semester = ? AND section_number = ?")) {
            ps.setInt(1, studentId);
            ps.setString(2, subject);
            ps.setString(3, number);
            ps.setInt(4, year);
            ps.setString(5, semester);
            ps.setString(6, section);
            ps.executeUpdate();
        }
    }
}
