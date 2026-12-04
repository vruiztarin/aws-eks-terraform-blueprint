######################### VPC ################################

resource "aws_vpc" "main" {   
  cidr_block= var.config_VPC.cidr_block
  tags = {
    Name= "VPC_${var.project_name.name}"
  }
}

###################### SUBREDES ###############################
resource "aws_subnet" "public_subnet1"{
  vpc_id = aws_vpc.main.id
  cidr_block              = cidrsubnet(aws_vpc.main.cidr_block, 8, 1)
  availability_zone = "${var.project_name.availability_zone}a"
  tags = {
    Name= "SubRed_Publica1_${var.project_name.name}"
  }
}

resource "aws_subnet" "public_subnet2"{
  count = (var.nsubredesp.count == 2 || var.nsubredesp.count == 3) ? 1 : 0
  vpc_id = aws_vpc.main.id
  cidr_block              = cidrsubnet(aws_vpc.main.cidr_block, 8, 2)
  availability_zone = "${var.project_name.availability_zone}b"
  tags = {
    Name= "SubRed_Publica2_${var.project_name.name}"
  }
}

resource "aws_subnet" "public_subnet3"{
  count = var.nsubredesp.count == 3 ? 1 : 0
  vpc_id = aws_vpc.main.id
  cidr_block              = cidrsubnet(aws_vpc.main.cidr_block, 8, 3)
  availability_zone = "${var.project_name.availability_zone}c"
  tags = {
    Name= "SubRed_Publica3_${var.project_name.name}"
  }
}
#######################################
resource "aws_subnet" "private_subnet1"{
  vpc_id = aws_vpc.main.id
  cidr_block              = cidrsubnet(aws_vpc.main.cidr_block, 8, 4)
  availability_zone = "${var.project_name.availability_zone}a"
  tags = {
    Name= "SubRed_Privada1_${var.project_name.name}"
  }
}

resource "aws_subnet" "private_subnet2"{
  count = (var.nsubredespr.count == 2 || var.nsubredesp.count == 3) ? 1 : 0
  vpc_id = aws_vpc.main.id
  cidr_block              = cidrsubnet(aws_vpc.main.cidr_block, 8, 5)
  availability_zone = "${var.project_name.availability_zone}b"
  tags = {
    Name= "SubRed_Privada2_${var.project_name.name}"
  }
}

resource "aws_subnet" "private_subnet3"{
  count = var.nsubredespr.count == 3 ? 1 : 0
  vpc_id = aws_vpc.main.id
  cidr_block              = cidrsubnet(aws_vpc.main.cidr_block, 8, 6)
  availability_zone = "${var.project_name.availability_zone}c"
  tags = {
    Name= "SubRed_Privada3_${var.project_name.name}"
  }
}
################## ROUTE TABLE PUBLIC #####################
resource "aws_route_table" "route_table_Public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = var.config_route_table_Public.cidr_block
    gateway_id = aws_internet_gateway.terraform-igw.id
  }
  tags = {
    Name= "Route_Table_Public_${var.project_name.name}"
  }
}
resource "aws_route_table_association" "public_subnet1" {
  subnet_id      = aws_subnet.public_subnet1.id
  route_table_id = aws_route_table.route_table_Public.id
}
resource "aws_route_table_association" "public_subnet2" {
  count = (var.nsubredespr.count == 2 || var.nsubredesp.count == 3) ? 1 : 0
  subnet_id      = aws_subnet.public_subnet2[0].id
  route_table_id = aws_route_table.route_table_Public.id
}
resource "aws_route_table_association" "public_subnet3" {
  count = var.nsubredesp.count == 3 ? 1 : 0
  subnet_id      = aws_subnet.public_subnet3[0].id
  route_table_id = aws_route_table.route_table_Public.id
}
################## ROUTE TABLE PRIV1 #####################
resource "aws_route_table" "route_table_private_subnet1" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = var.config_route_table_private_subnet1.cidr_block
    gateway_id = aws_nat_gateway.terraform-nat-gw.id
  }
  tags = {
    Name= "Route_Table_Private1_${var.project_name.name}"
  }
}
resource "aws_route_table_association" "private_subnet1" {
  subnet_id      = aws_subnet.private_subnet1.id
  route_table_id = aws_route_table.route_table_private_subnet1.id
}

