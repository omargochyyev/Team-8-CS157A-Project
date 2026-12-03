package courselane;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class CourseSearch {

    public static class Course {
        public String subject;
        public String number;
        public String title;
        public int units;
        public String description;
        public String category;
    }

    public static class Prereq {
        public String subject;
        public String number;
        public String title;
        public String minimumGrade;
        public Boolean met;
    }

    public static class Offering {
        public int year;
        public String semester;
        public String section;
        public String professor;
        public String meetingDays;
        public Time startTime;
        public Time endTime;
        public Integer capacity;
        public Integer seatsAvailable;

        public String termLabel() { return semester + " " + year; }
        public String timeLabel() {
            if (meetingDays == null && startTime == null) return "TBA";
            String days = meetingDays == null ? "" : meetingDays;
            if (startTime == null) return days;
            String start = startTime.toString().substring(0, 5);
            String end = endTime == null ? "" : "-" + endTime.toString().substring(0, 5);
            return (days + " " + start + end).trim();
        }
    }

    private static Course mapCourse(ResultSet rs) throws SQLException {
        Course c = new Course();
        c.subject = rs.getString("subject_code");
        c.number = rs.getString("course_number");
        c.title = rs.getString("title");
        c.units = rs.getInt("units");
        c.description = rs.getString("description");
        c.category = rs.getString("requirement_category");
        return c;
    }

    public static List<Course> search(String q) throws SQLException {
        List<Course> out = new ArrayList<>();
        String like = (q == null || q.isBlank()) ? "%" : "%" + q.trim() + "%";
        String sql = "SELECT subject_code, course_number, title, units, description,"
            + " requirement_category FROM Course"
            + " WHERE CONCAT(subject_code, ' ', course_number) LIKE ?"
            + " OR subject_code LIKE ? OR course_number LIKE ?"
            + " OR title LIKE ? OR description LIKE ?"
            + " ORDER BY subject_code, course_number LIMIT 100";
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {
            for (int i = 1; i <= 5; i++) ps.setString(i, like);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) out.add(mapCourse(rs));
            }
        }
        return out;
    }

    public static Course get(String subject, String number) throws SQLException {
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(
                 "SELECT subject_code, course_number, title, units, description,"
               + " requirement_category FROM Course"
               + " WHERE subject_code = ? AND course_number = ?")) {
            ps.setString(1, subject);
            ps.setString(2, number);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapCourse(rs) : null;
            }
        }
    }

    public static List<Offering> offerings(String subject, String number) throws SQLException {
        List<Offering> out = new ArrayList<>();
        String sql = "SELECT s.year, s.semester, s.section_number,"
            + " CONCAT(p.first_name, ' ', p.last_name), s.meeting_days, s.start_time, s.end_time,"
            + " s.capacity, s.seats_available"
            + " FROM Section s JOIN Professor p ON p.professor_id = s.professor_id"
            + " WHERE s.subject_code = ? AND s.course_number = ?"
            + " ORDER BY s.year, FIELD(s.semester, 'Spring', 'Summer', 'Fall'), s.section_number";
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, subject);
            ps.setString(2, number);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Offering o = new Offering();
                    o.year = rs.getInt(1);
                    o.semester = rs.getString(2);
                    o.section = rs.getString(3);
                    o.professor = rs.getString(4);
                    o.meetingDays = rs.getString(5);
                    o.startTime = rs.getTime(6);
                    o.endTime = rs.getTime(7);
                    int cap = rs.getInt(8);
                    o.capacity = rs.wasNull() ? null : cap;
                    int seats = rs.getInt(9);
                    o.seatsAvailable = rs.wasNull() ? null : seats;
                    out.add(o);
                }
            }
        }
        return out;
    }

    public static List<Prereq> prereqs(String subject, String number) throws SQLException {
        return prereqs(subject, number, null);
    }

    public static List<Prereq> prereqs(String subject, String number, Integer studentId)
            throws SQLException {
        List<Prereq> out = new ArrayList<>();
        String sql = "SELECT r.prereq_subject_code, r.prereq_course_number,"
            + " c.title, r.minimum_grade FROM Requires r"
            + " JOIN Course c ON c.subject_code = r.prereq_subject_code"
            + " AND c.course_number = r.prereq_course_number"
            + " WHERE r.subject_code = ? AND r.course_number = ?"
            + " ORDER BY r.prereq_subject_code, r.prereq_course_number";
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, subject);
            ps.setString(2, number);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Prereq p = new Prereq();
                    p.subject = rs.getString(1);
                    p.number = rs.getString(2);
                    p.title = rs.getString(3);
                    p.minimumGrade = rs.getString(4);
                    p.met = (studentId == null) ? null
                        : hasCompleted(con, studentId, p.subject, p.number, p.minimumGrade);
                    out.add(p);
                }
            }
        }
        return out;
    }

    static boolean hasCompleted(Connection con, int studentId,
            String subject, String number, String minimumGrade) throws SQLException {
        String sql = "SELECT grade FROM Takes WHERE student_id = ?"
            + " AND subject_code = ? AND course_number = ? AND status IN ('Completed', 'Transfer')";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            ps.setString(2, subject);
            ps.setString(3, number);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    if (gradePasses(rs.getString(1), minimumGrade)) return true;
                }
            }
        }
        return false;
    }

    static boolean gradePasses(String grade, String minimum) {
        return DegreeAudit.passes(grade, minimum);
    }

    public static Map<String, int[]> completionSummary(int studentId, List<Course> courses)
            throws SQLException {
        Map<String, int[]> out = new LinkedHashMap<>();
        try (Connection con = Db.get()) {
            for (Course c : courses) {
                int met = 0;
                int total = 0;
                String sql = "SELECT r.prereq_subject_code, r.prereq_course_number,"
                    + " r.minimum_grade FROM Requires r"
                    + " WHERE r.subject_code = ? AND r.course_number = ?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, c.subject);
                    ps.setString(2, c.number);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            total++;
                            if (hasCompleted(con, studentId,
                                    rs.getString(1), rs.getString(2), rs.getString(3))) {
                                met++;
                            }
                        }
                    }
                }
                out.put(c.subject + "|" + c.number, new int[] { met, total });
            }
        }
        return out;
    }
    
    public static List<String[]> suggestedProfessors(String subject, String number, int limit) throws SQLException {
        String sql = "SELECT p.professor_id, CONCAT(p.first_name,' ',p.last_name), COUNT(r.quality_rating), ROUND(AVG(r.quality_rating),2), "
          + "(SUM(r.quality_rating) + 3.5*2) / (COUNT(r.quality_rating) + 2) AS score "
          + "FROM Review r JOIN Professor p ON p.professor_id = r.professor_id "
          + "WHERE r.subject_code = ? AND r.course_number = ? AND r.is_visible = 1 "
          + "GROUP BY p.professor_id, p.first_name, p.last_name ORDER BY score DESC LIMIT ?";
        List<String[]> out = new ArrayList<>();
        try (Connection con = Db.get(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, subject); ps.setString(2, number); ps.setInt(3, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) out.add(new String[]{rs.getString(1), rs.getString(2), rs.getString(3), rs.getString(4)});
            }
        }
        return out;
    }
}
