-- Project 5 Indexing Solutions

-- Your Index Creation Solutions Below
-- Add detailed comments explaining why you chose each index

-- Index 1: 
CREATE INDEX idx_email ON users(email);
-- Explanation: 
-- I noticed that the query to find user by email was using a sequential scan, which was not efficient.
-- I created an index on the email column to speed up the query.


-- Index 2:
-- Explanation:


-- Index 3:
-- Explanation:

-- add more below as needed


-- After creating each index, run the relevant EXPLAIN ANALYZE again
-- Document the performance improvements in INDEXING_ANSWERS.md
