resource "aws_glue_catalog_database" "raw" {
  name        = "capetown_airbnb_raw"
  description = "Raw Airbnb data for Cape Town, queried with Athena"
}
