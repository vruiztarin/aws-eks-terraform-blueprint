variable "project_name" {
  type = object({
    name       = string
    availability_zone       = string
    profile = string 
  })
}
########################VPC################

variable "config_VPC" {
  type = object({
    cidr_block = string
  })
}

###################### SUBREDES ###############################
variable "nsubredesp" {
  type = object({
    count = number
})
}

variable "nsubredespr" {
  type = object({
    count = number
})
}
################## ROUTE TABLE PUBLIC #####################
variable "config_route_table_Public" {
  type = object({
    cidr_block = string
  })
  default = {
    cidr_block   = "0.0.0.0/0"
  }
}
################## ROUTE TABLE PRIV1 #####################
variable "config_route_table_private_subnet1" {
  type = object({
    cidr_block = string
  })
  default = {
    cidr_block   = "0.0.0.0/0"
  }
}
################## ROUTE TABLE PRIV2 #####################
variable "config_route_table_private_subnet2" {
  type = object({
    cidr_block = string
  })
  default = {
    cidr_block   = "0.0.0.0/0"
  }
}

################## ROUTE TABLE PRIV3 #####################
variable "config_route_table_private_subnet3" {
  type = object({
    cidr_block = string
  })
  default = {
    cidr_block   = "0.0.0.0/0"
  }
}

################# NAT GATEWAYS ################################ 
variable "config_terraform-nat-gw_eip" {
  type = object({
    domain   = string
  })
  
  default = {
    domain   = "vpc"
  }
}

################## S3 GATEWAYS ############################# 
variable "config_s3" {
  type = object({
    vpc_endpoint_type   = string
  })
  
  default = {
    vpc_endpoint_type = "Gateway"
  }
}

#################################EKS###########################
variable "config_EKS" {
  type = object({
    authentication_mode   = string
    version   = string
    support_type   = string
  })
  
  default = {
    authentication_mode = "API_AND_CONFIG_MAP"
    version  = "1.35"
    support_type = "STANDARD"
  }
}

#################################NodeGroup###########################
variable "config_node-group" {
  type = object({
    instance_types   = string
    desired_size = number
    max_size     = number
    min_size     = number
  })
}

#################################RDS###########################
variable "config_RDS-db" {
  type = object({
    allocated_storage    = number 
    instance_class       = string 
  })
}


