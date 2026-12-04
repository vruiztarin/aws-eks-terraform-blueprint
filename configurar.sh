#!/bin/bash

REGIONES=(
  "eu-west-1 (Irlanda)"
  "eu-west-2 (Londres)"
  "eu-west-3 (París)"
  "eu-central-1 (Fráncfort)"
  "eu-south-2 (España)"
  "eu-north-1 (Estocolmo)" 
)

INSTANCIAS=(
  "t3.medium"
  "m6i.xlarge"
  "m6i.2xlarge" 
)

RDS=(
  "db.t4g.micro"
  "db.t4g.small"
  "db.t4g.medium" 
)

echo "--- Configuración de Variables  ---"
read -p "Introduce el nombre del Proyecto: " INPUT_NAME

PS3="Selecciona la región deseada (introduce el número): "
select REGION in "${REGIONES[@]}"; do
  if [ -n "$REGION" ]; then
    INPUT_ZONA=$(echo "$REGION" | awk '{print $1}')
    break
  else
    echo "Opción no válida, intenta de nuevo."
  fi
done

read -p "Introduce el usuaruio de AWS que vamos a utilizar: " INPUT_PROFILE
read -p "Introduce el rango de red IPv4 que vamos a utilizar: " INPUT_CIDR

while true; do
read -p "Numero de Subredes Publicas que se necesitan(2 o 3): " INPUT_NSUBREDESP
if [[ "$INPUT_NSUBREDESP" =~ ^[2-3]$ ]]; then
    break
  else
    echo "Opción no válida. Solo se permite 1, 2 o 3. Inténtalo de nuevo."
  fi
done

while true; do
read -p "Numero de Subredes Privadas que se necesitan(2 o 3): " INPUT_NSUBREDESPR
if [[ "$INPUT_NSUBREDESPR" =~ ^[2-3]$ ]]; then
    break
  else
    echo "Opción no válida. Solo se permite 1, 2 o 3. Inténtalo de nuevo."
  fi
done

PS3="Introduce el tipo de instancia para el Grupo de Nodos (introduce el número): "
select INSTANCIAS in "${INSTANCIAS[@]}"; do
  if [ -n "$INSTANCIAS" ]; then
    INPUT_NG=$(echo "$INSTANCIAS" | awk '{print $1}')
    break
  else
    echo "Opción no válida, intenta de nuevo."
  fi
done

read -p "Introduce el tamaño deseado para el Grupo de Nodos: " INPUT_DS
read -p "Introduce el tamaño  maximo para el Grupo de Nodos: " INPUT_MAS
read -p "Introduce el tamaño  minimo para el Grupo de Nodos: " INPUT_MIS

read -p "Introduce el tamaño  de la RDS: " INPUT_RDS_AG
PS3="Introduce el tipo de instancia para la RDS(introduce el número): "
select RDS in "${RDS[@]}"; do
  if [ -n "$RDS" ]; then
    INPUT_RDS=$(echo "$RDS" | awk '{print $1}')
    break
  else
    echo "Opción no válida, intenta de nuevo."
  fi
done


cat <<EOF > mi_despliegue.tfvars
project_name = {
  name       = "$INPUT_NAME"
  availability_zone       = "$INPUT_ZONA"
  profile = "$INPUT_PROFILE" 
}

config_VPC = {
  cidr_block = "$INPUT_CIDR"
  
}

nsubredesp = {
  count = $INPUT_NSUBREDESP
}

nsubredespr = {
  count = $INPUT_NSUBREDESPR
}


config_node-group = {
  instance_types = "$INPUT_NG"
  desired_size = $INPUT_DS
  max_size     = $INPUT_MAS
  min_size     = $INPUT_MIS
}

config_RDS-db = {
  allocated_storage = $INPUT_RDS_AG
  instance_class = "$INPUT_RDS"
}

EOF

terraform init
echo "------------------------------------------"
echo "Archivo 'mi_despliegue.tfvars' generado con éxito."
echo "Recuerda iniciar sesion en AWS con tu usuario con el comando: aws sso login --profile $INPUT_PROFILE"
echo "Puedes revisarlo con: cat mi_despliegue.tfvars"
echo "Si es correcto, ejecuta para revisar la planificación: terraform plan -var-file='mi_despliegue.tfvars'"
echo "Si es correcto, ejecuta para comenzar el despliegue: terraform apply -var-file='mi_despliegue.tfvars'"