 use hr_training;
-- select * from employees;
-- select * from departments;
-- select * from employees where department_id=1;
-- select * from employees where department_id =1 and gender ='Male';
#not working select * from employees where department_id =1 and gender is ('Male');
#select lower(gender) as gender_1 from employees where department_id =1 and gender = 'male';
#select first_name,date_of_birth,current_date() as today,timestampdiff(year,date_of_birth,current_date()) as age from employees where department_id =1;
#select first_name,date_of_birth,current_date() as today ,timestampdiff(year,date_of_birth,current_date()) as age from employees where department_id=1 order by age desc;
#select* from employees where department_id =1 and hire_date >='2026-01-01';
#select first_name,hire_date,date_format(hire_date,'%d-%M-%y') from employees where department_id =1 and hire_date>='2026-01-01';
#select * from employees
#select * from employees where salary >100000 and employment_status = 'Active' order by salary desc limit 5;
#select * from hr_training.employees where department_id in (1,3) and employment_status = 'Active'; #database.column alternate use hr_training
#select * from hr_training.employees where hire_date limit 5;
#select * from departments;
#select a.first_name,b.department_name from employees a inner join departments b on a.department_id = b.department_id;
/*
select a.first_name,b.department_name,c.city
from employees a inner join departments b
on a.department_id= b.department_id
inner join locations c
on b.location_id = c.location_id
*/
select * from departments;
select a.first_name,b.department_name from employees a
inner join  departments b on a.department_id=b.department_id
where b.department_name in ('Sales','Engineering');
#using like
select a.first_name,b.department_name from employees a
inner join  departments b on a.department_id=b.department_id
where b.department_name like 'engin%r%' ;
---
use hr_training
select b.department_name,count(*) from employees a inner join departments b
on a.department_id = b.department_id
group by b.department_name;

select b.department_name,a.first_name,b.department_id from employees a left join departments b
on a.department_id=b.department_id;

select b.department_name,a.first_name,c.job_title
from employees a left join departments b
on a.department_id=b.department_id
inner join jobs c on c.job_id = a.job_id;

select b.department_name,sum(a.salary)/count(*) as avg_salary,avg(a.salary)
from employees a inner join departments b
on a.department_id=b.department_id
where a.employment_status = 'Active'
group by b.department_name;
--
select a.first_name,b.department_name,a.salary,rank () over (partition by b.department_name order by a.salary) s1
from employees a inner join departments b
on a.department_id=b.department_id
where a.employment_status = 'Active';

select * from (
select a.first_name,b.department_name,a.salary,rank () over (partition by b.department_name order by a.salary desc) as salary_rank
from employees a inner join departments b
on a.department_id=b.department_id
) t where salary_rank<=1 order by t.salary desc;


select a.first_name,b.department_name,a.salary
from employees a inner join departments b on a.department_id=b.department_id
group by a.first_name,b.department_name,a.salary order by a.salary desc;


##using concat
select concat(first_name,' ',last_name) as full_name from employees;
#counting missing emlpoyees
-- Count NULLs in every column
select
	count(*) as total_rows,
    sum(case when employee_id is null then 1 else 0 end ) as missing_employee_id,
    sum(case when first_name is null then 1 else 0 end) as missing_first_name,
    sum(case when last_name is null then 1 else 0 end) as missing_last_name,
    SUM(CASE WHEN email IS NULL THEN 1 ELSE 0 END) AS missing_email,
    SUM(CASE WHEN hire_date IS NULL THEN 1 ELSE 0 END) AS missing_hire_date,
    SUM(CASE WHEN department_id IS NULL THEN 1 ELSE 0 END) AS missing_department_id,
    SUM(CASE WHEN salary IS NULL THEN 1 ELSE 0 END) AS missing_salary,
    SUM(CASE WHEN employment_status IS NULL THEN 1 ELSE 0 END) AS missing_status
    from employees;
    
##using or
SELECT *
FROM employees
WHERE employee_id IS NULL
   OR first_name IS NULL
   OR last_name IS NULL
   OR email IS NULL
   OR hire_date IS NULL
   OR department_id IS NULL
   OR salary IS NULL
   OR employment_status IS NULL;

### using coalesce for filling the data
select first_name,employee_id,coalesce(department_id,1) as filled_dept_id from employees where department_id is null;

select first_name,hire_date,coalesce(termination_date,current_date()) as filled_data from employees;