resource "aws_vpc_endpoint_route_table_association" "s3-private1" {
  route_table_id  = aws_route_table.route_table_private_subnet1.id
  vpc_endpoint_id = aws_vpc_endpoint.s3.id
}
################## ROUTE TABLE PRIV2 #####################
resource "aws_route_table" "route_table_private_subnet2" {
  count = (var.nsubredespr.count == 2 || var.nsubredesp.count == 3) ? 1 : 0
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = var.config_route_table_private_subnet2.cidr_block
    gateway_id = aws_nat_gateway.terraform-nat-gw.id
  }
  tags = {
    Name= "Route_Table_Private2_${var.project_name.name}"
  }
}
resource "aws_route_table_association" "private_subnet2" {
  count = (var.nsubredespr.count == 2 || var.nsubredesp.count == 3) ? 1 : 0
  subnet_id      = aws_subnet.private_subnet2[0].id
  route_table_id = aws_route_table.route_table_private_subnet2[0].id
}
resource "aws_vpc_endpoint_route_table_association" "s3-private2" {
  count = (var.nsubredespr.count == 2 || var.nsubredesp.count == 3) ? 1 : 0
  route_table_id  = aws_route_table.route_table_private_subnet2[0].id
  vpc_endpoint_id = aws_vpc_endpoint.s3.id
}

################## ROUTE TABLE PRIV3 #####################
resource "aws_route_table" "route_table_private_subnet3" {
  count = var.nsubredespr.count == 3 ? 1 : 0
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = var.config_route_table_private_subnet3.cidr_block
    gateway_id = aws_nat_gateway.terraform-nat-gw.id
  }
  tags = {
    Name= "Route_Table_Private3_${var.project_name.name}"
  }
}
resource "aws_route_table_association" "private_subnet3" {
  count = var.nsubredespr.count == 3 ? 1 : 0
  subnet_id      = aws_subnet.private_subnet3[0].id
  route_table_id = aws_route_table.route_table_private_subnet3[0].id
}
resource "aws_vpc_endpoint_route_table_association" "s3-private3" {
  count = var.nsubredespr.count == 3 ? 1 : 0
  route_table_id  = aws_route_table.route_table_private_subnet3[0].id
  vpc_endpoint_id = aws_vpc_endpoint.s3.id
}

################## INTERNET GATEWAY ############################
resource "aws_internet_gateway" "terraform-igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "igw_${var.project_name.name}"
  }
}
################# NAT GATEWAYS ################################ 
resource "aws_eip" "terraform-nat-gw" {
  domain   = var.config_terraform-nat-gw_eip.domain
  tags = {
    Name = "Elastic_IP_NATgw_${var.project_name.name}"
  }
}

resource "aws_nat_gateway" "terraform-nat-gw" {
  allocation_id = aws_eip.terraform-nat-gw.id
  subnet_id     = aws_subnet.public_subnet1.id

  tags = {
    Name = "NATgw_${var.project_name.name}"
  }

  depends_on = [aws_internet_gateway.terraform-igw]
}
################## S3 GATEWAYS ############################# 
resource "aws_vpc_endpoint" "s3" {
  vpc_id       = aws_vpc.main.id
  service_name = "com.amazonaws.${var.project_name.availability_zone}.s3"
  vpc_endpoint_type = var.config_s3.vpc_endpoint_type
}
#################################EKS###########################
resource "aws_eks_cluster" "EKS" {
  name = "EKS_${var.project_name.name}"

  role_arn = aws_iam_role.EKS_role.arn
  version  = var.config_EKS.version
  access_config {
    authentication_mode = var.config_EKS.authentication_mode
    bootstrap_cluster_creator_admin_permissions = true
  }

  vpc_config {

    endpoint_private_access = true
    endpoint_public_access  = true

    subnet_ids = [
      aws_subnet.private_subnet1.id,
      aws_subnet.private_subnet2[0].id
    ]
  }

  upgrade_policy{
    support_type = var.config_EKS.support_type
  }
  depends_on = [
    aws_iam_role_policy_attachment.policy-AmazonEKSClusterPolicy,
  ]
}
#############################################
resource "aws_iam_openid_connect_provider" "OIDC_Provider_EKS" {
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.EKS_tls_certificate.certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.EKS.identity[0].oidc[0].issuer
}

