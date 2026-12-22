terraform {
  backend "s3" {
    bucket       = "sourendu-tfstate-balti"
    key          = "2/terraform.tfstate"
    region       = "ap-northeast-1"
    encrypt      = true
    use_lockfile = true
  }
}