-- questions-- Question 1: Rank employees by salary within each department
select * from (
select e.first_name,e.salary,d.department_name,rank() over (partition by d.department_name order by e.salary desc) as dept_sal_ranking
from employees e inner join departments d on e.department_id = d.department_id) t where dept_sal_ranking<=1;

-- Question 2: Find salary difference between employees and department average
-- Is each employee paid above or below their department's average?
select e.first_name,d.department_name,
round(avg(e.salary) over (partition by d.department_name),2) as dept_avg_salary,
round(e.salary-avg(e.salary) over (partition by d.department_name),2) as salary_vs_Dept_avg,
case when e.salary > avg(e.salary) over (partition by d.department_id) then 'above avragee'
     when e.salary <avg(e.salary) over (partition by d.department_id) then 'below average'
     else 'average' end as performance_rating from employees e join departments d
on e.department_id=d.department_id where e.employment_status='active' order by department_name,dept_avg_salary;

/*
Q3. Calculate cumulative salary cost by hire date
Business Question

As employees joined the company, how did total salary commitment grow?
*/
SELECT CONCAT(first_name, ' ', last_name) AS employee_name, hire_date, salary,
 SUM(salary) OVER ( ORDER BY hire_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW ) AS running_total_salary,
 COUNT(*) OVER ( ORDER BY hire_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW ) AS cumulative_employee_count
 FROM employees WHERE employment_status = 'Active' ORDER BY hire_date;
 
 
 /*
 SECTION 2 — CTEs
Q4. Find departments whose average salary is above company average
Business Question

Which departments have higher-than-company-average salaries?
*/
WITH dept_avg AS ( SELECT department_id, AVG(salary) AS avg_dept_salary 
FROM employees WHERE employment_status = 'Active' GROUP BY department_id 
),
company_avg AS ( SELECT AVG(salary) AS avg_company_salary FROM employees WHERE employment_status = 'Active' )
 
SELECT d.department_name, ROUND(da.avg_dept_salary, 2) AS avg_dept_salary,
 ROUND(ca.avg_company_salary, 2) AS  avg_company_salary,
 ROUND( da.avg_dept_salary - ca.avg_company_salary, 2 ) AS salary_difference 
 FROM dept_avg AS da JOIN departments AS d ON da.department_id = d.department_id 
 CROSS JOIN company_avg AS ca WHERE da.avg_dept_salary > ca.avg_company_salary ORDER BY salary_difference DESC;
 
## or
SELECT 
    d.department_name,
    ROUND(AVG(e.salary), 2) AS avg_dept_salary,
    ROUND((SELECT AVG(salary) FROM employees WHERE employment_status = 'Active'), 2) AS avg_company_salary,
    ROUND(AVG(e.salary) - (SELECT AVG(salary) FROM employees WHERE employment_status = 'Active'), 2) AS salary_difference
FROM employees e
JOIN departments d ON e.department_id = d.department_id
WHERE e.employment_status = 'Active'
GROUP BY d.department_id, d.department_name
HAVING AVG(e.salary) > (SELECT AVG(salary) FROM employees WHERE employment_status = 'Active')
ORDER BY salary_difference DESC;

#####################################
# Q5. Top 3 highest-paid employees in each department
with ranked_employee as ( select e.first_name,e.department_id,e.salary,
row_number() over (partition by e.department_id order by e.salary desc ) as dept_rank
from employees as e where employment_status='Active' )

select d.department_name,d.department_id,ra.first_name,ra.salary,ra.dept_rank
 from departments d join ranked_employee ra on d.department_id=ra.department_id
 where dept_rank <=2 order by ra.salary;
      
      
/*
Q6. Employee tenure analysis
Business Question

How long have employees been with the company?
*/

WITH tenure_calc AS ( SELECT employee_id, department_id, CONCAT(first_name, ' ', last_name) AS employee_name, hire_date, 
TIMESTAMPDIFF( YEAR, hire_date, CURDATE() ) AS years_employed, DATEDIFF( CURDATE(), hire_date ) AS days_employed 
FROM employees WHERE employment_status = 'Active' ) 
SELECT d.department_name, tc.tenure_category, COUNT(*) AS employee_count, ROUND( AVG(tc.days_employed), 0 ) AS avg_days_employed 
FROM ( SELECT *, 
CASE WHEN years_employed < 1 THEN 'New (<1 year)' 
WHEN years_employed BETWEEN 1 AND 2 THEN 'Intermediate (1-2 years)' 
WHEN years_employed BETWEEN 3 AND 4 THEN 'Experienced (3-4 years)' 
ELSE 'Veteran (5+ years)' END AS tenure_category FROM tenure_calc )
 AS tc JOIN departments AS d ON tc.department_id = d.department_id
 GROUP BY d.department_name, tc.tenure_category 
 ORDER BY d.department_name, tc.tenure_category;

           
