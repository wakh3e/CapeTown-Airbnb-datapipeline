resource "aws_athena_workgroup" "airbnb" {
  name = "capetown-airbnb"

  configuration {
    enforce_workgroup_configuration = true

    bytes_scanned_cutoff_per_query = 10737418240 # 10 GB

    result_configuration {
      output_location = "s3://${aws_s3_bucket.athena_results.bucket}/query-results/"
    }
  }

  tags = {
    Project   = "capetown-airbnb"
    ManagedBy = "terraform"
  }
}