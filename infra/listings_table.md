# Block by block, and why

Top three lines: the table's name and which database it lives in. EXTERNAL_TABLE means the data stays in your S3 bucket.
parameters: these tell Athena which snapshot dates exist and where each one's folder is. This is called partition projection, and it saves you registering folders by hand. The catch is that a new snapshot's date must be added to values. The $$ stops Terraform filling in that placeholder, so Athena can.
partition_keys: makes snapshot_date a column you can filter on. Its value comes from the folder name, not from inside the file.
storage_descriptor: where the data is, and the three Parquet settings that tell Athena how to read it.
dynamic "columns": the loop. It creates one string column for each name in your list, so you don't type 90 blocks.