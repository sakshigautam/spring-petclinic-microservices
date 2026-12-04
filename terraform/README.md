# PetClinic on AWS EKS

Terraform creates the AWS infrastructure. Kubernetes resources are plain YAML applied with `kubectl`—there is no Terraform application module or Kustomize.

```text
terraform/
  modules/eks/                         # Reusable VPC, EKS, and worker-node module
  environments/{dev,qat,prod}/cluster/ # One Terraform root and state per cluster
kubernetes/
  shared/services.yaml                 # Namespace and Services used in every environment
  environments/{dev,qat,prod}/deployments.yaml
```

The shared file defines the namespace and services. Each environment's deployment file defines its eight application Deployments and replica counts. To change an image, edit its image in the relevant deployment file.

## Prerequisites

- Terraform 1.5 or later, AWS CLI v2, `kubectl`, and a configured AWS identity with permission to create EKS resources.
- A trusted public CIDR for the EKS API endpoint. Replace `203.0.113.10/32` in the example before applying.

## Deploy

Run these PowerShell commands from the repository root. Replace `dev` with `qat` or `prod` as needed.

Copy and edit the cluster settings:

```powershell
Copy-Item terraform\environments\dev\cluster\terraform.tfvars.example terraform\environments\dev\cluster\terraform.tfvars
```

Create the cluster:

```powershell
Set-Location terraform\environments\dev\cluster
terraform init
terraform validate
terraform plan
terraform apply
```

Configure `kubectl` using the region and cluster name in the cluster's `terraform.tfvars`, then apply the shared services and environment deployments:

```powershell
aws eks update-kubeconfig --region us-east-1 --name petclinic-dev
Set-Location ..\..\..\..
kubectl apply -f kubernetes\shared\services.yaml
kubectl apply -f kubernetes\environments\dev\deployments.yaml
kubectl get pods,services -n petclinic
```

The API Gateway's external hostname appears after its AWS load balancer finishes provisioning:

```powershell
kubectl get service api-gateway -n petclinic
```

The gateway is exposed over HTTP. Configure TLS and your production ingress/domain strategy before exposing production traffic. EKS worker nodes are in private subnets; public ingress is through the API Gateway load balancer. `dev` and `qat` use one NAT gateway to reduce cost; `prod` uses one per AZ for higher availability.

## Optional GenAI credentials

The GenAI Deployment reads optional `OPENAI_API_KEY`, `AZURE_OPENAI_KEY`, and `AZURE_OPENAI_ENDPOINT` keys from the Secret `petclinic-genai-credentials` in the `petclinic` namespace. Create it using your approved secret-handling process, then restart the deployment:

```powershell
kubectl rollout restart deployment/genai-service -n petclinic
```

## Cleanup

Delete the application resources before destroying the cluster:

```powershell
kubectl delete -f kubernetes\environments\dev\deployments.yaml
kubectl delete -f kubernetes\shared\services.yaml
Set-Location terraform\environments\dev\cluster
terraform destroy
```

Repeat with each environment you want to remove. AWS resources such as NAT gateways, EKS control planes, worker nodes, and load balancers incur charges while they exist. For team or production use, configure a remote Terraform backend with locking and access controls before applying.

If you previously deployed the application using the Terraform application root, migrate or remove its Terraform-managed state before managing those same resources with `kubectl`.
