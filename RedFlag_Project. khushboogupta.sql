USE redflag;
SELECT count(*) from transactions;
DESCRIBE transactions;

-- ===================================================================== 
-- RedFlag — Fraud Detection 
-- Submission -- Student: <KHUSHBOO GUPTA>  |  Batch: DA-DS-1 
-- =====================================================================

-------------
# TIER 1
-------------
-- ===================================================================== 
# PATTERN 1 : VELOCITY FRAUD
# LOOKING FOR:
--  A legitimate user makes 3-8 transactions per day on their busiest days.
--  A fraudster running an automated script can make 30+ in a single day.
--  Anyone hitting that count is either a bot, an account takeover, or a merchant running a churning scheme.
# EXPECTED SUSPECTS: About 45-55 user-days flagged.
-- ===================================================================== 

SELECT
user_id,
DATE(txn_time) AS txn_date,
COUNT(*) AS txn_count
FROM transactions
GROUP BY
user_id,
DATE(txn_time)
HAVING COUNT(*) >= 30
ORDER BY
txn_count DESC,
user_id,
txn_date;

# EXPLORATION
-- identifies users with unusually high transaction

# RESULT
-- 50 user days were flagged
-- range of 45-55 user days were expected and were flagged

# SUSPICIOUS EXAMPLES
-- user 14556 made 60 transaction count on 2024-05-28
-- user 14569 made 60 transaction count on 2024-04-03
-- user 14559 made 59 transaction count on 2024-06-04

-- ===================================================================== 
# PATTERN - 2 : ROUND AMOUNT CLUSTERING
# LOOKING FOR:
-- Money launderers prefer round-number amounts (₹100, ₹500, ₹1,000, ₹5,000, ₹10,000).
-- Real e-commerce and food-delivery transactions rarely produce clean round numbers because prices 
-- include taxes, delivery fees, and discounts.
--  A user with 15+ exactly-round transactions is showing 
-- A user with 15+ exactly-round transactions is showing 
-- A user with 15+ round transactions is showing money- laundering
# SUSPECTS: exactly 25 users
-- ===================================================================== 

SELECT
user_id,
count(*) AS round_txn_count 
FROM TRANSACTIONS
WHERE amount IN (100, 200, 500, 1000, 2000, 5000, 10000)
GROUP BY
user_id
HAVING COUNT(*) >= 15
ORDER BY
round_txn_count DESC,
user_id;

# EXPLORATION
-- looks for people who keep buying things that cost round numbers. This is not what we usually see when
-- people are really buying things because the total cost of things we buy often has extra things, like tax or
-- delivery charges or discounts.

# RESULT
-- 25 users were flagged for doing transactions with round amounts.
-- These users made a lot of payments that were easy to spot.
-- The users who seemed suspicious made many payments that were exact round amounts.
-- This suggests they might be laundering money. The transactions, from these users looked fake because they were always numbers.

-- ===================================================================== 
# PATTERN - 3 : CARD TESTING
# LOOKING FOR:
-- Fraudsters often test stolen credit card details by making
-- really small buys (less than ₹10) to see if the credit card details they stole work.
-- If the buy goes through the credit card is seen as working and
-- the fraudster may use it later to make purchases, with the stolen credit card detailS.
# SUSPECTS: Exactly 20 user-days (all seeded).
-- ===================================================================== 

SELECT
user_id,
DATE(txn_time) AS txn_date,
COUNT(*) AS small_txn_count
FROM transactions
WHERE amount < 10
GROUP BY
user_id,
DATE(txn_time)
HAVING COUNT(*) >= 30
ORDER BY
small_txn_count DESC,
user_id,
txn_date;

# findings
-- This query finds users who do a lot of transactions under ₹10 in one day. Such behaviour is a sign of card-testing fraud.
-- Card-testing fraud happens when stolen card details are checked before being used for bigger fake purchases.
-- These users are likely testing cards to see if they work. The query spots users with transaction patterns.
-- It looks for transactions under ₹10, in a single day. This kind of behaviour indicates card-testing activity.
-- stolen cards are often tested with purchases. The goal is to verify if the card details are valid.

# RESULT
-- found out that 20 user-days were flagged that is the number of suspects in the project brief. 

# SUSPICIOUS EXAMPLES
-- User 14556 on 2024-05-28 performed 60 transactions below ₹10.
-- User 14569 on 2024-04-03 performed 60 transactions below ₹10.
-- User 14559 on 2024-06-04 performed 59 transactions below ₹10.

