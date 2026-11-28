/*
Daily SQL Practice (Days 1-10) - PostgreSQL
Practice database: departments, employees, projects, employee_projects
Topics: JOINs (inner/left/full/cross/self), GROUP BY/HAVING, CASE WHEN, subqueries
(correlated, EXISTS, ALL), CTEs (incl. recursive), window functions (RANK, DENSE_RANK,
LAG/LEAD, ROW_NUMBER, running totals), set operations, ROLLUP, STRING_AGG, views
*/

CREATE TABLE departments (
    dept_id     INT PRIMARY KEY,
    dept_name   VARCHAR(50),
    location    VARCHAR(50)
);

CREATE TABLE employees (
    emp_id      INT PRIMARY KEY,
    emp_name    VARCHAR(50),
    dept_id     INT REFERENCES departments(dept_id),
    manager_id  INT REFERENCES employees(emp_id),
    salary      NUMERIC(10,2),
    hire_date   DATE
);

CREATE TABLE projects (
    project_id   INT PRIMARY KEY,
    project_name VARCHAR(50),
    dept_id      INT REFERENCES departments(dept_id),
    budget       NUMERIC(10,2),
    start_date   DATE
);

CREATE TABLE employee_projects (
    emp_id     INT REFERENCES employees(emp_id),
    project_id INT REFERENCES projects(project_id),
    hours_logged INT
);
INSERT INTO departments VALUES
(1, 'Engineering', 'Bengaluru'),
(2, 'Sales', 'Mumbai'),
(3, 'HR', 'Delhi'),
(4, 'Marketing', 'Bengaluru');

INSERT INTO employees VALUES
(101, 'Aditi', 1, NULL, 95000, '2021-03-15'),
(102, 'Rahul', 1, 101, 72000, '2022-06-01'),
(103, 'Sneha', 2, NULL, 68000, '2020-11-20'),
(104, 'Kiran', 2, 103, 55000, '2023-01-10'),
(105, 'Meera', 3, NULL, 60000, '2019-07-05'),
(106, 'Arjun', 4, NULL, 71000, '2021-09-25'),
(107, 'Divya', 1, 101, 80000, '2022-02-14'),
(108, 'Farah', 4, 106, 58000, '2023-05-30');

INSERT INTO projects VALUES
(201, 'Website Revamp', 1, 200000, '2023-01-01'),
(202, 'Sales CRM', 2, 150000, '2023-02-15'),
(203, 'Ad Campaign', 4, 90000, '2023-03-01');

INSERT INTO employee_projects VALUES
(101, 201, 120), (102, 201, 90), (107, 201, 100),
(103, 202, 80), (104, 202, 60),
(106, 203, 70), (108, 203, 50);

SELECT * FROM departments;
SELECT * FROM employees;
SELECT * FROM projects;
SELECT * FROM employee_projects;

/*1.Get all employees from the Engineering department.
2.List employee names and their salaries, sorted highest to paid first.
3.Find the average salary across all employees.
*/
SELECT emp_id ,emp_name 
FROM employees 
JOIN departments ON employees.dept_id = departments.dept_id
WHERE dept_name = 'Engineering';

SELECT emp_name,salary FROM employees ORDER BY salary DESC;

SELECT AVG(salary) AS avg_salary FROM employees;

/* Day 2 
SQL — Question 1:
Count how many employees are in each department. 
(Hint: you'll need GROUP BY here since you want a count per department, not one overall count.)

SQL — Question 2:
Find all employees who earn more than 65000.
*/

SELECT dept_id,COUNT(*) AS Emp_count FROM employees GROUP BY dept_id;

SELECT departments.dept_name, COUNT(*) AS Emp_count 
FROM employees 
JOIN departments ON employees.dept_id = departments.dept_id  
GROUP BY departments.dept_name ;

SELECT emp_name,salary FROM employees WHERE salary > 65000;

SELECT departments.dept_name,
COUNT(project_name) 
FROM projects 
JOIN departments ON projects.dept_id  = departments.dept_id  
GROUP BY departments.dept_name;

SELECT emp_name, salary
FROM employees
WHERE salary = (SELECT MAX(salary) FROM employees);

SELECT emp_name, salary
FROM employees
ORDER BY salary DESC
LIMIT 1;

