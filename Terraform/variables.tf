variable "access_group_name" {
  description = "This is the group for user"
  type = string
  default = "Engineering"
}
variable "cloudflare_account_id" {
  description = "cloudflare account ID"
  type = string 
  default = ""
}

variable "cloudflare_api_token" {
  type      = string
  sensitive = true
  default = ""
}