variable "admin_ip" {
  description = "Public IP allowed to SSH into the web server"
  type        = string
}

variable "key_name" {
  description = "AWS EC2 key pair name"
  type        = string
  default     = "travel-memory-key"
}