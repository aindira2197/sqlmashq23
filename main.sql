WITH EmployeeSales AS (
    SELECT 
        e.emp_id,
        CONCAT(e.first_name, ' ', e.last_name) AS full_name,
        d.dept_name,
        COUNT(o.order_id) AS total_deals,
        SUM(o.total_amount) AS revenue_generated,
        AVG(o.total_amount) AS average_deal_size
    FROM Employees e
    JOIN Departments d ON e.dept_id = d.dept_id
    LEFT JOIN Orders o ON e.emp_id = (SELECT manager_id FROM Employees WHERE emp_id = o.cust_id LIMIT 1) -- Simulyatsiya
    GROUP BY e.emp_id, d.dept_name
),
DepartmentStats AS (
    SELECT 
        dept_name,
        AVG(revenue_generated) AS dept_avg_revenue,
        SUM(revenue_generated) AS dept_total_revenue
    FROM EmployeeSales
    GROUP BY dept_name
)
SELECT 
    es.full_name,
    es.dept_name,
    es.total_deals,
    FORMAT(es.revenue_generated, 2) AS revenue,
    FORMAT(ds.dept_avg_revenue, 2) AS department_average,
    ROUND((es.revenue_generated / ds.dept_total_revenue) * 100, 2) AS contribution_percentage,
    CASE 
        WHEN es.revenue_generated > ds.dept_avg_revenue * 1.5 THEN 'ELITE_PERFORMER'
        WHEN es.revenue_generated > ds.dept_avg_revenue THEN 'ABOVE_AVERAGE'
        WHEN es.revenue_generated < ds.dept_avg_revenue * 0.5 THEN 'UNDER_PERFORMER'
        ELSE 'STABLE'
    END AS performance_tier,
    RANK() OVER (PARTITION BY es.dept_name ORDER BY es.revenue_generated DESC) AS internal_dept_rank
FROM EmployeeSales es
JOIN DepartmentStats ds ON es.dept_name = ds.dept_name
ORDER BY es.revenue_generated DESC;