/* Day 3

SQL — Question 1 (HAVING):
Find departments that have more than 2 employees. (Hint: you already wrote the department employee-count query on 
Day 2 — now add a filter on top of that grouped result. Can you use WHERE for this, or do you need something else?)
*/
SELECT departments.dept_name, COUNT(emp_name) AS Emp_count 
FROM employees 
JOIN departments ON employees.dept_id = departments.dept_id  
GROUP BY departments.dept_name
HAVING COUNT(emp_name) > 2;

/*SQL — Question 2 (CASE WHEN):
Write a query that labels each employee as 'High' if salary > 70000, otherwise 'Low'. Show emp_name, salary, and this new label.
*/

SELECT emp_name,salary,
CASE 
	WHEN salary > 70000 THEN 'High'
	ELSE 'Low'
END AS salary_category
FROM employees;

/*Q3 (JOIN + WHERE): List all projects along with their department name, only for projects with a budget greater than 100000.
 Q4 (CASE WHEN, 3 categories): Label each employee's salary as 'High' (>80000), 'Medium' (60000-80000), or 'Low' (<60000). Show emp_name, salary, and the label.
Q5 (GROUP BY + HAVING, different aggregate): Find departments where the average employee salary is above 65000.
Q6 (JOIN across 3 tables): List employee names along with the project names they're working on. (Hint: you'll need to join employees → employee_projects → projects.)
Q7 (Aggregate + GROUP BY): Find the total hours logged per project.
Q8 (Subquery): Find employees who are NOT assigned to any project. (Hint: think about NOT IN or NOT EXISTS with a subquery on employee_projects.)
*/

SELECT projects.project_name, departments.dept_name,projects.budget 
FROM projects 
JOIN departments ON projects.dept_id = departments.dept_id 
WHERE projects.budget > 100000;
	
SELECT emp_name,salary,
CASE 
	WHEN salary > 80000 THEN 'High'
	WHEN salary<=80000 AND salary >= 60000 THEN 'Medium'
	ELSE 'Low'
END AS salary_category
FROM employees;

SELECT departments.dept_name, AVG(employees.salary) AS avg_salary
FROM employees
JOIN departments ON employees.dept_id = departments.dept_id 
GROUP BY departments.dept_name
HAVING AVG(employees.salary) > 65000;

SELECT employees.emp_name, projects.project_name
FROM employee_projects 
JOIN employees ON employees.emp_id = employee_projects.emp_id
JOIN projects ON projects.project_id = employee_projects.project_id;

SELECT projects.project_name,SUM(employee_projects.hours_logged) AS total_hours 
FROM  employee_projects
join projects ON employee_projects.project_id = projects.project_id
GROUP BY projects.project_name;

SELECT emp_name
FROM employees
WHERE emp_id NOT IN (SELECT emp_id FROM employee_projects);

/*SQL — Question 1 (EXISTS):
Find all employees who ARE assigned to at least one project — but this time using EXISTS instead of IN. (Hint: EXISTS checks a subquery for any matching row, usually written as a correlated subquery — meaning the subquery references the outer table.)

SQL — Question 2 (UNION):
Get a combined list of all department names and all project names in one single column (call it name). (Hint: UNION combines results from two SELECT statements — think about what each SELECT would look like separately, then how to join them.)

SQL — Question 3 (Window function — new concept!):
Rank employees by salary within their department, highest to lowest. This introduces RANK() OVER (PARTITION BY ... ORDER BY ...) — a new syntax, so I'll walk you through it if you want, or you can try guessing the structure first based on what you know about ORDER BY and GROUP BY.

Q4 (RANK vs DENSE_RANK — new twist):
Rank ALL employees by salary (no department grouping this time) using RANK(). Then think about this: if two employees had the same salary, would RANK() skip a number afterward? (E.g., two people tied at rank 2 — does the next person get rank 3 or rank 4?) Try researching or guessing what DENSE_RANK() does differently, then write both queries and compare

Q5 (LAG — new function):
For each employee, show their salary and the salary of the previous employee when ordered by salary ascending. (Hint: LAG(salary) OVER (ORDER BY salary ASC) gives you the previous row's value.)

Q6 (Self-join):
List each employee alongside their manager's name. (Hint: employees has manager_id, which is itself an emp_id — so you're joining the table to itself. You'll need aliases like e for employee and m for manager.)

Q7 (COUNT + CASE WHEN combo):
Count how many employees earn above 70000 vs at or below 70000 — but in a single query with two columns (above_70k, at_or_below_70k), not two separate queries. (Hint: SUM(CASE WHEN ... THEN 1 ELSE 0 END).)

Q8 (Multiple JOIN + GROUP BY):
For each employee, show their total hours logged across all projects — including employees with 0 hours (i.e., Meera should show up with 0, not be excluded). (Hint: think about which JOIN type keeps unmatched rows — INNER JOIN won't include Meera since she has no matching row in employee_projects.)
*/

