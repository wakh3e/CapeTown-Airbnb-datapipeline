#creates a iam role that can read, write & delete objects in the project

#retrives info about the aws identity running terraform
data "aws_caller_identity" "current" {}

# What the role is allowed to do? defining the permissions (rules)
# this block creates the iam policy document, the json file that tells aws what the role can do
data "aws_iam_policy_document" "raw_bucket_access" {
  statement {
    sid       = "ListRawBucket"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = [aws_s3_bucket.raw.arn]
  }

  statement {
    sid       = "ReadWriteRawObjects"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.raw.arn}/*"]
  }
}

#Create the actual policy, assigning the json doc

resource "aws_iam_policy" "raw_bucket_access" {
  name   = "capetown-airbnb-raw-bucket-access"
  policy = data.aws_iam_policy_document.raw_bucket_access.json
}



# Who is allowed to use the role (your current user)
#who can assume the role??

#creates role's trust policy 

data "aws_iam_policy_document" "assume_role" {
  statement {
    #the trusted identity is allowed to request temp credentials for this role
    actions = ["sts:AssumeRole"]

    # Principals - is the identity that is allowed to perform an action
    # in this case its the current identity 

    principals {
      type        = "AWS"
      identifiers = [data.aws_caller_identity.current.arn]
    }
  }
}

resource "aws_iam_role" "pipeline" {
  name               = "capetown-airbnb-pipeline"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

#attach the policy to the role
resource "aws_iam_role_policy_attachment" "pipeline_raw" {
  role       = aws_iam_role.pipeline.name
  policy_arn = aws_iam_policy.raw_bucket_access.arn
}

#export the role arn for other services or resources to use
output "pipeline_role_arn" {
  value = aws_iam_role.pipeline.arn
}