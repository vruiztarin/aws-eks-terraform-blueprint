data "tls_certificate" "EKS_tls_certificate" { 
  url = aws_eks_cluster.EKS.identity[0].oidc[0].issuer
}

data "aws_iam_roles" "sso_role_search" {
  name_regex = "AWSReservedSSO_G00Master_.*" #Roles que empiecen con eso
}

locals {
  sso_role_arn = tolist(data.aws_iam_roles.sso_role_search.arns)[0]
}

data "aws_caller_identity" "current" {}

locals {
  oidc_url = replace(aws_eks_cluster.EKS.identity[0].oidc[0].issuer, "https://", "")
}