SELECT emp_name
FROM employees e
WHERE EXISTS (
    SELECT 1 FROM employee_projects ep WHERE ep.emp_id = e.emp_id
);

SELECT dept_name AS name FROM departments 
UNION
SELECT project_name FROM projects ;

SELECT employees.emp_name,employees.salary, departments.dept_name, 
RANK() OVER(
PARTITION BY departments.dept_name
ORDER BY  employees.salary DESC) AS ranked
FROM employees
JOIN departments ON employees.dept_id = departments.dept_id;

SELECT emp_name, salary, 
RANK() OVER(
ORDER BY salary DESC) AS ranked
FROM employees;

SELECT emp_name, salary, 
DENSE_RANK() OVER(
ORDER BY salary DESC) AS ranked
FROM employees;

SELECT emp_name,salary,
LAG(salary) OVER(
ORDER BY salary)AS previous_salary
FROM employees;

SELECT emp_name,salary,
LEAD(salary) OVER(
ORDER BY salary)AS next_salary
FROM employees;

--self join--
SELECT e.emp_name, e.emp_id, m.emp_name, m.emp_id
FROM employees e
JOIN employees m ON e.manager_id  = m.emp_id;

SELECT
	SUM(CASE WHEN salary > 70000 THEN 1 ELSE 0 END) AS above_70k,
	SUM(CASE WHEN salary <= 70000 THEN 1 ELSE 0 END) AS at_or_below_70k
FROM employees;

SELECT e.emp_name, COALESCE(SUM(hours_logged), 0) AS total_hours
FROM employees e
LEFT JOIN employee_projects h ON e.emp_id = h.emp_id
GROUP BY e.emp_name;

--INTERSECT--
SELECT dept_name FROM departments WHERE dept_id IN (SELECT dept_id FROM employees)
INTERSECT
SELECT dept_name FROM departments WHERE dept_id IN (SELECT dept_id FROM projects);

--EXCEPT--
SELECT dept_name FROM departments
WHERE dept_id IN (
    SELECT dept_id FROM employees
    EXCEPT
    SELECT dept_id FROM projects
);

WITH RECURSIVE mgmt_chain AS (
    SELECT emp_id, emp_name, manager_id
    FROM employees
    WHERE emp_name = 'Rahul'
    
    UNION ALL
    
    SELECT e.emp_id, e.emp_name, e.manager_id
    FROM employees e
    JOIN mgmt_chain m ON e.emp_id = m.manager_id
)
SELECT * FROM mgmt_chain;

/* Q2 (Review — CTE, non-recursive):
Using a regular WITH clause, find employees who earn more than their department's average salary.
(Hint: first compute department averages in the CTE, then join back to employees and compare.)*/

WITH dept_avg AS (
    SELECT dept_id, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY dept_id
)
SELECT e.emp_name, e.salary, d.avg_salary
FROM employees e
JOIN dept_avg d ON e.dept_id = d.dept_id
WHERE e.salary > d.avg_salary;