#AWSReservedSSO_G00Master_27ae18acd6b2282c
################################################
/*
resource "aws_eks_access_entry" "sso_admin" {
  cluster_name      = aws_eks_cluster.EKS.name
  principal_arn     = local.sso_role_arn
  type              = "STANDARD"
}

resource "aws_eks_access_policy_association" "sso_admin_policy" {
  cluster_name  = aws_eks_cluster.EKS.name
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
  principal_arn = local.sso_role_arn

  access_scope {
    type = "cluster"
  }
}
*/
#################################################
resource "kubernetes_storage_class" "gp3" {
  metadata {
    name = "gp3"
    annotations = {
      "storageclass.kubernetes.io/is-default-class" = "true"
    }
  }
  storage_provisioner = "ebs.csi.aws.com"
  reclaim_policy         = "Delete" 
  allow_volume_expansion = false 
  volume_binding_mode    = "WaitForFirstConsumer" 
  parameters = {
    type = "gp3"
    fsType    = "ext4"  
    encrypted = "true" 
  }
  depends_on = [aws_eks_addon.Amazon-EBS-CSI-Driver]
}

resource "kubernetes_annotations" "gp2" {
  api_version = "storage.k8s.io/v1"
  kind        = "StorageClass"
  metadata {
    name = "gp2"
  }
  annotations = {
    "storageclass.kubernetes.io/is-default-class" = "false" 
  }
  force = true
  depends_on = [kubernetes_storage_class.gp3] 
}

#################################NodeGroup###########################

resource "aws_eks_node_group" "node-group" {
  cluster_name    = aws_eks_cluster.EKS.name
  node_group_name = "node-group_${var.project_name.name}"
  node_role_arn   = aws_iam_role.NodeGroup_role.arn
  subnet_ids      = [
      aws_subnet.private_subnet1.id,
      aws_subnet.private_subnet2[0].id
    ]

  launch_template {
    name    = aws_launch_template.eks_nodes.name
    version = aws_launch_template.eks_nodes.latest_version
  }

  capacity_type = "ON_DEMAND"
  instance_types = [var.config_node-group.instance_types]
  
  scaling_config {
    desired_size = var.config_node-group.desired_size
    max_size     = var.config_node-group.max_size
    min_size     = var.config_node-group.min_size
  }
/*
  update_config {
    #max_unavailable = var.config_node-group.max_unavailable
  }
*/
  depends_on = [
    aws_iam_role_policy_attachment.policy-AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.policy-AmazonEC2ContainerRegistryReadOnly,
    aws_eks_addon.Amazon-VPC-CNI,
  ]
}

#########################################################
resource "aws_launch_template" "eks_nodes" {
  name = "eks-launch-template"

  user_data = base64encode(<<-EOF
MIME-Version: 1.0
Content-Type: multipart/mixed; boundary="==MYBOUNDARY=="

--==MYBOUNDARY==
Content-Type: text/x-shellscript; charset="us-ascii"

#!/bin/bash
/etc/eks/bootstrap.sh ${aws_eks_cluster.EKS.name} --kubelet-extra-args "--max-pods=110"

--==MYBOUNDARY==--
EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "node-group-Terraform"
    }
  }
}

#################################Roles###########################
resource "aws_iam_role" "EKS_role" {
  name = "EKS_role_${var.project_name.name}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "eks.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    Project = var.project_name.name
  }
}

resource "aws_iam_role_policy_attachment" "policy-AmazonEKSClusterPolicy" {
  role       = aws_iam_role.EKS_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role_policy_attachment" "policy-AmazonEKSBlockStoragePolicy" {
  role       = aws_iam_role.EKS_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSBlockStoragePolicy"
}

resource "aws_iam_role_policy_attachment" "policy-AmazonEKSComputePolicy" {
  role       = aws_iam_role.EKS_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSComputePolicy"
}