-- ===================================================================== 
# PATTERN 4 - FAILED - THEN - SUCCEEDED
# LOOKING FOR:
-- Fraudsters often test stolen card details by repeatedly
-- to make purchases over and again until they are able to complete one
-- multiple failed transactions followed by SUCCESS
--  They use the card details for all of these transactions, 
-- which is why we see the failed and successful transactions for the same amount one,
# SUSPECTS: exactly 25 users (all seeded)
-- ===================================================================== 

SELECT
f.user_id,
COUNT(*) AS failed_success_pairs
FROM transactions AS f
WHERE f.status = 'FAILED'
AND EXISTS
(
    SELECT 1
    FROM transactions AS s
    WHERE s.user_id = f.user_id
      AND s.status = 'SUCCESS'
      AND s.amount = f.amount
      AND s.txn_time > f.txn_time
      AND s.txn_time <= f.txn_time + INTERVAL 2 MINUTE
)
GROUP BY
    f.user_id
HAVING
    COUNT(*) >= 20
ORDER BY
    failed_success_pairs DESC,
    f.user_id;
    
# FINDINGS
-- This query finds people who do lots of transactions and then suddenly do 
-- SUCCESS transactions for the same amount all within two minutes. 
--  it is usually because of fraudsters trying to test stolen credit card information. 
-- They keep trying and trying until they find a combination that works.
-- all of this happens within 2 mins

# RESULT
-- found out that 25 user-days were flagged that is the number of suspects in the project brief. 

# SUSPICIOUS EXAMPLES
-- User 14595 generated 35 failed-success pairs.
-- User 14593 generated 34 failed-success pairs.
-- User 14576 generated 33 failed-success pairs

-- ===================================================================== 
# PATTERN 5 - ODD - HOUR CONCENTRATION
# LOOKING FOR:
-- Genuine users do transactions mostly
-- between 8:00 AM and 11:00 PM.
-- Scammers on the hand often use automated scripts in early
-- morning hours (2:00 AM, to 4:59 AM).
-- This time window is often a sign of activity.
# SUSPECTS: exactly 20 users (all seeded
-- ===================================================================== 

SELECT
user_id,
COUNT(*) AS total_transactions,
SUM(
CASE
WHEN HOUR(txn_time) BETWEEN 2 AND 4 THEN 1
ELSE 0
END
) AS odd_hour_transactions,
ROUND(
SUM(
CASE
WHEN HOUR(txn_time) BETWEEN 2 AND 4 THEN 1
ELSE 0
END
) * 100.0 / COUNT(*),
2
) AS odd_hour_percentage
FROM transactions
GROUP BY
user_id
HAVING
COUNT(*) >= 30
AND
SUM(
CASE
WHEN HOUR(txn_time) BETWEEN 2 AND 4 THEN 1
ELSE 0
END
) * 1.0 / COUNT(*) >= 0.80
ORDER BY
odd_hour_percentage DESC,
total_transactions DESC,
user_id;
    
# EXPLORATION
-- This is a query that finds people who do most of their transactions in the morning between 2 AM and 4:59 AM
-- It is not normal for real customers to be doing transactions at this time. Itis often done by automated fraud scripts 
-- that are running in parts of the world. These fraud scripts can operate at any time.
-- fraudsters like to do transactions when it is early morning in our time zone. 
-- The transaction activity of these users is highly concentrated, during this time.

# RESULT
-- found out that 20 user-days were flagged that is the number of suspects in the project brief.

# SUSPICIOUS 
--  User 14606 completed 49 out of 52 transactions (94.23%) during odd hours.
-- User 14609 completed 45 out of 48 transactions (93.75%) during odd hours.
-- User 14608 completed 58 out of 63 transactions (92.06%) during odd hours.

		-------------
		# TIER 2
		-------------
-- ===================================================================== 
# PATTERN 6 - MULE ACCOUNTS
# LOOKING FOR:
-- It goes into Mule accounts through credit transactions.
-- The people who do this then use debit transactions to move the money out of the Mule accounts fast.
-- The amount of money that goes out is usually a part of the money that came in.
-- This all happens soon after the money is put into the Mule accounts.
-- Mule accounts are used to get the stolen money. Then it is moved out of the Mule accounts using debit transactions.
# SUSPECTS: EXACTLY 30 users
-- ===================================================================== 