/* Q3 (LIKE — new, pattern matching):
Find all employees whose name starts with the letter 'A'.

Q4 (Date functions — new):
Find all employees who were hired after January 1, 2022. (You already know how to filter dates with WHERE, but try using EXTRACT(YEAR FROM hire_date) as an alternative way to get just the year — find employees hired in 2022 specifically using this function.)

Q5 (String functions — new):
Show each employee's name in UPPERCASE, along with the length of their name (hint: UPPER() and LENGTH()).

Q6 (Correlated subquery — new twist on subqueries):
Find employees who earn more than the average salary of their own department — but this time write it using a correlated subquery instead of a CTE (like Q2 earlier). 
This means the subquery references the outer query's row:

Q7 (Multiple JOIN + aggregate, review but harder):
For each department, show the department name, number of employees, and total salary paid (sum of all salaries in that department).

Q8 (HAVING + JOIN combo, review):
Find departments where the total project budget exceeds 100000.
*/
SELECT emp_name FROM employees WHERE emp_name LIKE 'A%';

SELECT emp_name,hire_date FROM employees WHERE EXTRACT(YEAR FROM hire_date ) = 2022;

SELECT UPPER(emp_name),LENGTH(emp_name) FROM employees ;

SELECT emp_name, salary, dept_id
FROM employees e1
WHERE salary > (
    SELECT AVG(salary) FROM employees e2 WHERE e2.dept_id = e1.dept_id
);

SELECT d.dept_name,COUNT(e.emp_name)AS count_of_emp,SUM(e.salary) AS total_salary
FROM employees e
JOIN departments d ON e.dept_id  = d.dept_id 
GROUP BY d.dept_name;

SELECT d.dept_name,SUM(p.budget) 
FROM departments d
JOIN projects p ON d.dept_id = p.dept_id 
GROUP BY d.dept_name
HAVING SUM(p.budget) > 100000;


WITH ranked_emp AS (
    SELECT emp_name, salary, dept_id,
           RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS rnk
    FROM employees
)
SELECT * FROM ranked_emp WHERE rnk <= 2;

SELECT emp_name || ' - ' || dept_name AS emp_dept
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id;

/*Q3 (Multiple aggregates, review):
For each department, show the minimum, maximum, and average salary. 
Try writing this one fully yourself — you've done all three aggregates before, just combine them in one SELECT with a GROUP BY.
*/

SELECT d.dept_name, MIN(e.salary), MAX(e.salary), AVG(e.salary) 
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_name;

/*Q4 (Nested CTEs): Find the department with the highest average salary. (Hint: first CTE computes avg salary per department, then you select the max from that result.)

Q5 (ILIKE — case-insensitive search, new): Find all employees whose name contains the letter 'a' or 'A', regardless of case. (Hint: ILIKE is PostgreSQL's case-insensitive version of LIKE.)

Q6 (Date difference — new): For each employee, 
calculate how many years they've been with the company (using hire_date and today's date). (Hint: AGE(CURRENT_DATE, hire_date) gives an interval; 
or you can use EXTRACT(YEAR FROM AGE(CURRENT_DATE, hire_date)) for just the number of years.)

Q8: Write this yourself — how many different departments have at least one project? (Hint: COUNT(DISTINCT dept_id) from projects.)

Q9: Write this yourself — employee count per department, sorted from most to fewest
*/
WITH dept_avg AS (
    SELECT dept_id, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY dept_id
)
SELECT dept_id, avg_salary
FROM dept_avg
ORDER BY avg_salary DESC
LIMIT 1;

SELECT emp_name FROM employees WHERE emp_name ILIKE '%A%';

SELECT emp_name,hire_date,
EXTRACT(YEAR FROM AGE(CURRENT_DATE, hire_date)) AS number_of_years 
FROM employees;

-- CROSS JOIN
SELECT e.emp_name, p.project_name
FROM employees e
CROSS JOIN projects p;

SELECT COUNT(DISTINCT dept_id)
FROM projects;

SELECT d.dept_name, COUNT(e.emp_name) AS count_emp
FROM  employees e
JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_name
ORDER BY count_emp DESC;

CREATE VIEW emp_dept_view AS
SELECT e.emp_name, e.salary, d.dept_name
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id;

SELECT * FROM emp_dept_view WHERE salary > 70000;

/*Q2 (Window function — SUM OVER, new variant):
Show each employee's salary alongside a running total of salaries (ordered by salary ascending). Hint: SUM(salary) OVER (ORDER BY salary ASC) — similar structure to RANK() OVER, but accumulates instead of ranks.

Q3 (NULL handling — COALESCE review + NULLIF new):
For each employee, show their manager_id, but display 'No Manager' instead of NULL. Then separately, try NULLIF(salary, 55000) 
on Kiran's row — see what this returns and think about when you'd want a value to become NULL instead of replacing NULL.

Q4 (Review — complex JOIN + aggregate):
For each project, show the project name and how many distinct employees are working on it.
*/

