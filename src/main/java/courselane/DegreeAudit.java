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
}
