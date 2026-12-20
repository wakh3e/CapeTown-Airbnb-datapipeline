"""Download an Inside Airbnb Cape Town snapshot and land it in the raw S3 bucket."""
import os
import sys
import tempfile

import boto3
import requests
from botocore.exceptions import ClientError

BUCKET = os.environ.get("RAW_BUCKET", "muzi-capetown-airbnb-raw-2026")
PROFILE = os.environ.get("AWS_PROFILE_NAME", "pipeline")
BASE_URL = "https://data.insideairbnb.com/south-africa/wc/cape-town"
FILES = ["listings.csv.gz", "calendar.csv.gz", "reviews.csv.gz"]


def s3_key(snapshot: str, filename: str) -> str:
    dataset = filename.removesuffix(".csv.gz")  # "listings.csv.gz" -> "listings"
    return (
        f"raw/inside_airbnb/{dataset}/"
        f"city=cape-town/snapshot_date={snapshot}/{filename}"
    )

def already_uploaded(s3, key: str) -> bool:
    try:
        s3.head_object(Bucket=BUCKET, Key=key)
        return True
    except ClientError as e:
        if e.response["Error"]["Code"] in ("404", "NoSuchKey", "NotFound"):
            return False
        raise


def ingest(snapshot: str) -> None:
    session = boto3.Session(profile_name=PROFILE)
    s3 = session.client("s3")

    for name in FILES:
        key = s3_key(snapshot, name)
        if already_uploaded(s3, key):
            print(f"skip   s3://{BUCKET}/{key} (already there)")
            continue

        url = f"{BASE_URL}/{snapshot}/data/{name}"
        print(f"fetch  {url}")
        with tempfile.TemporaryFile() as tmp:
            with requests.get(url, stream=True, timeout=60) as r:
                r.raise_for_status()
                for chunk in r.iter_content(chunk_size=1024 * 1024):
                    tmp.write(chunk)
            tmp.seek(0)
            s3.upload_fileobj(tmp, BUCKET, key)
        print(f"upload s3://{BUCKET}/{key}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage: python scripts/ingest.py YYYY-MM-DD")
    ingest(sys.argv[1])