# Life Insurance Management System

A semester team project built with Java 17, Spring Boot 3.2.1, Thymeleaf and MySQL. Customers apply for cover, manage beneficiaries and file claims. Staff use separate dashboards to review applications, assess risk, calculate premiums and record payments.

## Try it locally

Use a disposable MySQL 8 database and fictional records. This classroom application stores account passwords in plain text. Keep it on your own computer and use a unique test password.

1. Clone this repository and open its root directory. The source and Maven wrapper are already here. The older ZIP is an earlier snapshot.
2. Install JDK 17 and MySQL 8. Set `JAVA_HOME` to your JDK installation.
3. Start MySQL on `127.0.0.1:3306`. In a MySQL client with permission to create a database, run [schema.sql](schema.sql) **once on a fresh installation**. From a MySQL prompt opened in the project directory, use `SOURCE schema.sql;`. The script creates `v1_16_thuli_life_insurance`, 13 tables and six roles. It includes the policy cancellation fields. It creates no user accounts.
4. Set `DB_USERNAME` and `DB_PASSWORD` in your shell or IDE. Use a local MySQL account with access to the project database. Keep these values out of source control. If you already have the database, back it up and check the schema before starting. Hibernate uses `ddl-auto=update`.
5. Run the tests, then start the server from the repository root.

| Environment | Run tests | Start the application |
| --- | --- | --- |
| Windows PowerShell | `.\mvnw.cmd test` | `.\mvnw.cmd spring-boot:run` |
| macOS or Linux | `sh mvnw test` | `sh mvnw spring-boot:run` |
| Installed Maven | `mvn test` | `mvn spring-boot:run` |

Open [the registration page](http://localhost:8080/register) and create a test customer. Sign in at [the login page](http://localhost:8080/login) and submit a policy application.

## Explore the workflow

| Role | What to try |
| --- | --- |
| Customer | Apply for a policy, maintain beneficiaries and file a claim |
| Customer Service Executive | Review customer details and check submitted applications |
| Senior Insurance Advisor | Assess applications, review claims and record recommendations |
| Finance Officer | Review premiums, schedule payments and process payouts |
| HR/Admin Manager | Manage staff and resolve policy disputes |
| IT System Analyst | Publish announcements and review audit logs |

To try a staff dashboard, register a separate fictional user named `demo_cse`, log out and run this query in your local test database. Sign in again as that user. Substitute another role from the table to explore its dashboard with a separate test account.

```sql
USE v1_16_thuli_life_insurance;
UPDATE users AS u
JOIN roles AS r ON r.role_name = 'Customer Service Executive'
SET u.role_id = r.role_id
WHERE u.username = 'demo_cse';
```

## Source guide

- [Controllers and services](src/main/java/com/life_insurance_system) handle web requests and business rules. Repositories use Spring Data JPA.
- [Premium strategies](src/main/java/com/life_insurance_system/strategy) implement separate calculations for term, whole and universal life products.
- [Thymeleaf templates](src/main/resources/templates) contain the six dashboards and shared messaging views.
- [User service tests](src/test/java/com/life_insurance_system/service/UserServiceTest.java) cover successful login, an incorrect password and customer registration using mocked repositories.
