# Guía de Despliegue con Terraform

Este documento detalla los pasos necesarios para desplegar y gestionar la infraestructura de manera correcta mediante Terraform y los scripts auxiliares provistos.

---

## 📋 Requisitos Previos y Configuración

### 1. Selección de Perfil / Usuario de AWS
1. Abra el archivo `providers.tf` y configure el parámetro `profile` con el nombre del perfil de AWS configurado en su equipo local.
2. Inicie sesión mediante AWS SSO ejecutando el siguiente comando en la terminal:

aws sso login --profile <TU_PERFIL>

---

## 🚀 Pasos para el Despliegue

### 1. Inicializar Terraform
Inicialice el directorio de trabajo de Terraform para descargar los proveedores y módulos necesarios:

terraform init


### 2. Configuración de Parámetros e Inicio del Despliegue
1. Ejecute el script interactivo de configuración:

./configurar.sh

Se le solicitará completar una serie de parámetros requeridos. Al finalizar, el script generará automáticamente el archivo `mi_despliegue.tfvars`. *(Si ocurre algún error durante la introducción de datos, puede revisar y editar manualmente este archivo).*

2. Verifique la compatibilidad y revise el plan de ejecución:

terraform plan -var-file='mi_despliegue.tfvars'


3. Aplique los cambios para iniciar el despliegue de la infraestructura:

terraform apply -var-file='mi_despliegue.tfvars'


---

## 🗑️ Eliminación de la Infraestructura

Para destruir todos los recursos aprovisionados por este despliegue, ejecute el script de borrado:

./borrar.sh


> ⚠️ **Advertencia Importante:**
> Este script únicamente eliminará los recursos gestionados y desplegados por Terraform. Si se han realizado modificaciones o creado recursos manualmente desde la consola de AWS (o la CLI), se pueden generar **dependencias no rastreadas** que impidan la eliminación correcta o completa de la infraestructura.
