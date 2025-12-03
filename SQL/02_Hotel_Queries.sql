-- Q1: For every user, get user_id and last booked room_no
SELECT
    u.user_id,
    b.room_no AS last_room_no
FROM users u
JOIN bookings b
  ON b.user_id = u.user_id
WHERE b.booking_date = (
    SELECT MAX(b2.booking_date)
    FROM bookings b2
    WHERE b2.user_id = u.user_id
);

-- Q2: booking_id and total billing amount of every booking created in Nov 2021
SELECT
    b.booking_id,
    SUM(bc.item_quantity * i.item_rate) AS total_amount
FROM bookings b
JOIN booking_commercials bc ON b.booking_id = bc.booking_id
JOIN items i               ON bc.item_id    = i.item_id
WHERE b.booking_date >= '2021-11-01'
  AND b.booking_date <  '2021-12-01'
GROUP BY b.booking_id;

-- Q3: bill_id and bill amount of bills in Oct 2021 having amount > 1000
SELECT
    bc.bill_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
JOIN bookings b ON bc.booking_id = b.booking_id
WHERE bc.bill_date >= '2021-10-01'
  AND bc.bill_date <  '2021-11-01'
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000;

-- Q4: most and least ordered item of each month of 2021
WITH item_month AS (
    SELECT
        DATE_FORMAT(b.booking_date, '%Y-%m-01') AS month_start,
        i.item_name,
        SUM(bc.item_quantity) AS total_qty
    FROM bookings b
    JOIN booking_commercials bc ON b.booking_id = bc.booking_id
    JOIN items i               ON bc.item_id    = i.item_id
    WHERE YEAR(b.booking_date) = 2021
    GROUP BY DATE_FORMAT(b.booking_date, '%Y-%m-01'), i.item_name
),
ranked AS (
    SELECT
        month_start,
        item_name,
        total_qty,
        RANK() OVER (PARTITION BY month_start ORDER BY total_qty DESC) AS rnk_desc,
        RANK() OVER (PARTITION BY month_start ORDER BY total_qty ASC)  AS rnk_asc
    FROM item_month
)
SELECT
    month_start,
    item_name,
    total_qty,
    CASE
        WHEN rnk_desc = 1 THEN 'Most Ordered'
        WHEN rnk_asc  = 1 THEN 'Least Ordered'
    END AS flag
FROM ranked
WHERE rnk_desc = 1 OR rnk_asc = 1
ORDER BY month_start, flag DESC;

-- Q5: customers with second highest bill value of each month of 2021
WITH bill_per_booking AS (
    SELECT
        bc.bill_id,
        b.booking_id,
        b.user_id,
        DATE_FORMAT(bc.bill_date, '%Y-%m-01') AS month_start,
        SUM(bc.item_quantity * i.item_rate) AS bill_amount
    FROM booking_commercials bc
    JOIN bookings b ON bc.booking_id = b.booking_id
    JOIN items i    ON bc.item_id    = i.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY bc.bill_id, b.booking_id, b.user_id, DATE_FORMAT(bc.bill_date, '%Y-%m-01')
),
ranked AS (
    SELECT
        month_start,
        bill_id,
        booking_id,
        user_id,
        bill_amount,
        DENSE_RANK() OVER (
            PARTITION BY month_start
            ORDER BY bill_amount DESC
        ) AS rnk
    FROM bill_per_booking
)
SELECT
    month_start,
    bill_id,
    booking_id,
    user_id,
    bill_amount
FROM ranked
WHERE rnk = 2
ORDER BY month_start, bill_amount DESC;

