variable "name" {
  description = "Service name, such as catalog. Also its Service Connect name."
  type        = string
}

variable "image" {
  description = "Container image, with its tag."
  type        = string
}

variable "cpu" {
  description = "CPU units for the task: 256 is a quarter of a vCPU."
  type        = number
  default     = 256
}

variable "memory" {
  description = "Memory for the task, in MiB."
  type        = number
  default     = 512
}

variable "port" {
  description = "Port the container listens on."
  type        = number
  default     = 8080
}

variable "environment" {
  description = "Environment variables for the container."
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Environment variables from Secrets Manager: name => valueFrom."
  type        = map(string)
  default     = {}
}

variable "secret_arns" {
  description = "Secrets the execution role may read, for var.secrets."
  type        = list(string)
  default     = []
}

variable "task_policy_json" {
  description = "IAM policy for the application, or null for none."
  type        = string
  default     = null
}

variable "target_group_arn" {
  description = "Load balancer target group, or null if not behind one."
  type        = string
  default     = null
}

variable "publish" {
  description = "Publish the service to others through Service Connect."
  type        = bool
  default     = true
}


variable "platform" {
  description = "Settings shared by every service in the app."
  type = object({
    name_prefix        = string
    cluster_arn        = string
    cluster_name       = string
    subnet_ids         = list(string)
    security_group_ids = list(string)
    scaling = object({
      min = number
      max = number
    })
    spot               = bool
    log_retention_days = number
  })

  validation {
    condition = (
      var.platform.scaling.min >= 1 &&
      var.platform.scaling.min <= var.platform.scaling.max
    )
    error_message = "scaling needs 1 <= min <= max."
  }
}
