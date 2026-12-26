resource "aws_glue_catalog_table" "listings" {
  name          = "listings"
  database_name = "capetown_airbnb_raw"
  table_type    = "EXTERNAL_TABLE"

  parameters = {
    "classification"                  = "parquet"
    "projection.enabled"              = "true"
    "projection.snapshot_date.type"   = "enum"
    "projection.snapshot_date.values" = "2026-09-23"
    "storage.location.template"       = "s3://muzi-capetown-airbnb-raw-2026/bronze/inside_airbnb/listings/city=cape-town/snapshot_date=$${snapshot_date}/"
  }

  partition_keys {
    name = "snapshot_date"
    type = "string"
  }

  storage_descriptor {
    location      = "s3://muzi-capetown-airbnb-raw-2026/bronze/inside_airbnb/listings/city=cape-town/"
    input_format  = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetInputFormat"
    output_format = "org.apache.hadoop.hive.ql.io.parquet.MapredParquetOutputFormat"

    ser_de_info {
      serialization_library = "org.apache.hadoop.hive.ql.io.parquet.serde.ParquetHiveSerDe"
    }

    dynamic "columns" {
      for_each = local.listings_columns
      content {
        name = columns.value
        type = "string"
      }
    }
  }
}