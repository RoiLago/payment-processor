# payment-processor

This is the code for sequra-backend-challenge

## Followup
For the next task, we should implement a way to process refunds.
An order can have none or many refunds, up to the import of the order, so we should add a new table for refunds and 
update the payment_job so we process all the orders and refunds, regardless if the order is paid or unpaid, so the 
disbursement takes the refund amounts into the calculation

## How to set up and run your solution.
This zip contains prefilled data, but if you want to start from scratch you need to do the following:
```
rails db:drop
```
or remove the sqlite3 databases in /storage

Then:
```
rails db:schema:dump db:create db:migrate db:test:prepare
```

### Backfill
Backfill is not necessary unless you drop the database, but if you do, you need to run these steps in order

Put orders.csv and merchants.csv in /db
```
rails db:seed
```
```
rails processor:backfill_payments START_DATE=2022-01-01 END_DATE=2023-12-31
```
```
rails processor:backfill_monthly_fees START_DATE=2022-01-01 END_DATE=2023-12-31
```

### Tests
You can run all the tests with
```
rspec
```

## Importing new orders
To import new orders, run the following rake task with the path to your csv file with orders
```
rake orders:import CSV=path/to/orders.csv
```

## Technical choices
- Framework: Ruby on Rails
- Database: SQLite for development simplicity but I would use PostgreSQL in production
- Backfill Process: Uses CSV files (orders.csv and merchants.csv) placed in /db and seeded to populate the database
- Logging: Uses puts and Rails.logger for simplicity
- Testing: RSpec for test coverage

## Trade-offs
- For simplicity, I haven't included a cron for daily or monthly jobs
- There's no API endpoint to add new Orders
- It's not possible to return a payment, orders only have 1 payment
- Fees are not configurable without redeploying, ideally we might want an easier way to configure them in runtime
- Currencies with more than 2 decimals are not supported, for example, using Bitcoin
- Current code is not scalable horizontally, but we are dealing with a small scale at the moment

## Assumptions
- It is assumed that orders are always provided through a csv and not a controller

## Areas you would improve given more time
- PostgreSQL instead of SQlite
- Supporting currencies and more decimals
- Adding two crons to actually run the daily and monthly jobs
- Logging, alerts and metrics
- Create a controller to add new orders
- Rename payments to disbursements

For scaling, we want to update both jobs so, instead of processing directly through the cron, the cron creates a new job
per merchant and per date, so we can have multiple workers processing them concurrently. The current code is 
acceptable for the current scale

### Payment job improvement
- If we have an endpoint that creates an order, but without payment, we can maintain a set of merchants in redis using the date as key
- When the cron runs, we can read the merchants from redis and create one job for each of them
- Another option is using sidekiq scheduler and creating delayed jobs, but I prefer using cron for scheduling as it's more flexible

### Monthly fee job improvement
- Instead of running at the start of every month, the cron can run daily and use last 30 days to calculate fees
- Again, we then create a job for each of those merchants and let workers deal with it like for the payment job

## Processed data

| Year | Number of disbursements | Amount disbursed to merchants | Amount of order fees | Number of monthly fees charged | Amount of monthly fees charged |
|------|-------------------------|-------------------------------|----------------------|--------------------------------|--------------------------------|
| 2022 | 1_559                   | 37_513_720.63                 | 338_976.08           | 18                             | 327.24                         |
| 2023 | 10_362                  | 187_980_199.15                | 1_703_962.05         | 152                            | 2_858.5                        |