SELECT
c.user_id,
COUNT(*) AS mule_pairs
FROM transactions AS c
WHERE c.txn_type = 'CREDIT'
AND EXISTS
(
SELECT 1
FROM transactions AS d
WHERE d.user_id = c.user_id
AND d.txn_type = 'DEBIT'
AND d.txn_time > c.txn_time
AND d.txn_time <= c.txn_time + INTERVAL 30 MINUTE
AND d.amount >= c.amount * 0.70
)
GROUP BY
c.user_id
HAVING COUNT(*) >= 5
ORDER BY
mule_pairs DESC,
c.user_id;

# EXPLORATION / FINDINGS
-- This query identifies potential mule accounts by detecting
-- look for accounts that might be used for money laundering.
-- These are accounts where CREDIT transactions happen,
-- Then DEBIT transactions, from the same user follow quickly.
-- This kind of behaviour indicates that the incoming money
-- is transferred out fast which is typical of money-mule activity.

# RESULT
-- 30 users were flagged, exactly matching the suspect count in the project brief.

# SUSPICIOUS EXAMPLES
-- User 14630 generated 15 CREDIT-DEBIT pairs.
-- User 14637 generated 15 CREDIT-DEBIT pairs.
-- User 14640 generated 15 CREDIT-DEBIT pairs.

-- ===================================================================== 
# PATTERN 7 - REFUND ABUSE
# LOOKING FOR:
-- Real customers sometimes ask for refunds. Not often.
-- The refund rate is usually very low.
-- People who try to scam us using chargeback schemes or
-- finding loopholes in our refund policy tend to ask for
-- refunds a lot often than genuine customers do.
-- They have a higher rate of refund requests.
# SUSPECTS: Approximately 24-25 users.
-- ===================================================================== 

SELECT
user_id,
COUNT(*) AS total_transactions,
SUM(
CASE
WHEN txn_type = 'REFUND' THEN 1
ELSE 0
END
) AS refund_transactions,
ROUND(
SUM(
CASE
WHEN txn_type = 'REFUND' THEN 1
ELSE 0
END
) * 100.0 / COUNT(*),
2
) AS refund_percentage
FROM transactions
GROUP BY
user_id
HAVING
COUNT(*) >= 20
AND
SUM(
CASE
WHEN txn_type = 'REFUND' THEN 1
ELSE 0
END
) * 1.0 / COUNT(*) > 0.40
ORDER BY
refund_percentage DESC,
refund_transactions DESC,
user_id;

-- EXPLORATION 
-- This query identifies users with an unusually high
-- proportion of REFUND transactions. Genuine customers
-- occasionally request refunds, but consistently high refund
-- percentages are uncommon and may indicate chargeback fraud
-- or abuse of merchant refund policies.

# RESULT
-- 24 users were flagged, which matches the project brief of approximately 24-25 suspects.

# SUSPICIOUS USERS
-- User 14662 with a refund rate of 64.10%.
-- User 14670 with a refund rate of 64.00%.
-- User 14665 with a refund rate of 63.89%.

-- ===========================================================================================================
# PATTERN 8 - MERCHANT COLLUSION
# LOOKING FOR:
--  look at merchants we see that they get payments from a lot of different people.
-- few people are paying for most of what the merchant is selling that is a problem.
-- some people are working together to cheat the system or that the merchant is involved in money laundering.
-- This is something that happens when the merchant gets most of their money from a few customers, 
-- which is not what we expect from genuine merchants.
# SUSPECTS: Exactly 15 merchants (Merchant IDs 1-15)
-- ============================================================================================================

WITH merchant_user_volume AS
(
SELECT
merchant_id,
user_id,
SUM(amount) AS user_volume
FROM transactions
GROUP BY
merchant_id,
user_id
),
ranked_users AS
(
SELECT
merchant_id,
user_id,
user_volume,
ROW_NUMBER() OVER
(
PARTITION BY merchant_id
ORDER BY user_volume DESC
) AS user_rank
FROM merchant_user_volume
),
merchant_totals AS
(
SELECT
merchant_id,
SUM(amount) AS merchant_volume
FROM transactions
GROUP BY merchant_id
)
SELECT
r.merchant_id,
m.merchant_volume,
SUM(r.user_volume) AS top5_volume,
ROUND(
SUM(r.user_volume) * 100.0 / m.merchant_volume,
2
) AS top5_percentage
FROM ranked_users r
JOIN merchant_totals m
ON r.merchant_id = m.merchant_id
WHERE r.user_rank <= 5
GROUP BY
r.merchant_id,
m.merchant_volume
HAVING
SUM(r.user_volume) * 1.0 / m.merchant_volume > 0.60
ORDER BY
top5_percentage DESC,
r.merchant_id;

