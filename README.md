# AWS Infrastructure Lab

Personal project for experimenting with AWS infrastructure and deployment automation. The application is a small Python HTTP server, the infrastructure is the main focus.

## Progression

- **EC2 + Terraform:** Started with a single instance, then added a VPC, subnets, routing, security groups and IAM.
- **CI/CD:** Added GitHub Actions for Terraform checks, Docker builds and deployments via AWS Systems Manager. Images are published to GHCR.
- **Packer:** Built a custom AMI with Docker and a systemd service to start the application.
- **ALB + Auto Scaling:** Added a load balancer and an Auto Scaling Group running instances in private subnets across two Availability Zones.

## Stack

AWS (EC2, VPC, IAM, S3, SSM, ALB, Auto Scaling) · Terraform · Docker · Packer · GitHub Actions · Bash · Linux

The original single-instance deployment is still included alongside the newer AMI/Auto Scaling setup. The ALB and ASG capacity are disabled by default to avoid unnecessary AWS costs.

## Next steps

Adding CloudWatch monitoring and exploring Kubernetes for container orchestration.