SELECT emp_name, salary,SUM(salary) 
OVER(ORDER BY salary
)AS total_salary
FROM employees;

SELECT emp_name, COALESCE(manager_id::text, 'No Manager') AS manager_info
FROM employees;
SELECT emp_name, salary, NULLIF(salary, 55000) AS salary_check
FROM employees
WHERE emp_name = 'Kiran';

SELECT p.project_name,COUNT(DISTINCT b.emp_id)
FROM  employee_projects b
JOIN projects p ON b.project_id = p.project_id 
GROUP BY  p.project_name;

--1. Find all departments that have zero employees (if any) — think about which JOIN type and NULL check would reveal this.
SELECT d.dept_name, d.dept_id  
FROM departments d
LEFT JOIN employees e ON d.dept_id  = e.dept_id  
WHERE e.emp_id IS NULL;

--2. Find the second-highest salary in the company (without using LIMIT/OFFSET — try using a subquery or DENSE_RANK instead).
SELECT emp_name,salary FROM(
SELECT emp_name,salary,
DENSE_RANK()OVER(
ORDER BY salary DESC
)AS second_highest FROM employees) AS ranked
WHERE second_highest = 2;

--3. For each employee, show their salary and how much higher or lower it is compared to the company-wide average salary.
SELECT emp_name,salary,AVG(salary) OVER() AS company_average,
salary - AVG(salary) OVER() AS salary_diff
FROM employees;

/*4. Find employees whose salary is higher than at least one other employee in a different department
(hint: think about a subquery with >ANY or a simpler join-based approach).*/
SELECT DISTINCT e1.emp_name
FROM employees e1
JOIN employees e2 ON e1.dept_id <> e2.dept_id AND e1.salary > e2.salary;

/*5. Show each department along with a comma-separated 
list of all employee names in that department (hint: look up STRING_AGG(), a new function for this).*/
SELECT d.dept_name ,STRING_AGG(e.emp_name,',') 
FROM employees e
JOIN departments d ON e.dept_id  = d.dept_id  
GROUP BY dept_name  ;

--6. Find the project with the highest total hours logged across all employees.
SELECT project_id,SUM(hours_logged) AS total_hours
FROM employee_projects
GROUP BY  project_id
ORDER BY total_hours DESC
LIMIT 1;

--7. Write a query using ROW_NUMBER() to assign a unique sequential number to each employee ordered by hire_date (oldest first).
SELECT emp_name, hire_date,
ROW_NUMBER() OVER(ORDER BY hire_date) AS unique_sequential_number
FROM employees;

/*8. Find all pairs of employees who work on the same project 
(hint: self-join employee_projects to itself on project_id, making sure not to pair an employee with themselves).*/


/*9. Create a view called dept_summary showing department name,
employee count, and total salary — then query it to find departments with more than 3 employees.*/
CREATE VIEW dept_summary AS
SELECT d.dept_name,COUNT(e.emp_name) AS count_emp, SUM(e.salary) AS total_salary
FROM employees e
JOIN departments d ON e.dept_id  = d.dept_id 
GROUP BY d.dept_name;

SELECT dept_name 
FROM dept_summary 
WHERE count_emp > 3;

/*10. Find employees hired in the same year as Rahul
(without hardcoding the year — use a subquery to find Rahul's hire year first).*/
SELECT emp_name,hire_date 
FROM employees
WHERE EXTRACT(YEAR FROM hire_date) = (SELECT EXTRACT(YEAR FROM hire_date) FROM employees WHERE emp_name = 'Rahul' );

--GROUPING SETS / ROLLUP — new, advanced

--Show total salary by department, PLUS a grand total row at the end — all in one query. This introduces ROLLUP:
SELECT dept_id, SUM(salary) AS total_salary
FROM employees
GROUP BY ROLLUP(dept_id);

/*Q2 (Subquery in SELECT — new placement):
For each employee, show their name, salary, and department's average salary — but this time write the department average as a subquery directly inside 
the SELECT (not a JOIN or CTE):*/
SELECT emp_name, salary,
    (SELECT AVG(salary) FROM employees e2 WHERE e2.dept_id = e1.dept_id) AS dept_avg
