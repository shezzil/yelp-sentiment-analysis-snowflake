# Yelp Review Sentiment Analysis with Snowflake & Python

This project demonstrates how to analyze **Yelp reviews at scale** using:

- Python (for splitting large files)
- AWS S3 (for staging data)
- Snowflake (for storage, transformation & analysis)
- Python UDF in Snowflake (for sentiment analysis using `TextBlob`)

---

## Architecture Overview

1. Python script to split large Yelp JSON (~5GB)
2. Upload to AWS S3
3. Snowflake COPY INTO from S3
4. Sentiment analysis via Python UDF
5. Business intelligence queries on reviews & businesses

---

## Python Script — `python/split_json.py`

```python
import json

input_file = "yelp_academic_dataset_review.json"
output_prefix = "split_file_"
num_files = 10

# Count total lines
with open(input_file, "r", encoding="utf8") as f:
    total_lines = sum(1 for _ in f)

lines_per_file = total_lines // num_files
print(f"Total lines: {total_lines}, Lines per file: {lines_per_file}")

# Split file
with open(input_file, "r", encoding="utf8") as f:
    for i in range(num_files):
        with open(f"{output_prefix}{i+1}.json", "w", encoding="utf8") as out_file:
            for _ in range(lines_per_file):
                line = f.readline()
                if not line:
                    break
                out_file.write(line)

print("JSON file successfully split into smaller parts!")
