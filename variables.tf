variable "vpc_id" {}
variable "public_subnet_ids" {
  type = list(string)
}
variable "igw_id" {

}
variable "public_route_table_id" {}
variable "security_group_id" {}
