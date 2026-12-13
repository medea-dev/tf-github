terraform {
  backend "s3" {
    bucket   = "md-bkt-p-tofu-state"
    key      = "tf-github"
    region   = "us-east-1"
    endpoint = "https://ed5915aec498ccacd7aeb00be63ace2d.r2.cloudflarestorage.com"

    # ignore this for r2 compatibility
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true
  }
}