/*
Q7. Employees earning above their department average
Business Question

Which employees earn more than the average salary of their department?
*/

with dept_avg as (
select department_id,avg(salary) as dept_avg_salary
from employees where employment_status='Active' group by department_id
)
SELECT CONCAT(e.first_name, ' ', e.last_name) AS employee_name, d.department_name,
 e.salary, ROUND(da.dept_avg_salary, 2) AS dept_avg, ROUND( e.salary - da.dept_avg_salary, 2 ) AS difference
 from employees e join departments d on e.department_id=d.department_id
 join dept_avg da on da.department_id=e.department_id
 where e.employment_status='Active' and e.salary >da.dept_avg_salary;

########################
/*
Q8. Departments where budget exceeds salary cost
Business Question

Which departments have remaining budget after paying employee salaries?
*/

WITH dept_salary AS ( SELECT department_id, SUM(salary) AS total_salary_cost FROM employees
WHERE employment_status = 'Active' GROUP BY department_id ) 

select d.department_name,d.budget,coalesce(ds.total_salary_cost,0) as total_salary_cost,
d.budget-coalesce(ds.total_salary_cost,0) as budget_Surplus
from departments d left join dept_salary ds on ds.department_id=d.department_id 
where d.budget> coalesce(ds.total_salary_cost,0);
/*
Why LEFT JOIN?A department might have: No active employees but still have a budget.
We don't want to lose that department.
*/

# What was the department's average salary among employees hired before or on the employee's hire date?
SELECT CONCAT(e.first_name, ' ', e.last_name) AS employee_name, e.hire_date,
 d.department_name, e.salary, ROUND( ( SELECT AVG(e2.salary) FROM employees 
AS e2 WHERE e2.department_id = e.department_id AND e2.hire_date <= e.hire_date AND e2.employment_status = 'Active' ), 2 )
 AS avg_department_salary_at_hire FROM employees
 AS e JOIN departments AS d ON e.department_id = d.department_id
 WHERE e.employment_status = 'Active' ORDER BY e.hire_date DESC;
 

## use lag to find the previous salary date
SELECT 
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    d.department_name,
    e.hire_date,
    e.salary AS current_hire_salary,
    LAG(e.salary) OVER (
        PARTITION BY e.department_id 
        ORDER BY e.hire_date
    ) AS previous_employee_salary
FROM employees AS e
JOIN departments AS d ON e.department_id = d.department_id
WHERE e.employment_status = 'Active'
ORDER BY e.hire_date DESC;


select e.first_name,e.hire_date,d.department_name,e.salary as current_hire_salary,
lag(e.salary) over (partition by e.department_id order by e.hire_date ) as previous_hire_salary
from employees e join departments d on e.department_id=d.department_id where e.employment_status='Active'
order by e.hire_date desc;


/* Use LAG() when looking backward (e.g., yesterday, previous order, last month).

Use LEAD() when looking forward (e.g., tomorrow, next order, next month).*/

SELECT d.department_name, COUNT(e.employee_id) AS total_employees, ROUND(AVG(e.salary), 2) AS avg_salary, MIN(e.salary) AS min_salary,
 MAX(e.salary) AS max_salary, ROUND( AVG( TIMESTAMPDIFF( YEAR, e.hire_date, CURDATE() ) ), 1 ) AS avg_years_employed, 
 CASE WHEN AVG(e.salary) >= 100000 THEN 'Premium Salary Department' 
 WHEN AVG(e.salary) >= 75000 THEN 'Standard Salary Department' 
 ELSE 'Cost Efficient Department' END AS department_salary_tier, 
 CASE WHEN COUNT(e.employee_id) >= 5 THEN 'Large Team'
 WHEN COUNT(e.employee_id) >= 3 THEN 'Medium Team' ELSE 'Small Team'
 END AS team_size_category 
 FROM employees AS e JOIN departments AS d ON e.department_id = d.department_id 
WHERE e.employment_status = 'Active' GROUP BY d.department_id, d.department_name ORDER BY avg_salary DESC;


/* Q14. Salary quartiles and percentile ranking    */