FROM employees e1;

/*Q3 (Review, harder combo): Find departments 
where the number of employees is greater than the number of projects.*/
SELECT d.dept_id, d.dept_name
FROM departments d
WHERE (SELECT COUNT(*) FROM employees e WHERE e.dept_id = d.dept_id) >
      (SELECT COUNT(*) FROM projects p WHERE p.dept_id = d.dept_id);

/*Q4 (BETWEEN + review): Find employees hired between 2021 and 2022 (inclusive), 
using BETWEEN instead of separate >=/<= conditions.*/
SELECT emp_name,hire_date
FROM employees
WHERE hire_date BETWEEN '2021-01-01' AND '2022-12-31';

/*Q5. Find the employee with the second-lowest salary.

Q6. For each project, show the project name and the average hours logged by employees working on it.

Q7. Find all employees who were hired before their department's average hire date.
(Think about what "average hire date" even means — can you average dates directly, or do you need a workaround?)

Q8. Show each department's name and the name of its highest-paid employee in that department (not just the salary — the actual person).

Q9. Find the total number of employee-project assignments (just a row count from employee_projects), and separately, the number of employees who have MORE than one project assigned.

Q10. Write a query that returns 'Senior' if an employee's tenure (years since hire_date) is 4+ years, 'Mid' if 2-3 years, and 'Junior' if less than 2 years
— using CASE WHEN combined with the AGE()/EXTRACT() functions you learned on Day 6.*/

SELECT salary FROM employees ORDER BY salary LIMIT 1 OFFSET 1;

SELECT p.project_name, AVG(e.hours_logged) AS avg_hours
FROM employee_projects e
JOIN projects p ON e.project_id = p.project_id
GROUP BY p.project_name;

SELECT dept_name, emp_name, salary
FROM (
    SELECT d.dept_name, e.emp_name, e.salary,
           RANK() OVER (PARTITION BY d.dept_id ORDER BY e.salary DESC) AS rnk
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
) t
WHERE rnk = 1;

SELECT COUNT(*) AS total_assigment FROM employee_projects;

SELECT emp_name ,hire_date ,EXTRACT(YEAR FROM AGE(hire_date )),
	CASE
		WHEN EXTRACT(YEAR FROM AGE(hire_date )) >= 4 THEN 'Senior'
		WHEN EXTRACT(YEAR FROM AGE(hire_date )) >= 2 THEN  'Mid'
		ELSE 'Junior'
	END AS year_exp
FROM employees;

--Q1 (FULL OUTER JOIN — new):
SELECT d.dept_name, p.project_name
FROM departments d
FULL OUTER JOIN projects p ON d.dept_id = p.dept_id;

/*Q2 (Multiple window functions together):
Show each employee's salary, their rank within department (RANK()), 
and what percentage of their department's total salary they represent. 
(Hint: for the percentage, you can use salary / SUM(salary) OVER (PARTITION BY dept_id) * 100.)

Q3 (Self-practice, no hints): Find the difference in salary between each employee and 
the highest earner in their own department (0 for the highest earner themselves).

Q4 (Self-practice, no hints): Find all departments where every single employee earns above 60000 
(hint: think about MIN(salary) > 60000 per department).*/

SELECT emp_name, salary,
RANK() 
OVER (PARTITION BY dept_id ORDER BY salary DESC) AS salary_rank_in_dept,
(salary/SUM(salary)OVER (PARTITION BY dept_id)*100) AS dept_salary
FROM employees; 

SELECT emp_name, salary,
(MAX(salary)OVER (PARTITION BY dept_id )- salary) AS emp_salary_diff
FROM employees; 

SELECT dept_id
FROM employees
GROUP BY dept_id
HAVING MIN(salary) > 60000;

