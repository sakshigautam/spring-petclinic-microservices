# AWS EKS deployment

This Terraform setup creates an environment-specific VPC, EKS cluster with a managed node group, and Kubernetes Deployments and Services for the PetClinic microservices. The API Gateway is exposed through an internet-facing Network Load Balancer; the other services are cluster-internal.

The Kubernetes module deploys the eight core PetClinic services. Zipkin, Grafana, and Prometheus from the local Docker Compose setup are not included.

## Layout

- `modules/eks`: VPC, NAT gateway(s), EKS control plane, and managed worker nodes.
- `modules/petclinic-app`: namespace, deployments, probes, and services.
- `environments/dev`, `environments/qat`, `environments/prod`: separate Terraform roots and state for each environment. Each has a `cluster` root and an `application` root so the Kubernetes provider is configured only after EKS exists.

## Prerequisites

- Terraform 1.5 or later, AWS CLI v2, and `kubectl`.
- AWS credentials configured for an identity with permission to create the VPC/EKS resources and administer the EKS cluster.
- A trusted public CIDR for the EKS API endpoint. The example uses a documentation-only IP; replace it before applying.

The default image repository is `springcommunity`, and the default image tag is `4.0.1`. Set a different repository/tag in the application's `terraform.tfvars` if you publish your own images.

## Configure and deploy

Run these commands from PowerShell at the repository root. Start with `dev`; use `qat` or `prod` in place of `dev` to deploy those environments. Before each environment's first run, copy both example variable files and edit their values:

```powershell
Copy-Item terraform\environments\dev\cluster\terraform.tfvars.example terraform\environments\dev\cluster\terraform.tfvars
Copy-Item terraform\environments\dev\application\terraform.tfvars.example terraform\environments\dev\application\terraform.tfvars
```

In the cluster `terraform.tfvars`, set `cluster_endpoint_public_access_cidrs` to your operator's public IP/CIDR, and set the region and availability zones you intend to use. The example AZs and CIDR ranges are starting values; ensure they are available and do not overlap your existing networks. The application variable file controls image repository/tag and per-service replica counts.

Deploy the cluster first:

```powershell
Set-Location terraform\environments\dev\cluster
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Configure `kubectl` for the newly created cluster, using the same region and cluster name from the cluster Terraform variables:

```powershell
aws eks update-kubeconfig --region us-east-1 --name petclinic-dev
kubectl get nodes
```

Then deploy the application:

```powershell
Set-Location ..\application
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
kubectl get pods,services -n petclinic
```

The API Gateway's external hostname appears after the load balancer finishes provisioning:

```powershell
kubectl get service api-gateway -n petclinic
```

The application uses the existing Docker-profile service names (`config-server`, `discovery-server`) for in-cluster config and discovery. EKS worker nodes are in private subnets; public ingress is only through the API Gateway load balancer. The gateway is exposed over HTTP; configure TLS and your production ingress/domain strategy before exposing production traffic. The `dev` and `qat` environments use one NAT gateway to reduce cost; `prod` uses one per AZ for better availability.

## Optional GenAI credentials

The GenAI Deployment reads optional `OPENAI_API_KEY`, `AZURE_OPENAI_KEY`, and `AZURE_OPENAI_ENDPOINT` keys from the Kubernetes Secret named `petclinic-genai-credentials` by default. Create that Secret in the `petclinic` namespace using your organization's approved secret-handling process, then restart the deployment so it reads the new values:

```powershell
kubectl rollout restart deployment/genai-service -n petclinic
```

Terraform does not manage or store provider credentials. Change the Secret name with `genai_secret_name` in the application variables if required.

## Cleanup

Destroy the application resources before destroying the EKS cluster:

```powershell
Set-Location terraform\environments\dev\application
terraform destroy
Set-Location ..\cluster
terraform destroy
```

Repeat with each environment you want to remove. AWS resources such as NAT gateways, EKS control planes, worker nodes, and load balancers incur charges while they exist. For team/production use, configure a remote Terraform backend with locking and access controls before applying.