resource "aws_iam_role_policy_attachment" "policy-AmazonEKSLoadBalancingPolicy" {
  role       = aws_iam_role.EKS_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSLoadBalancingPolicy"
}

resource "aws_iam_role_policy_attachment" "policy-AmazonEKSNetworkingPolicy" {
  role       = aws_iam_role.EKS_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSNetworkingPolicy"
}

###########################################################
resource "aws_iam_role" "NodeGroup_role" {
  name = "NodeGroup_role_${var.project_name.name}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
      }
    }
  ]
  })

  tags = {
    Project = var.project_name.name
  }
}

resource "aws_iam_role_policy_attachment" "policy-AmazonEKSWorkerNodePolicy" {
  role       = aws_iam_role.NodeGroup_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "policy-AmazonEC2ContainerRegistryReadOnly" {
  role       = aws_iam_role.NodeGroup_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

###########################################################
resource "aws_iam_role" "AmazonRoute53FullAccess_role" {
  name = "AmazonRoute53FullAccess_role_${var.project_name.name}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.OIDC_Provider_EKS.arn
      }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(aws_eks_cluster.EKS.identity[0].oidc[0].issuer, "https://", "")}:sub" : "system:serviceaccount:kube-system:external-dns"
          }
        }
      }
    ]
  })

  tags = {
    Project = var.project_name.name
  }
}
resource "aws_iam_role_policy_attachment" "policy-AmazonRoute53FullAccess" {
  role       = aws_iam_role.AmazonRoute53FullAccess_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRoute53FullAccess"
}
###########################################################
resource "aws_iam_role" "AmazonEBSCSIDriverPolicy_role" {
  name = "AmazonEBSCSIDriverPolicy_role_${var.project_name.name}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.OIDC_Provider_EKS.arn
      }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(aws_eks_cluster.EKS.identity[0].oidc[0].issuer, "https://", "")}:sub" : "system:serviceaccount:kube-system:ebs-csi-controller-sa"
          }
        }
      }
    ]
  })

  tags = {
    Project = var.project_name.name
  }
}
resource "aws_iam_role_policy_attachment" "policy-AmazonEBSCSIDriverPolicy" {
  role       = aws_iam_role.AmazonEBSCSIDriverPolicy_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}

