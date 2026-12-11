# Window functions: ROW_NUMBER to dedupe rows

_Date: 2026-12-11 | Topic: sql_

To keep only the latest record per key in an ETL step:

```sql
SELECT *
FROM (
  SELECT *,
         ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY updated_at DESC) AS rn
  FROM staging.customers
) t
WHERE rn = 1;
```

`ROW_NUMBER` gives a unique rank per partition, so ties don't create duplicates (unlike `RANK`).

