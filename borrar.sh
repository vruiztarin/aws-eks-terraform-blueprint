#!/bin/bash

echo "--- Iniciando limpieza previa del estado de Terraform ---"

terraform state rm kubernetes_storage_class.gp3 || true
terraform state rm kubernetes_annotations.gp2 || true
terraform state rm kubernetes_service_account.alb_sa || true
terraform state rm helm_release.aws_alb || true

echo "--- Estado limpio. Iniciando terraform destroy ---"

terraform destroy -auto-approve -var-file="mi_despliegue.tfvars"