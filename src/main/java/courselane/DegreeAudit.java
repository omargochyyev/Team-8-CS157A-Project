package courselane;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

public class DegreeAudit {

    public static class Program {
        public int id;
        public String name;
        public String degreeType;
        public int totalUnits;
    }

    public static class RequirementProgress {
        public int requirementId;
        public String category;
        public String courseKey;
        public String title;
        public int requiredUnits;
        public int completedUnits;
        public String minGrade;
        public boolean complete;
        public boolean inProgress;
        public String missingText;

        public int percent() {
            if (requiredUnits <= 0) return 0;
            return Math.min(100, completedUnits * 100 / requiredUnits);
        }
    }

    public static class Audit {
        public Program program;
        public List<RequirementProgress> requirements = new ArrayList<>();
        public int completedUnits;
        public int totalUnits;
        public int remainingUnits;

        public int percent() {
            if (totalUnits <= 0) return 0;
            return Math.min(100, completedUnits * 100 / totalUnits);
        }
    }

    private static class Attempt {
        String key;
        int units;
        int termKey;
        String status;
        String grade;
    }

    public static List<Program> listPrograms() throws SQLException {
        List<Program> out = new ArrayList<>();
        try (Connection con = Db.get();
             PreparedStatement ps = con.prepareStatement(
                 "SELECT program_id, program_name, degree_type, total_units FROM DegreeProgram ORDER BY program_name");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Program p = new Program();
                p.id = rs.getInt(1);
                p.name = rs.getString(2);
                p.degreeType = rs.getString(3);
                p.totalUnits = rs.getInt(4);
                out.add(p);
            }
        }
        return out;
    }

    static double gradePoints(String grade) {
        if (grade == null || grade.isBlank()) return -1;
        String g = grade.trim().toUpperCase();
        if ("TR".equals(g) || "T".equals(g) || "CR".equals(g)) return 4.0;
        double base;
        char letter = g.charAt(0);
        if (letter == 'A') base = 4.0;
        else if (letter == 'B') base = 3.0;
        else if (letter == 'C') base = 2.0;
        else if (letter == 'D') base = 1.0;
        else return -1;
        if (g.endsWith("+")) base += 0.3;
        if (g.endsWith("-")) base -= 0.3;
        return base;
    }

    static boolean passes(String grade, String minimum) {
        if (minimum == null || minimum.isBlank()) return gradePoints(grade) >= 0;
        double earned = gradePoints(grade);
        double needed = gradePoints(minimum);
        return earned >= 0 && earned >= needed;
    }

    private static Map<String, Attempt> bestCompleted(Connection con, int studentId) throws SQLException {
        Map<String, Attempt> best = new HashMap<>();
        try (PreparedStatement ps = con.prepareStatement(
                "SELECT t.subject_code, t.course_number, c.units, t.year, t.semester, t.status, t.grade"
              + " FROM Takes t JOIN Course c ON c.subject_code = t.subject_code"
              + " AND c.course_number = t.course_number WHERE t.student_id = ?")) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Attempt a = new Attempt();
                    a.key = rs.getString(1) + " " + rs.getString(2);
                    a.units = rs.getInt(3);
                    a.termKey = Roadmap.termKey(rs.getInt(4), rs.getString(5));
                    a.status = rs.getString(6);
                    a.grade = rs.getString(7);
                    boolean completed = "Completed".equalsIgnoreCase(a.status)
                        || "Transfer".equalsIgnoreCase(a.status);
                    if (!completed) continue;
                    Attempt old = best.get(a.key);
                    if (old == null || gradePoints(a.grade) > gradePoints(old.grade)
                        || (gradePoints(a.grade) == gradePoints(old.grade) && a.termKey > old.termKey)) {
                        best.put(a.key, a);
                    }
                }
            }
        }
        return best;
    }

    private static Set<String> inProgressCourses(Connection con, int studentId) throws SQLException {
        Set<String> out = new HashSet<>();
        try (PreparedStatement ps = con.prepareStatement(
                "SELECT subject_code, course_number FROM Takes WHERE student_id = ? AND status = 'In Progress'")) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) out.add(rs.getString(1) + " " + rs.getString(2));
            }
        }
        return out;
    }

    private static void collectMissingPrereqs(Connection con, String courseKey,
            Map<String, Attempt> completed, Set<String> visiting, List<String> out) throws SQLException {
        if (!visiting.add(courseKey)) return;
        try (PreparedStatement ps = con.prepareStatement(
                "SELECT prereq_subject_code, prereq_course_number, minimum_grade FROM Requires"
              + " WHERE subject_code = ? AND course_number = ? ORDER BY prereq_subject_code, prereq_course_number")) {
            String[] parts = courseKey.split(" ", 2);
            ps.setString(1, parts[0]);
            ps.setString(2, parts.length > 1 ? parts[1] : "");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String prereq = rs.getString(1) + " " + rs.getString(2);
                    Attempt a = completed.get(prereq);
                    if (a == null || !passes(a.grade, rs.getString(3))) {
                        if (!out.contains(prereq)) out.add(prereq);
                        collectMissingPrereqs(con, prereq, completed, visiting, out);
                    }
                }
            }
        }
    }

    /** Returns the recursive missing prerequisite chain for a course, nearest prerequisite first. */
    public static List<String> missingPrerequisiteChain(Connection con, int studentId, String courseKey)
            throws SQLException {
        List<String> out = new ArrayList<>();
        collectMissingPrereqs(con, courseKey, bestCompleted(con, studentId), new HashSet<>(), out);
        return out;
    }

    public static Audit audit(int studentId) throws SQLException {
        StudentProfile.Student student = StudentProfile.findById(studentId);
        if (student == null) throw new IllegalArgumentException("Student not found.");
        if (student.degreeProgramId == null) return null;

        try (Connection con = Db.get()) {
            Program program = null;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT program_id, program_name, degree_type, total_units FROM DegreeProgram WHERE program_id = ?")) {
                ps.setInt(1, student.degreeProgramId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) return null;
                    program = new Program();
                    program.id = rs.getInt(1);
                    program.name = rs.getString(2);
                    program.degreeType = rs.getString(3);
                    program.totalUnits = rs.getInt(4);
                }
            }

            Map<String, Attempt> completed = bestCompleted(con, studentId);
            Set<String> inProgress = inProgressCourses(con, studentId);
            Map<String, CourseSearch.Course> courses = new LinkedHashMap<>();
            for (CourseSearch.Course c : CourseSearch.search(null)) {
                courses.put(c.subject + " " + c.number, c);
            }

            Audit audit = new Audit();
            audit.program = program;
            audit.totalUnits = program.totalUnits;

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT requirement_id, category, subject_code, course_number, required_units, min_grade"
                  + " FROM ProgramRequirement WHERE program_id = ? ORDER BY category, subject_code, course_number")) {
                ps.setInt(1, program.id);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        RequirementProgress row = new RequirementProgress();
                        row.requirementId = rs.getInt(1);
                        row.category = rs.getString(2);
                        String subj = rs.getString(3);
                        String num = rs.getString(4);
                        row.requiredUnits = rs.getInt(5);
                        row.minGrade = rs.getString(6);

                        if (subj != null && num != null) {
                            row.courseKey = subj + " " + num;
                            CourseSearch.Course course = courses.get(row.courseKey);
                            row.title = course == null ? "" : course.title;
                            Attempt a = completed.get(row.courseKey);
                            if (a != null && passes(a.grade, row.minGrade)) {
                                row.completedUnits = Math.min(row.requiredUnits, a.units);
                                row.complete = true;
                            } else {
                                row.missingText = row.courseKey + " not completed with required grade";
                                List<String> chain = missingPrerequisiteChain(con, studentId, row.courseKey);
                                if (!chain.isEmpty()) {
                                    row.missingText += "; missing prerequisite chain: " + String.join(" → ", chain);
                                }
                            }
                            row.inProgress = inProgress.contains(row.courseKey);
                        } else {
                            row.courseKey = null;
                            row.title = row.category + " elective units";
                            int units = 0;
                            StringBuilder missing = new StringBuilder();
                            for (Map.Entry<String, CourseSearch.Course> e : courses.entrySet()) {
                                CourseSearch.Course c = e.getValue();
                                if (!"Elective".equalsIgnoreCase(c.category)) continue;
                                Attempt a = completed.get(e.getKey());
                                if (a != null && passes(a.grade, row.minGrade)) units += a.units;
                            }
                            row.completedUnits = Math.min(row.requiredUnits, units);
                            row.complete = row.completedUnits >= row.requiredUnits;
                            if (!row.complete) {
                                row.missingText = (row.requiredUnits - row.completedUnits) + " elective unit(s) remaining";
                            }
                        }
                        audit.completedUnits += Math.min(row.completedUnits, row.requiredUnits);
                        audit.requirements.add(row);
                    }
                }
            }
            audit.remainingUnits = Math.max(0, audit.totalUnits - audit.completedUnits);
            return audit;
        }
    }

    public static Set<String> incompleteRequiredCourses(int studentId) throws SQLException {
        Set<String> out = new HashSet<>();
        Audit a = audit(studentId);
        if (a == null) return out;
        for (RequirementProgress r : a.requirements) {
            if (!r.complete && r.courseKey != null) out.add(r.courseKey);
        }
        return out;
    }

    public static boolean needsElectiveUnits(int studentId) throws SQLException {
        Audit a = audit(studentId);
        if (a == null) return false;
        for (RequirementProgress r : a.requirements) {
            if (!r.complete && r.courseKey == null) return true;
        }
        return false;
    }
    
    public static int remainingElectiveUnits(int studentId) throws SQLException {
        Audit a = audit(studentId);
        if (a == null) return 0;
        int left = 0;
        for (RequirementProgress r : a.requirements) {
            if (r.courseKey == null) left += Math.max(0, r.requiredUnits - r.completedUnits);
        }
        return left;
    }
}