###########################################################
resource "aws_iam_role" "AmazonEKS_CNI_Policy_role" {
  name = "AmazonEKS_CNI_Policy_role_${var.project_name.name}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.OIDC_Provider_EKS.arn
      }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(aws_eks_cluster.EKS.identity[0].oidc[0].issuer, "https://", "")}:sub" : "system:serviceaccount:kube-system:aws-node"
          }
        }
      }
    ]
  })

  tags = {
    Project = var.project_name.name
  }
}
resource "aws_iam_role_policy_attachment" "policy-AmazonEKS_CNI_Policy" {
  role       = aws_iam_role.AmazonEKS_CNI_Policy_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

###############################Policy########################
resource "aws_iam_policy" "AWSLoadBalancerControllerIAMPolicy" {
  name= "AWSLoadBalancerControllerIAMPolicy_${var.project_name.name}"
  path= "/"
  description = "My ALB policy"

  policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "iam:CreateServiceLinkedRole"
            ],
            "Resource": "*",
            "Condition": {
                "StringEquals": {
                    "iam:AWSServiceName": "elasticloadbalancing.amazonaws.com"
                }
            }
        },
        {
            "Effect": "Allow",
            "Action": [
                "ec2:DescribeRouteTables",
                "ec2:DescribeAccountAttributes",
                "ec2:DescribeAddresses",
                "ec2:DescribeAvailabilityZones",
                "ec2:DescribeInternetGateways",
                "ec2:DescribeVpcs",
                "ec2:DescribeVpcPeeringConnections",
                "ec2:DescribeSubnets",
                "ec2:DescribeSecurityGroups",
                "ec2:DescribeInstances",
                "ec2:DescribeNetworkInterfaces",
                "ec2:DescribeTags",
                "ec2:GetCoipPoolUsage",
                "ec2:DescribeCoipPools",
                "elasticloadbalancing:DescribeLoadBalancers",
                "elasticloadbalancing:DescribeLoadBalancerAttributes",
                "elasticloadbalancing:DescribeListeners",
                "elasticloadbalancing:DescribeListenerCertificates",
                "elasticloadbalancing:DescribeSSLPolicies",
                "elasticloadbalancing:DescribeRules",
                "elasticloadbalancing:DescribeTargetGroups",
                "elasticloadbalancing:DescribeTargetGroupAttributes",
                "elasticloadbalancing:DescribeTargetHealth",
                "elasticloadbalancing:DescribeTags",
                "elasticloadbalancing:DescribeTrustStores"
            ],
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "cognito-idp:DescribeUserPoolClient",
                "acm:ListCertificates",
                "acm:DescribeCertificate",
                "iam:ListServerCertificates",
                "iam:GetServerCertificate",
                "waf-regional:GetWebACL",
                "waf-regional:GetWebACLForResource",
                "waf-regional:AssociateWebACL",
                "waf-regional:DisassociateWebACL",
                "wafv2:GetWebACL",
                "wafv2:GetWebACLForResource",
                "wafv2:AssociateWebACL",
                "wafv2:DisassociateWebACL",
                "shield:GetSubscriptionState",
                "shield:DescribeProtection",
                "shield:CreateProtection",
                "shield:DeleteProtection"
            ],
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "ec2:AuthorizeSecurityGroupIngress",
                "ec2:RevokeSecurityGroupIngress"
            ],
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "ec2:CreateSecurityGroup"
            ],
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "ec2:CreateTags"
            ],
            "Resource": "arn:aws:ec2:*:*:security-group/*",
            "Condition": {
                "StringEquals": {
                    "ec2:CreateAction": "CreateSecurityGroup"
                },
                "Null": {
                    "aws:RequestTag/elbv2.k8s.aws/cluster": "false"
                }
            }
        },
        {
            "Effect": "Allow",
            "Action": [
                "ec2:CreateTags",
                "ec2:DeleteTags"
            ],
            "Resource": "arn:aws:ec2:*:*:security-group/*",
            "Condition": {
                "Null": {
                    "aws:RequestTag/elbv2.k8s.aws/cluster": "true",
                    "aws:ResourceTag/elbv2.k8s.aws/cluster": "false"
                }
            }
        },
        {
            "Effect": "Allow",
            "Action": [
                "ec2:AuthorizeSecurityGroupIngress",
                "ec2:RevokeSecurityGroupIngress",
                "ec2:DeleteSecurityGroup"
            ],
            "Resource": "*",
            "Condition": {
                "Null": {
                    "aws:ResourceTag/elbv2.k8s.aws/cluster": "false"
                }
            }
        },
        {
            "Effect": "Allow",
            "Action": [
                "elasticloadbalancing:CreateLoadBalancer",
                "elasticloadbalancing:CreateTargetGroup"
            ],
            "Resource": "*",
            "Condition": {
                "Null": {
                    "aws:RequestTag/elbv2.k8s.aws/cluster": "false"
                }
            }
        },
        {
            "Effect": "Allow",
            "Action": [
                "elasticloadbalancing:CreateListener",
                "elasticloadbalancing:DeleteListener",
                "elasticloadbalancing:CreateRule",
                "elasticloadbalancing:DeleteRule"
            ],
            "Resource": "*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "elasticloadbalancing:AddTags",
                "elasticloadbalancing:RemoveTags"
            ],
            "Resource": [
                "arn:aws:elasticloadbalancing:*:*:targetgroup/*/*",
                "arn:aws:elasticloadbalancing:*:*:loadbalancer/net/*/*",
                "arn:aws:elasticloadbalancing:*:*:loadbalancer/app/*/*"
            ],
            "Condition": {
                "Null": {
                    "aws:RequestTag/elbv2.k8s.aws/cluster": "true",
                    "aws:ResourceTag/elbv2.k8s.aws/cluster": "false"
                }
            }
        },
        {
            "Effect": "Allow",
            "Action": [
                "elasticloadbalancing:AddTags",
                "elasticloadbalancing:RemoveTags"
            ],
            "Resource": [
                "arn:aws:elasticloadbalancing:*:*:listener/net/*/*/*",
                "arn:aws:elasticloadbalancing:*:*:listener/app/*/*/*",
                "arn:aws:elasticloadbalancing:*:*:listener-rule/net/*/*/*",
                "arn:aws:elasticloadbalancing:*:*:listener-rule/app/*/*/*"
            ]
        },
        {
            "Effect": "Allow",
            "Action": [
                "elasticloadbalancing:ModifyLoadBalancerAttributes",
                "elasticloadbalancing:SetIpAddressType",
                "elasticloadbalancing:SetSecurityGroups",
                "elasticloadbalancing:SetSubnets",
                "elasticloadbalancing:DeleteLoadBalancer",
                "elasticloadbalancing:ModifyTargetGroup",
                "elasticloadbalancing:ModifyTargetGroupAttributes",
                "elasticloadbalancing:DeleteTargetGroup"
            ],
            "Resource": "*",
            "Condition": {
                "Null": {
                    "aws:ResourceTag/elbv2.k8s.aws/cluster": "false"
                }
            }
        },
        {
            "Effect": "Allow",
            "Action": [
                "elasticloadbalancing:AddTags"
            ],
            "Resource": [
                "arn:aws:elasticloadbalancing:*:*:targetgroup/*/*",
                "arn:aws:elasticloadbalancing:*:*:loadbalancer/net/*/*",
                "arn:aws:elasticloadbalancing:*:*:loadbalancer/app/*/*"
            ],
            "Condition": {
                "StringEquals": {
                    "elasticloadbalancing:CreateAction": [
                        "CreateTargetGroup",
                        "CreateLoadBalancer"
                    ]
                },
                "Null": {
                    "aws:RequestTag/elbv2.k8s.aws/cluster": "false"
                }
            }
        },
        {
            "Effect": "Allow",
            "Action": [
                "elasticloadbalancing:RegisterTargets",
                "elasticloadbalancing:DeregisterTargets"
            ],
            "Resource": "arn:aws:elasticloadbalancing:*:*:targetgroup/*/*"
        },
        {
            "Effect": "Allow",
            "Action": [
                "elasticloadbalancing:SetWebAcl",
                "elasticloadbalancing:ModifyListener",
                "elasticloadbalancing:AddListenerCertificates",
                "elasticloadbalancing:RemoveListenerCertificates",
                "elasticloadbalancing:ModifyRule"
            ],
            "Resource": "*"
        }
    ]
    
  })
}

