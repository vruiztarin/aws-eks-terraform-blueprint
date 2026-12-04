terraform {
  required_providers {
    aws = {                     
      source  = "hashicorp/aws" 
      version = "~> 5.92"       
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.0"
    }
  }

  required_version = ">= 1.14.6" 
}
###################################
provider "aws" {
  region = var.project_name.availability_zone
  profile = var.project_name.profile #terraform-mfa
}

provider "kubernetes" {
  host                   = aws_eks_cluster.EKS.endpoint
  cluster_ca_certificate = base64decode(aws_eks_cluster.EKS.certificate_authority[0].data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", aws_eks_cluster.EKS.name, "--profile", "terraform-mfa"]
   
  }
}

provider "helm" {
  kubernetes {
    host                   = aws_eks_cluster.EKS.endpoint
    cluster_ca_certificate = base64decode(aws_eks_cluster.EKS.certificate_authority[0].data)

    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      args        = ["eks", "get-token", "--cluster-name", aws_eks_cluster.EKS.name, "--profile", "terraform-mfa"]
      command     = "aws"
    }
  }
}