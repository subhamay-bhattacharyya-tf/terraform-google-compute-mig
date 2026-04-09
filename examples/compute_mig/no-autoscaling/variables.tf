variable "project" { type = string }
variable "region" {
  type    = string
  default = "us-central1"
}
variable "name" { type = string }
variable "replica_count" {
  type    = number
  default = 2
}
variable "machine_type" {
  type    = string
  default = "e2-standard-2"
}
variable "image" {
  type    = string
  default = "projects/debian-cloud/global/images/family/debian-12"
}
variable "network" {
  type    = string
  default = "default"
}
variable "service_account_email" { type = string }