# EXPLORATION / FINDINGS
-- This query identifies merchants whose transaction volume
-- is heavily concentrated among their top five customers.
-- Genuine merchants usually receive payments from a wide
-- customer base, whereas colluding merchants often depend
-- on a small group of users to generate most of their
-- transaction value.

# RESULT 
-- 15 merchants were flagged, exactly matching the expected
-- project result. The flagged merchants correspond to the
-- seeded colluding merchant IDs (1-15).

# SUSPICIOUS 
-- Merchant 12 with 99.91% of transaction volume generated by its top five users.
-- Merchant 8 with 99.87% of transaction volume generated by its top five users.
-- Merchant 13 with 99.85% of transaction volume generated by its top five users.

-- ================================================================================
# PATTERN 9 - JUST - UNDER THRESHOLD (STRUCTURING)
# LOOKING FOR:
-- Financial rules need checks for transactions of ₹10,000 or above. 
-- Scammers often try to avoid these checks by making lots of transactions
-- of ₹9,999. This trick is called structuring or smurfing.
# SUSPECTS: Exactly 20 users.
-- =========================================================

SELECT
user_id,
COUNT(*) AS threshold_transactions
FROM
transactions
WHERE
amount = 9999.00
GROUP BY
user_id
HAVING
COUNT(*) >= 10
ORDER BY
threshold_transactions DESC,
user_id;

-- =========================================================
# EXPLORATION / FINDINGS :
-- found some users doing lots of transactions for ₹9,999.00. This kind of behaviour is like structuring or smurfing.
-- It is when transactions are kept below ₹10,000 to avoid extra checks.
-- These users are doing lots of ₹9,999.00 transactions on purpose.
-- They do not want to go over the ₹10,000 limit and get attention from regulators.
-- Such behaviour, with ₹9,999.00 transactions is suspicious.
-- Users are trying to avoid being noticed by keeping transactions under ₹10,000.
-- These ₹9,999.00 transactions are examples of structuring.

# RESULT :
-- 20 users were flagged, exactly matching the expected project result.

# SUSPICIOUS :
-- User 14680 with 25 transactions of ₹9,999.00.
-- User 14690 with 25 transactions of ₹9,999.00.
-- User 14693 with 22 transactions of ₹9,999.00.

-- ==========================================================================
# PATTERN 10 - DORMENT - THEN - ACTIVE
# LOOKING FOR :
-- A user who was not active for 90 days or more between two
-- transactions then suddenly made transactions. 15 Or more.
-- This could mean someone took over the account.
-- The takeover might be, by a fraudster who found an account.
# SUSPECTS : 25-27 (25 seeded + occasional noise).
-- ==========================================================================

WITH user_transactions AS (
SELECT
user_id,
txn_time,
LAG(txn_time) OVER (
PARTITION BY user_id
ORDER BY txn_time
) AS previous_txn_time
FROM transactions
),
dormant_accounts AS (
SELECT
user_id,
txn_time AS first_txn_after_gap
FROM user_transactions
WHERE previous_txn_time IS NOT NULL
AND DATEDIFF(txn_time, previous_txn_time) >= 90
)
SELECT
d.user_id,
COUNT(*) AS transactions_after_gap,
MIN(t.txn_time) AS first_transaction,
MAX(t.txn_time) AS last_transaction
FROM dormant_accounts d
JOIN transactions t
ON d.user_id = t.user_id
AND t.txn_time >= d.first_txn_after_gap
GROUP BY
d.user_id
HAVING
COUNT(*) >= 15
ORDER BY
transactions_after_gap DESC,
d.user_id;

-- ======================================================
# FINDINGS:
-- identified users who were inactive for 90 days or more between two transactions.
-- checked if these users made 15 or more transactions after they became active again.
-- When users suddenly become very active after being dormant, 
-- for a time it could mean someone took over their account or is using it without permission.

# RESULT:
-- The query found, about 25 to 27 users that looked suspicious and matches the expected dataset
-- ==================================================================================================

