import csv
import gzip
import os
import sys
import tempfile
from itertools import islice
from pathlib import Path

import boto3
import pyarrow as pa
import pyarrow.parquet as pq

BATCH_SIZE = 100_000

dataset, snapshot = sys.argv[1], sys.argv[2]
bucket = os.environ["RAW_BUCKET"]
session = boto3.Session(profile_name=os.environ.get("AWS_PROFILE_NAME"))
s3 = session.client("s3")

suffix = f"inside_airbnb/{dataset}/city=cape-town/snapshot_date={snapshot}"
source = f"raw/{suffix}/{dataset}.csv.gz"
target = f"bronze/{suffix}/{dataset}.parquet"

with tempfile.TemporaryDirectory() as tmp:
    csv_path = Path(tmp) / "input.csv.gz"
    parquet_path = Path(tmp) / "output.parquet"
    s3.download_file(bucket, source, str(csv_path))

    with gzip.open(csv_path, "rt", encoding="utf-8", newline="") as f:
        reader = csv.reader(f)
        header = next(reader)
        schema = pa.schema([(name, pa.string()) for name in header])
        total = 0

        with pq.ParquetWriter(parquet_path, schema) as writer:
            while rows := list(islice(reader, BATCH_SIZE)):
                if any(len(row) != len(header) for row in rows):
                    sys.exit("Some rows have the wrong number of columns")
                columns = [pa.array(col, type=pa.string()) for col in zip(*rows)]
                writer.write_table(pa.table(columns, schema=schema))
                total += len(rows)

    s3.upload_file(str(parquet_path), bucket, target)

print(f"wrote {total} rows, {len(header)} columns to s3://{bucket}/{target}")