#################ADDONS#################
resource "aws_eks_addon" "Amazon-EBS-CSI-Driver" {
  cluster_name = aws_eks_cluster.EKS.name
  addon_name   = "aws-ebs-csi-driver"
  resolve_conflicts_on_update = "OVERWRITE"
  service_account_role_arn = aws_iam_role.AmazonEBSCSIDriverPolicy_role.arn
  depends_on = [
    aws_iam_role_policy_attachment.policy-AmazonEBSCSIDriverPolicy,
  ]
}

resource "aws_eks_addon" "Metrics-Server" {
  cluster_name = aws_eks_cluster.EKS.name
  addon_name   = "metrics-server" 
  resolve_conflicts_on_update = "OVERWRITE"
}

resource "aws_eks_addon" "Amazon-EKS-Pod-Identity-Agent" {
  cluster_name = aws_eks_cluster.EKS.name
  addon_name   = "eks-pod-identity-agent"
  resolve_conflicts_on_update = "OVERWRITE"
}

resource "aws_eks_addon" "Amazon-VPC-CNI" {
  cluster_name = aws_eks_cluster.EKS.name
  addon_name   = "vpc-cni"
  resolve_conflicts_on_update = "OVERWRITE"
  service_account_role_arn = aws_iam_role.AmazonEKS_CNI_Policy_role.arn

  configuration_values = jsonencode({
    env = {
      ENABLE_PREFIX_DELEGATION = "true"
      WARM_PREFIX_TARGET       = "1"
    }
  })

  depends_on = [
    aws_iam_role_policy_attachment.policy-AmazonEKS_CNI_Policy,
  ]
}


