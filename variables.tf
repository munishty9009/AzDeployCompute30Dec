variable "application_name" {
  type = string
}
variable "primary_location" {
  type = string
}
variable "environment_name" {
  type = string
}
variable "user_name" {
  type = string
}
variable "password" {
  type = string
}
variable "members" {
  type = list(string)
}
variable "vm_size" {
    type = string
}