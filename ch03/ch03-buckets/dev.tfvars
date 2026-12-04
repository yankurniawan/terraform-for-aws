environment = "dev"

buckets = {
  logs      = { expiration_days = 30 }
  artifacts = { versioning = true }
  backups   = { versioning = true, expiration_days = 365, noncurrent_days = 365 }
}