resource "aws_eks_addon" "kube-proxy" {
  cluster_name = aws_eks_cluster.EKS.name
  addon_name   = "kube-proxy"
  resolve_conflicts_on_update = "OVERWRITE"
}

resource "aws_eks_addon" "External-DNS" {
  cluster_name = aws_eks_cluster.EKS.name
  addon_name   = "external-dns"
  resolve_conflicts_on_update = "OVERWRITE"
  service_account_role_arn = aws_iam_role.AmazonRoute53FullAccess_role.arn
  depends_on = [
    aws_iam_role_policy_attachment.policy-AmazonRoute53FullAccess,
    helm_release.aws_alb,
  ]
}

resource "aws_eks_addon" "CoreDNS" {
  cluster_name = aws_eks_cluster.EKS.name
  addon_name   = "coredns"
  resolve_conflicts_on_update = "OVERWRITE"
}

resource "aws_eks_addon" "Node-monitoring-agent" {
  cluster_name = aws_eks_cluster.EKS.name
  addon_name   = "eks-node-monitoring-agent"
  resolve_conflicts_on_update = "OVERWRITE"
} 

#################ALB#################
resource "aws_iam_role" "alb_role" {
  name = "AmazonEKSLoadBalancerControllerRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRoleWithWebIdentity"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${local.oidc_url}"
        }
        Condition = {
          StringEquals = {
            "${local.oidc_url}:sub": "system:serviceaccount:kube-system:aws-load-balancer-controller",
            "${local.oidc_url}:aud": "sts.amazonaws.com"
          }
        }
      },
    ]
  })

  tags = {
    Project = "Terraform-EKS"
  }
  depends_on = [
    aws_eks_cluster.EKS,
  ]
}

resource "aws_iam_role_policy_attachment" "policy-AWSLoadBalancerControllerIAMPolicy" {
  role       = aws_iam_role.alb_role.name
  policy_arn = aws_iam_policy.AWSLoadBalancerControllerIAMPolicy.arn
   depends_on = [
    aws_eks_cluster.EKS,
  ]
}

resource "kubernetes_service_account" "alb_sa" {
  metadata {
    name      = "aws-load-balancer-controller"
    namespace = "kube-system"
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.alb_role.arn
    }
  }
   depends_on = [
    aws_eks_cluster.EKS,
  ]
}

resource "helm_release" "aws_alb" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  namespace  = "kube-system"

  
  set {
    name  = "clusterName"
    value = aws_eks_cluster.EKS.name
  }

  set {
    name  = "serviceAccount.create"
    value = "false"
  }

  set {
    name  = "serviceAccount.name"
    value = kubernetes_service_account.alb_sa.metadata[0].name
  }

  set {
    name  = "region"
    value = var.project_name.availability_zone
  }

  set {
    name  = "vpcId"
    value = aws_vpc.main.id
  }

  
  depends_on = [
    kubernetes_service_account.alb_sa,
    aws_iam_role_policy_attachment.policy-AWSLoadBalancerControllerIAMPolicy,
    aws_eks_addon.Amazon-VPC-CNI,
    aws_eks_addon.Amazon-EBS-CSI-Driver,
    aws_eks_addon.Metrics-Server,
    aws_eks_addon.Amazon-EKS-Pod-Identity-Agent,
    aws_eks_addon.kube-proxy,
    aws_eks_addon.CoreDNS,
    aws_eks_addon.Node-monitoring-agent 
  ]
}

###########################RDS#####################################
resource "aws_db_instance" "RDS-db"{
  allocated_storage                      = var.config_RDS-db.allocated_storage
  engine                                 = "postgres"
  engine_version                         = "18.3"
  instance_class                         = var.config_RDS-db.instance_class #
  username                               = "${var.project_name.name}_rds_user"  #
  password                               = "${var.project_name.name}_rds_password" #
  parameter_group_name                   = "default.postgres18"
  availability_zone                      = "${var.project_name.availability_zone}b"
  skip_final_snapshot                    = true
  identifier                             = var.project_name.name #
  engine_lifecycle_support               = "open-source-rds-extended-support-disabled"
  storage_type                           = "gp3"
  performance_insights_enabled          = true
  performance_insights_retention_period = 7
}