/*Q5. Find employees who earn more than ALL employees in the HR department. (Hint: think about > ALL (subquery).)

Q6. For each employee, show their name and a flag column 'Above Avg' or 'Below Avg' based on whether their salary is above or below the company-wide average (not department average this time).

Q7. Find the three most recently hired employees (across the whole company, not per department).

Q8. Show the total budget of all projects, grouped by department, but only include departments where that total exceeds the company's overall average project budget.

Q9. Find employees who share the same hire year as at least one other employee (i.e., hire years that aren't unique).

Q10. Write a query that shows each department's name, employee count, and a column showing 'Needs Hiring' if the department has fewer than 2 employees, otherwise 'Staffed'.

Q11. Find the average number of hours logged per employee across all their project assignments (not per project — per employee, summing across all their projects first, then averaging that total across all employees).

Q12. Using a window function, show each project's budget alongside the difference between its budget and the NEXT highest project budget (hint: LEAD() ordered by budget descending).
*/
SELECT *
FROM employees
WHERE salary > ALL (SELECT e.salary FROM employees e JOIN departments d ON e.dept_id = d.dept_id
WHERE dept_name = 'HR');

SELECT emp_name,
	CASE
		WHEN salary > (SELECT AVG(salary) FROM employees) THEN 'Above Avg'
		ELSE 'Below Avg'
	END AS salary_flag
FROM employees;

SELECT emp_name,hire_date
FROM employees
ORDER BY hire_date DESC
LIMIT 3;

SELECT dept_id ,SUM(budget) AS total_budget
FROM projects
GROUP BY dept_id
HAVING SUM(budget) > (SELECT AVG(budget) FROM projects);

SELECT d.dept_name,COUNT(e.emp_id) AS count_emp,
	CASE
		WHEN COUNT(e.emp_id) < 2 THEN 'Needs Hiring'
		ELSE 'Staffed'
	END AS staffing_status
FROM departments d 
LEFT JOIN employees e ON d.dept_id  = e.dept_id 
GROUP BY d.dept_name;

SELECT AVG(total_hours) AS avg_hours
FROM
(SELECT emp_id,SUM(hours_logged) AS total_hours
FROM employee_projects
GROUP BY emp_id) AS employee_totals;

SELECT project_name,budget,LEAD(budget) 
OVER(
ORDER BY budget DESC) AS next_project_budget,
(budget - LEAD(budget) OVER(ORDER BY budget DESC))AS budget_diff
FROM projects;

/*Q1 (Conditional aggregation, pivot-style):
In one row per department, show dept_name, the number of employees earning above 70000 (high_earners), and the number earning 70000 or below (others).
You used SUM(CASE WHEN...) once on the whole table. Now combine it with GROUP BY and a JOIN.

Q4 (Multiple CTEs chained):
Use two CTEs in a single query. The first computes total hours per employee. The second computes the average of those totals. 
The final SELECT lists employees whose total hours are above that average. Syntax skeleton:

Q5 (Write a recursive CTE yourself):
Last time you only ran one I gave you. This time write one that shows everyone who reports to Aditi, directly or indirectly, with a level column (1 for direct reports, 2 for their reports). 
Hint: start from Aditi’s row, and the recursive part joins on e.manager_id = chain.emp_id.

Q2 (Self-practice, no hints): Find departments whose total salary is more than 25% of the company’s total salary.

Q3 (Self-practice, no hints): Find employees who work on more than one project and earn above the company average.*/

SELECT d.dept_name,
	SUM(CASE WHEN e.salary > 70000 THEN 1 ELSE 0 END) AS high_earners,
	SUM(CASE WHEN e.salary <= 70000 THEN 1 ELSE 0 END) AS  Others
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_name;

SELECT d.dept_name, SUM(e.salary) AS total_salary
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_name
HAVING SUM(e.salary) > 0.25 * (SELECT SUM(salary) FROM employees );

SELECT e.emp_name,COUNT(h.project_id)
FROM employees e
JOIN employee_projects h ON e.emp_id = h.emp_id
WHERE e.salary > (SELECT AVG(salary) FROM employees)
GROUP BY e.emp_name 
HAVING COUNT(h.project_id) > 1;

WITH emp_hours AS (
    SELECT emp_id, SUM(hours_logged) AS total_hours
    FROM employee_projects
    GROUP BY emp_id
),
avg_hours AS (
    SELECT AVG(total_hours) AS avg_total
    FROM emp_hours
)
SELECT emp_id, total_hours FROM emp_hours, avg_hours
WHERE total_hours > avg_total;
