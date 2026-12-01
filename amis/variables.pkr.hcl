variable "owner" {
  type        = string
  description = "Owner tag to which the artifacts belong"
  default     = "wai"
}

variable "aws_region" {
  type        = string
  description = "AWS Region for image"
  default     = "aap-northeast-3"
}
variable "aws_instance_type" {
  type        = string
  description = "Instance Type for Image"
  default     = "t3.micro"
}
