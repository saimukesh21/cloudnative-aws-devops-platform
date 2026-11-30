# CloudNative Application Delivery Platform
### End-to-End AWS DevOps | Infrastructure as Code | CI/CD | Kubernetes | Monitoring

![AWS](https://img.shields.io/badge/Cloud-AWS-orange)
![Terraform](https://img.shields.io/badge/IaC-Terraform-purple)
![Docker](https://img.shields.io/badge/Container-Docker-blue)
![Kubernetes](https://img.shields.io/badge/Orchestration-Amazon%20EKS-blue)
![Jenkins](https://img.shields.io/badge/CI%2FCD-Jenkins-red)
![Monitoring](https://img.shields.io/badge/Monitoring-Prometheus%20%7C%20Grafana-orange)

## 1. Project Overview

The **CloudNative Application Delivery Platform** is an end-to-end AWS cloud and DevOps project designed to automate the build, testing, security scanning, containerization, and deployment of a Spring Boot application.

The platform uses Infrastructure as Code to provision AWS infrastructure, Jenkins to automate the CI/CD lifecycle, Docker to package the application, Amazon ECR to store container images, and Amazon EKS to orchestrate application deployment.

Amazon RDS provides persistent database storage, while Prometheus and Grafana provide application and infrastructure monitoring.

The primary objective is to establish a repeatable, secure, and automated application delivery workflow using industry-standard AWS and DevOps tools.

## 2. Architecture

### High-Level Architecture

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B --> C[Jenkins CI/CD Pipeline]

    C --> D[Maven Build and Tests]
    D --> E[SonarQube Analysis]
    E --> F[Quality Gate]
    F --> G[Docker Build]
    G --> H[Trivy Security Scan]
    H --> I[Amazon ECR]

    I --> J[Helm Deployment]
    J --> K[Amazon EKS]

    K --> L[Product API Pods]
    L --> M[Amazon RDS MySQL]

    K --> N[Application Load Balancer]
    N --> O[External Application Access]

    L --> P[Prometheus]
    P --> Q[Grafana Dashboard]

    R[Terraform] --> S[AWS Infrastructure]
    S --> K
    S --> I
    S --> M
```

### Application Delivery Flow

1. Developer pushes application changes to GitHub.
2. Jenkins automatically detects the repository changes.
3. Maven builds the Spring Boot application.
4. Unit tests execute and validate application functionality.
5. SonarQube performs static code analysis.
6. The pipeline evaluates the SonarQube Quality Gate.
7. Docker builds the application image.
8. Trivy scans the image for vulnerabilities.
9. The approved image is pushed to Amazon ECR.
10. Jenkins uses Helm to deploy the new image to Amazon EKS.
11. Kubernetes performs a rolling update.
12. The application is exposed through an AWS Application Load Balancer.

## 3. Technology Stack

| Category | Technologies |
|---|---|
| Cloud Platform | AWS |
| Infrastructure as Code | Terraform |
| Source Code Management | Git, GitHub |
| CI/CD | Jenkins |
| Build Automation | Maven |
| Code Quality | SonarQube |
| Containerization | Docker |
| Container Security | Trivy |
| Container Registry | Amazon ECR |
| Container Orchestration | Amazon EKS |
| Deployment Management | Helm |
| Database | Amazon RDS MySQL |
| Load Balancing | AWS Application Load Balancer |
| Monitoring | Prometheus |
| Visualization | Grafana |
| Application | Java, Spring Boot |
| Operating System | Linux, Windows |

## 4. AWS Infrastructure

The platform uses the following AWS services:

| AWS Service | Purpose |
|---|---|
| Amazon VPC | Isolated cloud networking |
| Public Subnets | Public-facing infrastructure and load balancer networking |
| Private Subnets | Private networking for database resources |
| Internet Gateway | Internet connectivity |
| Amazon EKS | Kubernetes cluster management |
| EC2 | Kubernetes worker nodes |
| Amazon ECR | Container image storage |
| Amazon RDS | Managed MySQL database |
| IAM | Identity and access management |
| Elastic Load Balancing | Application traffic distribution |
| AWS Secrets Manager | RDS master credential management |
| EBS | Kubernetes-related block storage capabilities |

### Network Architecture

The VPC uses the CIDR range:

`10.0.0.0/16`

Subnets:

- Public Subnet 1: `10.0.1.0/24`
- Public Subnet 2: `10.0.2.0/24`
- Private Subnet 1: `10.0.11.0/24`
- Private Subnet 2: `10.0.12.0/24`

An Internet Gateway provides public network connectivity.

The RDS database is configured as private and is not directly exposed to the internet.

The current environment uses a single-node-group configuration to keep infrastructure costs controlled.

## 5. Infrastructure as Code – Terraform

Terraform manages the AWS infrastructure through reusable modules.

Project structure:

```text
terraform/
│
├── main.tf
├── variables.tf
├── outputs.tf
├── .terraform.lock.hcl
│
├── vpc/
│   └── main.tf
│
├── eks/
│   ├── main.tf
│   └── variables.tf
│
├── ecr/
│
├── iam/
│   ├── main.tf
│   └── jenkins.tf
│
└── rds/
    └── main.tf
```

Terraform responsibilities:

- Create and manage VPC networking.
- Configure public and private subnets.
- Configure Internet Gateway and route tables.
- Create IAM roles and policies.
- Provision Amazon EKS infrastructure.
- Configure EKS Pod Identity for the AWS Load Balancer Controller.
- Manage the Amazon ECR repository.
- Manage Amazon RDS configuration.
- Export infrastructure outputs.

### Terraform Workflow

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
```

Review the execution plan before applying infrastructure changes.

**Important:** The current RDS Terraform module references an existing DB subnet group and security group. Those dependencies must exist in the target AWS environment.

## 6. CI/CD Pipeline – Jenkins

Jenkins automates the application delivery lifecycle.

### Pipeline Stages

| Stage | Description |
|---|---|
| Checkout | Retrieves source code from GitHub |
| AWS Credential Test | Validates AWS access |
| Build | Builds the Spring Boot application |
| Unit Tests | Executes automated tests |
| SonarQube Analysis | Analyzes code quality |
| Quality Gate | Validates quality conditions |
| Docker Build | Creates the container image |
| Trivy Security Scan | Scans the image for vulnerabilities |
| ECR Push | Pushes the image to Amazon ECR |
| Deploy to EKS | Deploys the application using Helm |
| Docker Verify | Performs container verification |

### Pipeline Benefits

- Automated application builds.
- Consistent testing.
- Automated quality checks.
- Container vulnerability scanning.
- Automated image publishing.
- Automated Kubernetes deployment.
- Reduced manual deployment activities.

## 7. Containerization – Docker

Docker packages the Spring Boot application and its runtime dependencies into a portable container image.

The image is tagged using the Jenkins build number.

Example:

```text
396288590846.dkr.ecr.ap-south-1.amazonaws.com/product-api:28
```

Amazon ECR stores the application images and provides the registry used by Amazon EKS.

## 8. Kubernetes Deployment – Amazon EKS

Amazon EKS hosts the containerized Product API application.

Kubernetes resources include:

- Deployment
- Pods
- Services
- Ingress
- ConfigMaps
- Secrets
- Role and RoleBinding

The application deployment is managed using Helm.

### Helm Responsibilities

- Manage Kubernetes deployment templates.
- Configure container image repositories and tags.
- Configure application replicas.
- Configure database environment variables.
- Manage application service configuration.
- Support repeatable application upgrades.

### Application Availability

The AWS Load Balancer Controller manages the Kubernetes Ingress integration with an AWS Application Load Balancer.

The ALB provides external HTTP access to the application.

## 9. Database – Amazon RDS

Amazon RDS for MySQL provides persistent relational database storage.

Database configuration:

| Parameter | Configuration |
|---|---|
| Database Engine | MySQL |
| Database Name | productdb |
| Instance Class | db.t3.micro |
| Storage | 20 GB GP3 |
| Storage Encryption | Enabled |
| Public Access | Disabled |
| Multi-AZ | Disabled |
| Master Credentials | AWS Secrets Manager |

The Product API connects to RDS through environment variables supplied to the Kubernetes deployment.

The application uses H2 for local development and MySQL for the deployed environment.

Database persistence was tested across application pod replacement.

## 10. Monitoring – Prometheus and Grafana

The platform integrates Prometheus and Grafana for application monitoring and visualization.

### Prometheus

Prometheus collects metrics from:

- Prometheus server
- Product API application

The Product API exposes metrics through:

`/actuator/prometheus`

Scrape interval: 15 seconds.

### Grafana

Grafana provides a dashboard named:

**CloudNative AWS DevOps Monitoring**

The dashboard includes six monitoring panels:

1. Application health.
2. CPU usage.
3. JVM heap memory.
4. HTTP request rate.
5. HTTP response time.
6. Database active connections.

Grafana uses Prometheus as its data source.

Administrator credentials are supplied through a Kubernetes Secret rather than hard-coded in the deployment manifest.

## 11. Security Implementation

Security is integrated into the application delivery workflow.

### IAM Security

- Dedicated Jenkins IAM identity.
- Restricted ECR push permissions.
- EKS cluster description permissions.
- Dedicated Kubernetes deployment RBAC.
- EKS Pod Identity for the AWS Load Balancer Controller.

### Container Security

Trivy scans container images for operating-system and application dependency vulnerabilities.

The configured pipeline checks for HIGH and CRITICAL findings.

### Code Quality

SonarQube analyzes source code and evaluates the configured Quality Gate.

### Database Security

- Private RDS database.
- Encrypted database storage.
- AWS-managed database master credentials.
- Application credentials supplied through Kubernetes environment configuration.

## 12. Project Directory Structure

```text
cloudnative-aws-devops-platform/
│
├── application/
│   └── Spring Boot Product API
│
├── docker/
│   └── Dockerfile and container configuration
│
├── helm/
│   ├── aws-load-balancer-controller/
│   └── product-api/
│
├── jenkins/
│   └── Jenkinsfile
│
├── kubernetes/
│   └── jenkins-rbac.yaml
│
├── monitoring/
│   ├── grafana-deployment.yaml
│   └── prometheus/
│       ├── prometheus-deployment.yaml
│       └── prometheus.yml
│
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── vpc/
│   ├── eks/
│   ├── ecr/
│   ├── iam/
│   └── rds/
│
└── README.md
```

## 13. Validation and Project Results

The following results were verified in the deployed environment:

| Component | Result |
|---|---|
| Terraform Validation | Passed |
| Terraform Infrastructure Plan | No changes |
| Jenkins Pipeline Build #28 | SUCCESS |
| Maven Unit Tests | 9 passed |
| SonarQube Quality Gate | OK |
| Trivy HIGH/CRITICAL Findings | 0 |
| Docker Image Build | Successful |
| Amazon ECR Push | Successful |
| Helm Deployment | Successful |
| Amazon EKS Rollout | Successful |
| Product API Health Check | HTTP 200 |
| RDS Connectivity | Verified |
| Database Persistence | Verified |
| Prometheus Targets | Up |
| Grafana Dashboard | Configured and restored |

## 14. Deployment Prerequisites

Before reproducing the project, prepare:

- AWS account with the required permissions.
- AWS CLI.
- Terraform.
- Docker.
- kubectl.
- Helm.
- Java 17.
- Maven.
- Jenkins.
- SonarQube.
- Trivy.
- Git.

Configure AWS credentials securely and verify the selected AWS region.

Current deployment region:

`ap-south-1` – Mumbai

## 15. Deployment Workflow

The high-level deployment sequence is:

1. Configure AWS credentials.
2. Initialize and validate Terraform.
3. Provision or connect to the required AWS infrastructure.
4. Configure Kubernetes access using `aws eks update-kubeconfig`.
5. Configure Jenkins credentials and tools.
6. Configure SonarQube integration.
7. Configure the ECR repository and Kubernetes deployment permissions.
8. Configure the RDS application connection.
9. Install or configure the AWS Load Balancer Controller.
10. Deploy Prometheus and Grafana.
11. Execute the Jenkins pipeline.
12. Verify the application through the ALB endpoint.

Infrastructure changes must be reviewed before applying Terraform. Avoid committing credentials, Terraform state files, or secret values to GitHub.

## 16. Future Improvements

Potential enhancements include:

- Persistent Grafana and Prometheus storage.
- Automated backup and recovery.
- Centralized logging.
- Advanced Kubernetes autoscaling.
- Automated disaster recovery.
- HTTPS with AWS Certificate Manager.
- Enhanced deployment notifications.
- GitOps-based deployment management.

## 17. Repository

**GitHub:**  
https://github.com/saimukesh21/cloudnative-aws-devops-platform

**Active Branch:** `rebuild-v2`

---

## Conclusion

The CloudNative Application Delivery Platform demonstrates an end-to-end AWS DevOps workflow integrating Infrastructure as Code, continuous integration, automated testing, container security, container orchestration, database integration, and monitoring.

The project establishes a practical foundation for repeatable application delivery on AWS using Terraform, Jenkins, Docker, Amazon ECR, Amazon EKS, Helm, Amazon RDS, Prometheus, and Grafana.
## 18. Project Screenshots

The following screenshots provide visual evidence of the deployed platform and its CI/CD, infrastructure, and monitoring components.

| Component | Evidence |
|---|---|
| Jenkins CI/CD Pipeline | [View Jenkins Build Success](docs/screenshots/jenkins-build-success.png) |
| Amazon EKS Deployment | [View EKS Deployment](docs/screenshots/eks-deployment-success.png) |
| Amazon RDS Database | [View RDS Configuration](docs/screenshots/aws-rds-database.png) |
| Grafana Monitoring | [View Grafana Dashboard](docs/screenshots/grafana-monitoring.png) |
| SonarQube Code Quality | [View Quality Gate](docs/screenshots/sonarqube-quality-gate.png) |
| Amazon ECR Container Image | [View ECR Image](docs/screenshots/aws-ecr-image.png) |