select d.department_name,e.first_name,e.salary,ntile(4) over (partition by e.department_id order by e.salary desc ) as salary_quarter,
round(percent_rank() over( partition by e.department_id order by e.salary desc),2) as percentile_rank
 FROM employees AS e JOIN departments AS d ON e.department_id = d.department_id
 WHERE e.employment_status = 'Active' ORDER BY d.department_name, e.salary DESC;

SELECT d.department_name, CONCAT( e.first_name, ' ', e.last_name ) AS employee_name, e.salary,
 NTILE(4) OVER ( PARTITION BY e.department_id ORDER BY e.salary DESC ) AS salary_quartile, 
 ROUND( PERCENT_RANK() OVER ( PARTITION BY e.department_id ORDER BY e.salary ), 3 ) AS percentile_rank,
 CASE WHEN NTILE(4) OVER ( PARTITION BY e.department_id ORDER BY e.salary DESC ) = 1 THEN 'Top 25%'
 WHEN NTILE(4) OVER ( PARTITION BY e.department_id ORDER BY e.salary DESC ) = 2 THEN 'Upper Middle' 
 WHEN NTILE(4) OVER ( PARTITION BY e.department_id ORDER BY e.salary DESC ) = 3 THEN 'Lower Middle' ELSE 'Bottom 25%' END AS quartile_label
 FROM employees AS e JOIN departments AS d ON e.department_id = d.department_id
 WHERE e.employment_status = 'Active' ORDER BY d.department_name, e.salary DESC;

#####
SELECT CONCAT( e.first_name, ' ', e.last_name ) AS employee_name, e.email, e.hire_date, e.salary, d.department_name, 
CONCAT( l.city, ', ', l.state, ', ', l.country ) AS location, l.country 
FROM employees AS e JOIN departments AS d ON e.department_id = d.department_id 
JOIN locations AS l ON d.location_id = l.location_id 
WHERE e.employment_status = 'Active' ORDER BY d.department_name, e.last_name;



#### Department salary analysis by Location
with dept_info as(
SELECT d.department_id, d.budget, d.location_id, COUNT(e.employee_id) AS employee_count,
 AVG(e.salary) AS avg_salary FROM departments AS d JOIN employees AS e ON d.department_id = e.department_id 
 WHERE e.employment_status = 'Active' GROUP BY d.department_id, d.budget, d.location_id )
 
select l.city,l.state,count(da.department_id) as dept_count,sum(da.employee_count) as Emp_count,
sum(da.avg_salary*da.employee_count)/nullif((sum(da.employee_count)),0) as location_avg_salary,Round(sum(da.budget),2) as total_budget,
ROUND( SUM(da.budget) / NULLIF(SUM(da.employee_count), 0), 2 ) AS budget_per_employee
from locations l join dept_info da on l.location_id=da.location_id
group by l.location_id,l.city,l.state
 
 
 ###
WITH dept_metrics AS (
SELECT d.department_id,d.budget,d.location_id,COUNT(e.employee_id) AS employee_count,
AVG(e.salary) AS avg_salary FROM departments AS d JOIN employees AS e
oN d.department_id = e.department_id
WHERE e.employment_status = 'Active'
GROUP BY d.department_id,d.budget,d.location_id)

SELECT l.city,l.state,COUNT(dm.department_id) AS num_departments,SUM(dm.employee_count) AS total_employees,
ROUND(SUM(dm.avg_salary * dm.employee_count)/ NULLIF(SUM(dm.employee_count), 0),2) AS avg_salary,
ROUND(SUM(dm.budget),2) AS total_budget,
ROUND(SUM(dm.budget)/ NULLIF(SUM(dm.employee_count), 0),2) AS budget_per_employee
FROM locations AS l
JOIN dept_metrics AS dm ON l.location_id = dm.location_id
GROUP BY l.location_id,l.city,l.state
ORDER BY avg_salary DESC;


#################### Salary distribution by job, department, and location
with salary_summary as ( select j.job_title,d.department_id,d.department_name,l.city,count(*) as employee_count,
min(e.salary) as min_salary,avg(e.salary) as avg_salary,max(e.salary) as max_salary,stddev(e.salary) as salary_stdv
from employees e join jobs j on e.job_id=j.job_id 
join departments d on e.department_id=d.department_id
join locations l on l.location_id=d.location_id where e.employment_status='Active'
group by j.job_title,d.department_id,d.department_name,l.city  having count(*) >=2 ),

