# CI/CD Practice Project

A small Flask service and an end-to-end practice path for Git, Jenkins, Docker, SonarQube, AWS ECR/EKS, Kubernetes, Helm, and Argo CD.

## Repository layout

```text
cicd-practice/
├── app/                         # Flask service, dependencies, and tests
├── argocd/                      # Argo CD Application (GitOps deployment)
├── helm/cicd-practice/           # Reusable Helm chart
├── infra/terraform/              # Optional AWS ECR + EKS infrastructure
├── jenkins/                      # Jenkins plugin checklist
├── Dockerfile
├── Jenkinsfile                   # Test, scan, build, and publish pipeline
├── compose.yaml                  # Local app and optional SonarQube stack
└── sonar-project.properties
```

## Prerequisites

- Git, Python 3.10+, Docker with Compose, and (for deployment) Helm and `kubectl`.
- Jenkins with a Linux agent that has Python 3, Docker CLI/daemon access, AWS CLI v2, and SonarScanner CLI.
- An AWS account only if you choose the cloud path. Terraform and AWS CLI are not needed for local development.

Do not commit AWS keys, SonarQube tokens, kubeconfigs, Terraform state, or `.env` files. Prefer an IAM role for the Jenkins agent. The Terraform example uses public EKS worker subnets to avoid NAT gateway charges, restricts the public Kubernetes API to CIDRs you specify, and still incurs AWS charges while running.

## 1. Run and test locally

From this directory:

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
py -m pip install -r app\requirements-dev.txt
py -m pytest --junitxml=junit.xml --cov=app --cov-report=xml:coverage.xml
docker compose up --build -d app
Invoke-RestMethod http://localhost:8080/health
docker compose down
```

The service responds at `http://localhost:8080/` and `http://localhost:8080/health`.
On macOS/Linux, use `python3` and `source .venv/bin/activate`; the remaining commands are the same.

## 2. Run SonarQube locally

The quality profile in Compose starts SonarQube Community Build and its PostgreSQL database. It needs several GB of memory. On Docker Desktop/WSL2, ensure the Linux VM has enough memory and `vm.max_map_count` meets SonarQube's requirements.

```powershell
docker compose --profile quality up -d sonarqube db
```

Open `http://localhost:9000`, complete the first-run setup, and create a project with key `cicd-practice`. To scan locally, install SonarScanner CLI, set `SONAR_TOKEN` in your shell, then run:

```powershell
sonar-scanner -Dsonar.token=$env:SONAR_TOKEN
```

Do not put the token in this repository. The Jenkins quality-gate stage also needs a SonarQube webhook pointing to `https://<JENKINS_URL>/sonarqube-webhook/`.

## 3. Create the Git repository

```powershell
git init
git add .
git commit -m "Add CI/CD practice project"
git branch -M main
```

Add your own Git remote and push `main` before configuring a Jenkins Multibranch Pipeline. The Argo CD Application also needs the URL of this repository.

## 4. Configure Jenkins

Install the plugins listed in [`jenkins/plugins.txt`](jenkins/plugins.txt). Configure a SonarQube server in Jenkins with the name `sonarqube`, install/configure SonarScanner on the build agent, and create a Multibranch Pipeline pointing to this repository.

The agent must be able to run the tools listed under prerequisites. Give it an AWS IAM role with permission to authenticate to ECR and push to the `cicd-practice` repository; the account-scoped example policy is in [`infra/aws/jenkins-ecr-push-policy.json`](infra/aws/jenkins-ecr-push-policy.json). Replace its account ID and region before attaching it. The AWS account ID is read from the role at runtime. Avoid long-lived access keys. The Jenkinsfile runs tests and analysis on branches, and only publishes an image from `main`. It tags images with the short Git commit SHA.

## 5. Optional AWS infrastructure

The Terraform in `infra/terraform` creates an ECR repository and a small EKS cluster in public subnets, with no NAT gateway. Running EKS and EC2 incurs charges even when the sample app is idle. Use a disposable AWS account or sandbox, not a production account; the Terraform caller needs permissions to create VPC, EKS, EC2, IAM, and ECR resources. Review the Terraform before applying it, choose an AWS region and a current supported EKS version, and set your public IP/CIDR (for example, `198.51.100.25/32`) for the cluster API allowlist.

```powershell
cd infra\terraform
terraform init
terraform plan -var 'cluster_endpoint_public_access_cidrs=["YOUR_PUBLIC_IP/32"]'
terraform apply -var 'cluster_endpoint_public_access_cidrs=["YOUR_PUBLIC_IP/32"]'
```

Replace `YOUR_PUBLIC_IP` with your real public IPv4 address before running; the example above is documentation-only. Terraform requires AWS credentials from the standard AWS provider chain, such as an AWS CLI profile. The EKS cluster creator is granted cluster-admin access. After apply:

```powershell
aws eks update-kubeconfig --region us-east-1 --name cicd-practice
kubectl get nodes
```

Use the Terraform output `ecr_repository_url` to configure the Jenkins image repository and the Helm/Argo CD image repository. Set the AWS region with Terraform's `aws_region` variable and the Jenkins job's `AWS_REGION` parameter to the same value.

When finished, remove the cloud resources to stop ongoing charges:

```powershell
terraform destroy -var 'cluster_endpoint_public_access_cidrs=["YOUR_PUBLIC_IP/32"]'
```

## 6. Deploy with Helm or Argo CD

For a direct Helm practice deployment, first push an image to ECR and replace the chart's `image.repository` and `image.tag` in `helm/cicd-practice/values.yaml` with the ECR URL and a tag that exists:

```powershell
helm upgrade --install cicd-practice .\helm\cicd-practice --namespace cicd-practice --create-namespace
kubectl get pods,service -n cicd-practice
kubectl port-forward -n cicd-practice service/cicd-practice 8080:80
```

For GitOps, edit `argocd/application.yaml` and replace `repoURL`, the image repository, and image tag. Install Argo CD in the cluster, then apply the Application:

```powershell
kubectl create namespace argocd
helm repo add argo https://argoproj.github.io/argo-helm
helm upgrade --install argocd argo/argo-cd --namespace argocd
kubectl apply -f .\argocd\application.yaml
```

Commit changes to the Helm/Argo CD configuration. Argo CD observes Git and reconciles the desired release; Jenkins deliberately publishes images but does not modify or deploy from the cluster. For the next release, update the Git-tracked image tag to the new commit SHA and let Argo CD sync it.

## Learning sequence

1. Change the health response and add a test; run pytest.
2. Commit and push the change; watch Jenkins test and scan the branch.
3. Merge to `main`; inspect the immutable commit-tagged ECR image.
4. Update the Helm image tag in Git; watch Argo CD reconcile the release.
5. Use Helm rollback and Git revert to compare imperative and GitOps recovery.
6. Destroy the AWS infrastructure when finished.
