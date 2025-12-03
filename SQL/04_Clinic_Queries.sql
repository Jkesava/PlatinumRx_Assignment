-- Q1: Revenue from each sales channel in a given year (e.g. 2021)
SELECT
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;

-- Q2: Top 10 most valuable customers for a given year
SELECT
    cs.uid,
    c.name,
    SUM(cs.amount) AS total_spent
FROM clinic_sales cs
JOIN customer c ON cs.uid = c.uid
WHERE YEAR(cs.datetime) = 2021
GROUP BY cs.uid, c.name
ORDER BY total_spent DESC
LIMIT 10;

-- Q3: Month-wise revenue, expense, profit, status for a given year
WITH revenue_month AS (
    SELECT
        DATE_FORMAT(datetime, '%Y-%m-01') AS month_start,
        SUM(amount) AS total_revenue
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021
    GROUP BY DATE_FORMAT(datetime, '%Y-%m-01')
),
expense_month AS (
    SELECT
        DATE_FORMAT(datetime, '%Y-%m-01') AS month_start,
        SUM(amount) AS total_expense
    FROM expenses
    WHERE YEAR(datetime) = 2021
    GROUP BY DATE_FORMAT(datetime, '%Y-%m-01')
)
SELECT
    COALESCE(r.month_start, e.month_start) AS month_start,
    COALESCE(r.total_revenue, 0) AS total_revenue,
    COALESCE(e.total_expense, 0) AS total_expense,
    COALESCE(r.total_revenue, 0) - COALESCE(e.total_expense, 0) AS profit,
    CASE
        WHEN COALESCE(r.total_revenue, 0) - COALESCE(e.total_expense, 0) > 0
        THEN 'profitable'
        ELSE 'not-profitable'
    END AS status
FROM revenue_month r
FULL JOIN expense_month e
  ON r.month_start = e.month_start
ORDER BY month_start;

-- Q4: For each city, most profitable clinic for a given month (e.g. 2021-09)
WITH revenue_clinic AS (
    SELECT
        c.city,
        cs.cid,
        SUM(cs.amount) AS revenue
    FROM clinic_sales cs
    JOIN clinics c ON cs.cid = c.cid
    WHERE DATE_FORMAT(cs.datetime, '%Y-%m') = '2021-09'
    GROUP BY c.city, cs.cid
),
expense_clinic AS (
    SELECT
        c.city,
        e.cid,
        SUM(e.amount) AS expense
    FROM expenses e
    JOIN clinics c ON e.cid = c.cid
    WHERE DATE_FORMAT(e.datetime, '%Y-%m') = '2021-09'
    GROUP BY c.city, e.cid
),
profit_clinic AS (
    SELECT
        COALESCE(r.city, e.city) AS city,
        COALESCE(r.cid,  e.cid)  AS cid,
        COALESCE(r.revenue, 0)  AS revenue,
        COALESCE(e.expense, 0)  AS expense,
        COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit
    FROM revenue_clinic r
    FULL JOIN expense_clinic e
      ON r.city = e.city AND r.cid = e.cid
),
ranked AS (
    SELECT
        city,
        cid,
        profit,
        RANK() OVER (PARTITION BY city ORDER BY profit DESC) AS rnk
    FROM profit_clinic
)
SELECT city, cid, profit
FROM ranked
WHERE rnk = 1;

-- Q5: For each state, second least profitable clinic for a given month (e.g. 2021-09)
WITH revenue_state AS (
    SELECT
        c.state,
        cs.cid,
        SUM(cs.amount) AS revenue
    FROM clinic_sales cs
    JOIN clinics c ON cs.cid = c.cid
    WHERE DATE_FORMAT(cs.datetime, '%Y-%m') = '2021-09'
    GROUP BY c.state, cs.cid
),
expense_state AS (
    SELECT
        c.state,
        e.cid,
        SUM(e.amount) AS expense
    FROM expenses e
    JOIN clinics c ON e.cid = c.cid
    WHERE DATE_FORMAT(e.datetime, '%Y-%m') = '2021-09'
    GROUP BY c.state, e.cid
),
profit_state AS (
    SELECT
        COALESCE(r.state, e.state) AS state,
        COALESCE(r.cid,   e.cid)   AS cid,
        COALESCE(r.revenue, 0)     AS revenue,
        COALESCE(e.expense, 0)     AS expense,
        COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit
    FROM revenue_state r
    FULL JOIN expense_state e
      ON r.state = e.state AND r.cid = e.cid
),
ranked AS (
    SELECT
        state,
        cid,
        profit,
        DENSE_RANK() OVER (PARTITION BY state ORDER BY profit ASC) AS rnk
    FROM profit_state
)
SELECT state, cid, profit
FROM ranked
WHERE rnk = 2;