salary_comparison as ( select *, lag(avg_salary) over (partition by job_title order by department_name) as previous_dept_salary
from salary_summary)

select job_title,department_name,city,employee_count,min_salary,max_salary,
round(avg_salary-previous_dept_salary,2) as Difference_from_prev_dept from salary_comparison;


#### Compare employees against department and company benchmarks
with company_data as ( select avg(salary) as company_avg_salary,max(salary) as company_max_salary from employees where
employment_status='Active' ),

ranked_employees as ( select e.employee_id,e.department_id,e.job_id,e.first_name,e.salary,
avg(salary) over ( partition by e.department_id ) as department_avg,
rank() over (partition by e.department_id order by e.salary desc) as department_ranking,
ntile(100) over (order by e.salary desc ) as salary_percentile_group from  employees as e where e.employment_status='Active')
                                                                                         
select re.first_name,j.job_title,d.department_name,re.salary,re.department_avg,re.department_ranking,cd.company_avg_salary,cd.company_max_salary
,re.salary-re.department_avg as differ_dept_avg,re.salary-cd.company_avg_salary as company_salary_differ,
case 
  when re.salary_percentile_group<=10 then 'Top 10'
  when re.salary_percentile_group<=25 then 'Top 25'
  when re.salary_percentile_group>=75 then 'Bottom 25'
  else 'Middle 50%' end as salary_percentile
  from ranked_employees re join  departments d on re.department_id=d.department_id
  join jobs j on re.job_id=j.job_id
  cross join company_data cd order by d.department_name,re.salary desc;
  
  


 

#################
WITH company_metrics AS ( SELECT AVG(salary) AS company_avg, MAX(salary) AS company_max 
FROM employees WHERE employment_status = 'Active' ),

ranked_employees AS ( SELECT e.employee_id, e.department_id, e.job_id, CONCAT( e.first_name, ' ', e.last_name ) AS employee_name,
e.salary, AVG(e.salary) OVER ( PARTITION BY e.department_id ) AS dept_avg,
RANK() OVER ( PARTITION BY e.department_id ORDER BY e.salary DESC ) AS dept_rank,
NTILE(100) OVER ( ORDER BY e.salary DESC ) AS salary_percentile_group 
FROM employees AS e WHERE e.employment_status = 'Active' )

SELECT re.employee_name, j.job_title, d.department_name, re.salary, ROUND(re.dept_avg, 2) AS dept_avg, re.dept_rank,
ROUND(cm.company_avg, 2) AS company_avg, ROUND(cm.company_max, 2) AS company_max, ROUND( re.salary - re.dept_avg, 2 ) AS diff_from_dept_avg,
 ROUND( re.salary - cm.company_avg, 2 ) AS diff_from_company_avg, 
 CASE WHEN re.salary_percentile_group <= 10 THEN 'Top 10%' WHEN re.salary_percentile_group <= 25 THEN 'Top 25%' 
 WHEN re.salary_percentile_group >= 75 THEN 'Bottom 25%' ELSE 'Middle 50%' END AS salary_percentile_tier 
 FROM ranked_employees AS re JOIN departments AS d ON re.department_id = d.department_id
 JOIN jobs AS j ON re.job_id = j.job_id
 CROSS JOIN company_metrics AS cm ORDER BY d.department_name, re.salary DESC;


#######3 using the lag and lead
/* LAG(salary, 1): Looks backward 1 row to fetch the salary of the colleague hired 
immediately before the current employee. For the very first employee hired in a department, this returns NULL.

LEAD(salary, 1): Looks forward 1 row to fetch the salary of the colleague hired immediately
 after. For the most recently hired employee in a department, this returns NULL.*/
SELECT department_id,employee_id,CONCAT(first_name, ' ', last_name) AS employee_name,hire_date,salary,
    -- Get the salary of the employee hired immediately BEFORE
    LAG(salary, 1) OVER (PARTITION BY department_id ORDER BY hire_date) AS previous_hire_salary,
    -- Get the salary of the employee hired immediately AFTER
    LEAD(salary, 1) OVER (PARTITION BY department_id ORDER BY hire_date) AS next_hire_salary,
    -- Calculate salary change compared to the previous hire
    salary - LAG(salary, 1) OVER (PARTITION BY department_id ORDER BY hire_date) AS diff_from_previous
FROM employees WHERE employment_status = 'Active'ORDER BY department_id, hire_date;
   
   









