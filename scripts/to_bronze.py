import csv
import gzip
import os
import sys
import tempfile
from pathlib import Path

import boto3
import pyarrow as pa
import pyarrow.parquet as pq

snapshot = sys.argv[1]
bucket = os.environ["RAW_BUCKET"]
session = boto3.Session(profile_name=os.environ.get("AWS_PROFILE_NAME"))
s3 = session.client("s3")

suffix = f"inside_airbnb/listings/city=cape-town/snapshot_date={snapshot}"
source = f"raw/{suffix}/listings.csv.gz"
target = f"bronze/{suffix}/listings.parquet"

with tempfile.TemporaryDirectory() as tmp:
    csv_path = Path(tmp) / "listings.csv.gz"
    parquet_path = Path(tmp) / "listings.parquet"
    s3.download_file(bucket, source, str(csv_path))

    with gzip.open(csv_path, "rt", encoding="utf-8", newline="") as f:
        reader = csv.reader(f)
        header = next(reader)
        rows = list(reader)

    if any(len(row) != len(header) for row in rows):
        sys.exit("Some rows have the wrong number of columns")

    table = pa.table({
        name: pa.array([row[i] for row in rows], type=pa.string())
        for i, name in enumerate(header)
    })
    pq.write_table(table, parquet_path)
    s3.upload_file(str(parquet_path), bucket, target)

print(f"wrote {table.num_rows} rows, {table.num_columns} columns to s3://{bucket}/{target}")