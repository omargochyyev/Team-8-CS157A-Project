# CourseLane

Academic planning system for SJSU CS students: course search, prerequisite tracking, degree audits, semester roadmaps, and professor review analytics.

## Tech stack

- Java 21, Jakarta Servlet/JSP, Apache Tomcat 10.1
- MySQL Community Server 8+
- Maven for dependency management (`jbcrypt`, MySQL Connector/J)

## Features

- Student/admin registration, login, logout, sessions, and route protection
- Editable completed, transfer, and in-progress enrollment records
- Course search/details with prerequisites, sections, professors, times, and seats
- Degree audit with progress bars, missing prerequisite chains, transfer credit, and repeated-course replacement
- Roadmap creation/editing, validation, and degree-aware generation with elective slots
- Professor ratings, trends, review themes, workload averages, and review submission
- Side-by-side professor comparison including workload
- Admin dashboard for courses, professors, terms, sections, prerequisites, and review moderation
- Database constraint requiring reviews to reference sections actually taught by that professor

## Quick start

1. Install JDK 21, Maven, Tomcat 10.1, and MySQL 8+.
2. Create the demo database:

   ```bash
   mysql -u root -p < courselanedb_schema.sql
   ```

   This recreates `CourseLaneDB`; back up anything needed first.

3. Build and deploy the WAR, or import the Maven project into Eclipse and run it on Tomcat 10.1:

   ```bash
   mvn package
   cp target/courselane-1.0.war /path/to/tomcat/webapps/
   ```

4. Open `http://localhost:8080/courselane-1.0/`.

The detailed Eclipse/manual Tomcat setup is in [SETUP.md](SETUP.md).

## Demo accounts

- Student: `maria.lopez@sjsu.edu` / `password123`
- Admin: `admin@courselane.edu` / `admin123`

All seeded student accounts use `password123`.

## Configuration

`src/main/java/courselane/Db.java` reads these optional environment variables:

```bash
COURSELANE_DB_URL=jdbc:mysql://localhost:3306/CourseLaneDB?autoReconnect=true&useSSL=false
COURSELANE_DB_USER=root
COURSELANE_DB_PASSWORD=password
```

## Main pages

- `courses.jsp` / `course.jsp` — course catalog, prerequisites, sections, and seat availability
- `profile.jsp` — preferences and enrollment editor
- `degree_audit.jsp` — degree requirements and progress
- `roadmap.jsp` — roadmap editor, validation, and generation
- `professors.jsp` / `professor.jsp` — professor analytics and reviews
- `compare.jsp` — professor comparison
- `admin_dashboard.jsp` — admin management and moderation
