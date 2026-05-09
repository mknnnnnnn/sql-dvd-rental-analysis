# SQL DVD Rental Analysis
## Project Overview
A SQL project based on the PostgreSQL DVD Rental sample database.
The goal of this project is to practice analytical SQL and answer business-style questions about customers, rentals, payments and revenue.
## Business Questions
The analysis focuses on answering questions such as:
- Who are the most valuable customers based on total spending?
- How is revenue distributed across customers?
- How does customer activity (rentals) relate to total spending?
- How are payments distributed across days of the week?
- Other queries focus on customer behavior, rentals, payments, and retention.
## Data Model
Schema diagram in assets/database-diagram.png
## Setup
```bash
# Clone repository
git clone https://github.com/mknnnnnnn/sql-dvd-rental-analysis.git
cd sql-dvd-rental-analysis

# Create database
createdb dvdrental

# Load data
psql -U postgres -d dvdrental -f setup/database.sql
```
## Data Source
PostgreSQL DVD Rental sample database.

## License
This project is licensed under the MIT License.
The dataset is publicly available and used for educational purposes.