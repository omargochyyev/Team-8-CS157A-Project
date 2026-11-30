# CourseLane Setup

## Requirements

- JDK 21
- Maven 3.8+
- Apache Tomcat 10.1
- MySQL Community Server 8+
- Eclipse IDE for Enterprise Java and Web Developers (optional)

## Database

```bash
mysql -u root -p < courselanedb_schema.sql
```

The script drops and recreates `CourseLaneDB` and includes all required demo data. Do not run any additional seed scripts.

Demo accounts:

- Student: `maria.lopez@sjsu.edu` / `password123`
- Admin: `admin@courselane.edu` / `admin123`

## Run with Maven and Tomcat

```bash
mvn package
cp target/courselane-1.0.war /path/to/tomcat/webapps/
/path/to/tomcat/bin/startup.sh
```

Open `http://localhost:8080/courselane-1.0/`.

## Run from Eclipse

1. Import the repository as an existing Maven project.
2. Set the project runtime to Tomcat v10.1.
3. Run the project on the Tomcat server.

If Maven is unavailable, copy `src/main/java` and `src/main/webapp` into a Dynamic Web Project and add `jbcrypt-0.4.jar` plus `mysql-connector-j-8.4.0.jar` to the build path and Tomcat `lib/` directory.

## Database configuration

Defaults are localhost MySQL, database `CourseLaneDB`, user `root`, password `password`. Override them before starting Tomcat when needed:

```bash
export COURSELANE_DB_URL='jdbc:mysql://localhost:3306/CourseLaneDB?autoReconnect=true&useSSL=false'
export COURSELANE_DB_USER=root
export COURSELANE_DB_PASSWORD=password
```

## Verification checklist

- Public pages render: `home.jsp`, `courses.jsp`, `course.jsp?subject=CS&number=157A`, `professors.jsp`, `professor.jsp?id=1`, `compare.jsp`
- Guest access to `profile.jsp`, `degree_audit.jsp`, `roadmap.jsp`, and `admin_dashboard.jsp` redirects to login
- Maria can log in, edit enrollment records, view her degree audit, and validate a roadmap
- Student accounts cannot open the admin dashboard
- Admin can log in and manage courses, professors, terms, sections, prerequisites, and review visibility
- Review submission only accepts professor/course/term/section combinations present in `Section`

## Troubleshooting

- `Communications link failure`: MySQL is not running or `COURSELANE_DB_URL` is wrong
- `Access denied`: fix `COURSELANE_DB_USER` / `COURSELANE_DB_PASSWORD`
- `Unknown database 'CourseLaneDB'`: rerun `courselanedb_schema.sql`
- Review foreign-key errors: the selected professor did not teach that exact course section
- Missing driver/BCrypt classes: rebuild with `mvn package` or add the jars manually
