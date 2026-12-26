locals {
  event_tables = {
    calendar = ["listing_id", "date", "available", "minimum_nights", "maximum_nights"]
    reviews  = ["listing_id", "id", "date", "reviewer_id", "reviewer_name", "comments"]
  }
}

resource "aws_glue_catalog_table" "events" {
  for_each = local.event_tables

  name          = each.key
  database_name = "capetown_airbnb_raw"
  table_type    = "EXTERNAL_TABLE"

  parameters = {
    "classification"                  = "parquet"
    "projection.enabled"              = "true"
    "projection.snapshot_date.type"   = "enum"
    "projection.snapshot_date.values" = "2026-09-23"
    "storage.location.template"       = "s3://muzi-capetown-airbnb-raw-2026/bronze/inside_airbnb/${each.key}/city=cape-town/snapshot_date=$${snapshot_date}/"
  }

  partition_keys {
    name = "snapshot_date"
    type = "string"
  }

  storage_descriptor {
    location      = "s3://muzi-capetown-airbnb-raw-2026/bronze/inside_airbnb/${each.key}/city=cape-town/"
    input_format  = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetOutputFormat"

    ser_de_info {
      serialization_library = "org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe"
    }

    dynamic "columns" {
      for_each = each.value
      content {
        name = columns.value
        type = "string"
      }
    }
  }
}