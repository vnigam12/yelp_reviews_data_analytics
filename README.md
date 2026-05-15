# End-to-End Yelp Reviews Sentiment & Data Analytics Project

An end-to-end cloud-based data analytics project that processes Yelp review data using Python, Amazon S3, Snowflake, SQL analytics, and Snowflake Python UDFs for sentiment analysis.

---

# Project Overview

This project demonstrates how to build a scalable analytics pipeline for processing large-scale JSON datasets using modern cloud data engineering and analytics tools.

The pipeline performs:

- JSON file ingestion
- Large file splitting using Python
- Cloud storage using Amazon S3
- Semi-structured JSON processing in Snowflake
- Sentiment analysis using Python UDFs
- Business analytics using SQL

---

# Architecture Diagram

![Architecture Diagram](architecture/architecture_diagram.png)

---

# Tech Stack

| Technology | Purpose |
|---|---|
| Python | File processing & JSON splitting |
| Amazon S3 | Cloud object storage |
| Snowflake | Cloud Data Warehouse |
| SQL | Analytics & reporting |
| Snowflake Python UDF | Sentiment analysis |
| TextBlob | NLP sentiment classification |

---

# Dataset Information

## Yelp Reviews Dataset
- Format: JSON
- Size: ~5 GB
- Records: ~7 million reviews

## Yelp Businesses Dataset
- Format: JSON
- Size: ~100 MB

Dataset Source:
- Yelp Open Dataset: https://business.yelp.com/data/resources/open-dataset/

---

# End-to-End Pipeline Flow

## 1. Data Ingestion
Large Yelp review JSON files are split into smaller chunks using Python.

### Python Script
```python
split_files.py
```

The script:
- Reads the large Yelp review dataset
- Splits it into multiple smaller JSON files
- Improves ingestion performance into Snowflake

---

## 2. Upload Files to Amazon S3

The split JSON files are uploaded to Amazon S3.

Example S3 Structure:

```bash
s3://your-bucket/yelp/
```

---

## 3. Snowflake Raw JSON Ingestion

Raw JSON files are loaded into Snowflake VARIANT columns.

### Reviews Table

```sql
CREATE OR REPLACE TABLE yelp_reviews (
    review_text VARIANT
);
```

### Business Table

```sql
CREATE OR REPLACE TABLE yelp_businesses (
    business_text VARIANT
);
```

---

## 4. Snowflake Python UDF for Sentiment Analysis

A Python UDF is created using TextBlob.

```sql
CREATE OR REPLACE FUNCTION analyze_sentiment(text STRING)
RETURNS STRING
LANGUAGE PYTHON
RUNTIME_VERSION = '3.8'
PACKAGES = ('textblob')
HANDLER = 'sentiment_analyzer'
AS
$$
from textblob import TextBlob

def sentiment_analyzer(text):
    analysis = TextBlob(text)

    if analysis.sentiment.polarity > 0:
        return 'Positive'
    elif analysis.sentiment.polarity == 0:
        return 'Neutral'
    else:
        return 'Negative'
$$;
```

---

## 5. Flattening JSON Data

The semi-structured JSON data is transformed into structured relational tables.

### Reviews Structured Table

```sql
CREATE OR REPLACE TABLE tbl_yelp_reviews AS
SELECT
    review_text:business_id::STRING AS business_id,
    review_text:date::DATE AS review_date,
    review_text:user_id::STRING AS user_id,
    review_text:stars::NUMBER AS review_stars,
    review_text:text::STRING AS review_text,
    analyze_sentiment(review_text:text::STRING) AS sentiments
FROM yelp_reviews;
```

### Businesses Structured Table

```sql
CREATE OR REPLACE TABLE tbl_yelp_businesses AS
SELECT
    business_text:business_id::STRING AS business_id,
    business_text:name::STRING AS name,
    business_text:city::STRING AS city,
    business_text:state::STRING AS state,
    business_text:review_count::NUMBER AS review_count,
    business_text:stars::NUMBER AS stars,
    business_text:categories::STRING AS categories
FROM yelp_businesses;
```

---

# Business Problems Solved

The project includes analytical SQL queries solving real-world business scenarios.

## Key Analytics Use Cases

### Business Category Analysis
- Number of businesses in each category

### User Activity Analysis
- Top reviewers
- Most active users

### Review Analytics
- Most reviewed businesses
- Most recent reviews
- Monthly review trends

### Sentiment Analysis
- Positive review detection
- Sentiment classification

### City-Based Analytics
- Top businesses by city
- Review distribution by geography

---

# Setup Instructions

## 1. Clone Repository

```bash
git clone https://github.com/<your-username>/yelp-reviews-data-analytics.git
cd yelp-reviews-data-analytics
```

---

## 2. Install Python Dependencies

```bash
pip install -r requirements.txt
```

---

## 3. Run Python Split Script

```bash
python python/split_files.py
```

---

## 4. Upload Files to Amazon S3

Upload generated JSON chunks to your S3 bucket.

---

## 5. Execute Snowflake SQL Scripts

Run:

```sql
snowflake/udf_and_table_creation.sql
```

Then:

```sql
snowflake/analytics_queries.sql
```

---

# Sample Insights

- Restaurants receive the highest number of reviews
- Positive sentiment dominates highly-rated businesses
- Certain cities contribute significantly more review activity
- A small percentage of users generate most reviews

---

# Future Improvements

- Build interactive dashboards using Power BI or Tableau
- Add Airflow orchestration
- Implement dbt transformations
- Automate Snowflake ingestion with Snowpipe
- Add machine learning review classification
- Deploy pipeline using Terraform