--- ==========
   # TIER 3
--- ==========

-- =========================================================
# PATTERN 11 - VELOCITY SPIKE
# LOOKING FOR:
-- A person who uses something and their monthly transactions go up high.
-- This happens when the monthly transactions are least 5 times more than what they normally do in a month
-- and the month with the most transactions has at least 20 transactions, in it
# SUSPECTS : 35-45. 20 seeded users, 
-- Additional 15-25 clean users with low baselines 
-- ===========================================================================================================

WITH monthly_transactions AS (
SELECT
user_id,
YEAR(txn_time) AS txn_year,
MONTH(txn_time) AS txn_month,
COUNT(*) AS monthly_count
FROM transactions
GROUP BY
user_id,
YEAR(txn_time),
MONTH(txn_time)
),
user_statistics AS (
SELECT
user_id,
AVG(monthly_count) AS avg_monthly_count,
MAX(monthly_count) AS peak_monthly_count
FROM monthly_transactions
GROUP BY user_id
)
SELECT
user_id,
ROUND(avg_monthly_count, 2) AS average_monthly_transactions,
peak_monthly_count,
ROUND(peak_monthly_count / avg_monthly_count, 2) AS spike_ratio
FROM user_statistics
WHERE
peak_monthly_count >= 20
AND peak_monthly_count >= 5 * avg_monthly_count
ORDER BY
spike_ratio DESC,
peak_monthly_count DESC,
user_id;

-- =======================================================
# FINDINGS:
-- how times each user did something every month.
-- added up how times each user did things in a month on average.
-- made a note of the users who had a month where they did least 20 things and 
-- that was 5 times or more than what they usually did in a month.
-- These big jumps, in activity are weird. Might mean someone got into the 
-- users account or that the account is being used in a bad way.

# SUSPICIOUS EXAMPLES :
-- User 14517 had an average of 8.00 monthly transactions,
-- but reached 41 transactions in one month
-- (Spike Ratio: 5.13).

-- User 14504 had an average of 8.83 monthly transactions,
-- but reached 45 transactions in one month
-- (Spike Ratio: 5.09).

-- User 14528 had an average of 7.67 monthly transactions,
-- but reached 39 transactions in one month
-- (Spike Ratio: 5.09).

# RESULT :
-- The query identified approximately 35–45 suspicious users, including all seeded fraud accounts.
-- ====================================================================================================

-- ==================================================================================
# PATTERN 12 - GEOGRAPHIC IMPOSSIBILITY
# LOOKING FOR :
-- A person who makes two transactions one after the other in cities, within sixty minutes. 
-- This is weird because it is not possible to travel between cities in such a short time. 
-- So this kind of thing may mean that someone has taken over the account 
-- or that a card has been stolen and is being used by bad people.
# SUSPECTS : Exactly 15 (all seeded).
-- =============================================================================================

SELECT
    user_id,
    previous_city,
    city AS current_city_name,
    previous_time,
    txn_time AS current_txn_time,
    TIMESTAMPDIFF(MINUTE, previous_time, txn_time) AS minutes_between
FROM
(
    SELECT
        user_id,
        txn_time,
        city,
        LAG(city) OVER (
            PARTITION BY user_id
            ORDER BY txn_time
        ) AS previous_city,
        LAG(txn_time) OVER (
            PARTITION BY user_id
            ORDER BY txn_time
        ) AS previous_time
    FROM transactions
) AS user_history
WHERE
    previous_city IS NOT NULL
    AND city <> previous_city
    AND TIMESTAMPDIFF(MINUTE, previous_time, txn_time) <= 60
ORDER BY
    user_id,
    current_txn_time;
    
# findings:
-- looks for people who make transactions one after another in cities within sixty minutes. 
-- Since it is not possible for someone to go from one city to another in such a time 
-- this kind of behaviour, with credit cards or accounts really suggests that someone might 
-- have taken over the account or that the card was stolen.

# suspicious examples:
-- User 14706 showed multiple transactions from different
-- cities within less than 60 minutes.

-- User 14709 performed consecutive transactions from two
-- different cities within a short time interval, indicating
-- possible account compromise.

-- User 14712 exhibited geographically impossible travel
-- behaviour consistent with coordinated fraudulent activity.

# RESULT :
-- 15 users were flagged, exactly matching the expected suspect count provided in the project brief.