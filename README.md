Let's review the project from a DevOps engineer's perspective.

1. Project Overview
Project Name

AWS DevOps Task Management Platform

Project Goal

Build, containerize, deploy, automate, and monitor a full-stack application using AWS DevOps tools.

Technologies Used
Category	Technology
Frontend	React
Backend	Python FastAPI
Database	Amazon DynamoDB
Containerization	Docker
Local orchestration	Docker Compose
Container registry	Amazon ECR
Infrastructure as Code	Terraform
Container orchestration	Amazon ECS Fargate
Load balancing	Application Load Balancer
CI/CD	GitHub Actions
Authentication	GitHub OIDC and AWS IAM
Logging	Amazon CloudWatch Logs
Monitoring	CloudWatch
Notifications	Amazon SNS
Development	GitHub Codespaces
2. Understand Our Application Architecture

Our deployed application follows this architecture:

User → Application Load Balancer → ECS Fargate → DynamoDB

More specifically:

A user opens the application using the ALB DNS name.
The ALB forwards frontend requests to React.
React sends API requests to /api/tasks.
The ALB forwards API requests to FastAPI.
FastAPI communicates with DynamoDB using Boto3.
DynamoDB stores and retrieves task information.
FastAPI returns the response to React.
React updates the dashboard.
Example

Suppose you create a new task.

Step 1: You enter task details in React.

Step 2: React sends an HTTP POST request:

POST /api/tasks

Step 3: The ALB routes the request to the backend target group.

Step 4: FastAPI receives the request.

Step 5: Boto3 writes the task to DynamoDB.

Step 6: FastAPI returns the newly created task.

Step 7: React displays the task in the dashboard.

This is how our application works end to end.

3. What Have We Built?
Phase 1: Application Development

We created two application components.

React Frontend

The frontend provides:

Task creation
Task listing
Task updates
Task deletion
Task statistics
Task status tracking
FastAPI Backend

The backend exposes REST APIs.

API	Purpose
GET /api/health	Application health
GET /api/tasks	Retrieve tasks
POST /api/tasks	Create a task
GET /api/tasks/stats	Retrieve statistics
PUT /api/tasks/{task_id}	Update a task
DELETE /api/tasks/{task_id}	Delete a task

We verified the health, task retrieval, and statistics endpoints successfully.

DynamoDB

DynamoDB stores task information.

Our table is:

devops-task-platform-dev

We use Boto3 to communicate with DynamoDB.

What did you learn?
Frontend and backend integration
REST API development
AWS SDK usage
Database persistence
API troubleshooting
4. Phase 2: Docker Containerization

Initially, we ran React and FastAPI directly inside GitHub Codespaces.

Later, we containerized both applications.

Backend Docker image

We created a Python-based Docker image containing:

Python runtime
FastAPI application
Python dependencies
Uvicorn server
Frontend Docker image

We used a multi-stage Docker build.

Stage 1:

Node.js installs dependencies.
React generates production files.

Stage 2:

Nginx serves the compiled React application.
Why Docker?

Docker packages an application and its dependencies into a portable image.

This allows us to run the same application image in different environments.

Challenges faced

You encountered:

PyPI dependency download timeouts
Docker BuildKit cache errors
Missing image layers
Nginx DNS resolution errors

You resolved these using offline Python wheels, Docker troubleshooting, and Nginx configuration changes.

5. Phase 3: Docker Compose

We used Docker Compose to run React and FastAPI together in Codespaces.

Docker Compose provided:

Container networking
Environment variables
Service dependencies
Container startup and shutdown
Local integration testing
Why didn't we deploy Docker Compose to ECS?

Docker Compose manages containers in a Docker environment.

Amazon ECS provides its own orchestration system using task definitions and services.

We reused the Docker images but deployed them using ECS configuration.

6. Phase 4: Terraform Infrastructure

This was one of the most important parts of your project.

We used Terraform to provision AWS resources.

Terraform modules
Module	Responsibility
networking	VPC, subnets, routing
security	Security groups
ecr	Container repositories
iam	IAM roles and policies
ecs	Cluster, task definitions, services
alb	Load balancer and routing
vpc-endpoints	Private AWS connectivity
monitoring	CloudWatch and SNS
Why Terraform?

Terraform allows infrastructure to be defined as code.

Instead of manually creating resources in AWS Console, we describe them using configuration files.

Terraform then creates and manages the resources.

Important Terraform concepts learned

Terraform init

Initializes the Terraform working directory and downloads providers.

Terraform validate

Checks configuration syntax and consistency.

Terraform plan

Shows proposed infrastructure changes.

Terraform apply

Creates or updates infrastructure.

Terraform destroy

Removes Terraform-managed infrastructure.

Remote state

We configured Amazon S3 to store Terraform state.

This allows us to preserve infrastructure state outside GitHub Codespaces.

We also configured:

S3 encryption
Bucket versioning
State locking
7. Phase 5: AWS Networking

We created a custom VPC.

Public subnets

Public subnets host the Application Load Balancer.

Private subnets

Private subnets host ECS Fargate tasks.

Security groups

We configured separate security groups for:

ALB
Frontend ECS
Backend ECS
VPC endpoints
VPC endpoints

We created endpoints for:

ECR API
ECR Docker
CloudWatch Logs
Amazon S3
DynamoDB
Why VPC endpoints?

Our ECS tasks run in private subnets without public IP addresses.

VPC endpoints allow them to access supported AWS services without requiring general internet access.

This was an important networking milestone.

8. Phase 6: Amazon ECS Fargate

We deployed React and FastAPI as separate ECS services.

ECS cluster

Our cluster is:

devops-task-platform-dev-cluster

ECS task definitions

We configured:

Configuration	Frontend	Backend
Container	React + Nginx	FastAPI
Port	80	8000
CPU	0.25 vCPU	0.25 vCPU
Memory	512 MB	512 MB
Launch type	Fargate	Fargate
ECS services

We configured one running task for each service.

You verified:

Frontend service ACTIVE
Backend service ACTIVE
Desired count: 1
Running count: 1
Pending count: 0
Why ECS Fargate?

Fargate allows us to run containers without managing EC2 servers.

AWS manages the underlying compute infrastructure.

We focus on container images, task definitions, networking, and services.

9. Phase 7: Application Load Balancer

We configured an Application Load Balancer to route incoming requests.

Routing configuration
Request	Destination
/	Frontend ECS
/api/*	Backend ECS
Target groups

Frontend target group:

Port 80
Health check /

Backend target group:

Port 8000
Health check /api/health
Validation

You successfully verified:

Both target groups healthy
Frontend HTTP 200
Backend health HTTP 200
DynamoDB task retrieval HTTP 200
Important learning

We initially attempted ALB URL rewriting using unsupported Terraform syntax.

Instead, we updated FastAPI routes to include /api.

This simplified the ALB routing configuration.

10. Phase 8: GitHub Actions CI/CD

This is another major milestone.

Previously, application deployment required manual commands.

Now GitHub Actions automates deployment.

CI/CD workflow

Code Push → GitHub Actions → Docker Build → ECR → ECS Deployment

The workflow performs:

Repository checkout
Application validation
Docker image builds
AWS authentication using OIDC
ECR image publishing
ECS task definition registration
ECS service updates
Deployment health validation
Why OIDC?

OIDC allows GitHub Actions to authenticate to AWS using temporary credentials.

We don't need to store long-lived AWS access keys in GitHub Actions.

Your achievement

You reported that the GitHub Actions workflow completed successfully.

This confirms that your automated deployment pipeline has successfully executed.

11. Phase 9: Monitoring and Notifications

We configured monitoring resources using Terraform.

CloudWatch Logs

Frontend and backend container logs are sent to separate log groups.

CloudWatch alarms

We worked on:

Frontend CPU utilization
Backend CPU utilization
Frontend memory utilization
Backend memory utilization
Frontend unhealthy targets
Backend unhealthy targets
SNS

We created an SNS topic and email subscription for monitoring notifications.

CloudWatch dashboard

We prepared a dashboard configuration for:

ECS CPU utilization
ECS memory utilization
ALB unhealthy targets
ALB request counts

The dashboard's final deployment was not explicitly confirmed in our conversation.

12. Phase 10: Python Automation

We started Python/Boto3 automation.

The first script was designed to check ECS service health.

It retrieves:

ECS service status
Desired task count
Running task count
Pending task count

You decided to skip the remaining automation, which is reasonable for the current project scope.

13. What Were Our Biggest Challenges?
Challenge	What you learned
AWS IAM AccessDenied	Least-privilege IAM permissions
Terraform resource errors	Debugging infrastructure provisioning
Docker dependency failures	Offline dependency management
Docker BuildKit errors	Container build troubleshooting
Nginx DNS errors	Container networking
FastAPI 404 errors	API routing
ECS task registration errors	ECS permissions and task definitions
ECS service-linked role errors	AWS service-linked IAM roles
ALB listener configuration errors	Path-based routing
CloudWatch permission errors	Monitoring IAM permissions

These are practical troubleshooting scenarios that AWS DevOps engineers encounter.

14. What Is Our Current Project Status?
Project component	Status
React frontend	Completed
FastAPI backend	Completed
DynamoDB	Completed
Docker images	Completed
Docker Compose	Completed
Terraform infrastructure	Completed
ECS Fargate deployment	Completed
Application Load Balancer	Completed
GitHub Actions CI/CD	Completed
CloudWatch logging	Completed
SNS topic and subscription	Created
CloudWatch alarms	Configuration prepared; final status needs verification
CloudWatch dashboard	Configuration prepared; final status needs verification
Python/Boto3 automation	Started; remaining work skipped
Final project documentation	Pending
15. What Have You Actually Achieved?

We have built a complete cloud-native deployment workflow.

You can now explain:

How a React application communicates with FastAPI.
How FastAPI accesses DynamoDB using Boto3.
How Docker packages applications.
How Docker Compose runs multiple containers.
How Terraform provisions AWS infrastructure.
How VPC networking isolates ECS tasks.
How ECS Fargate runs containers.
How ALB routes traffic to separate services.
How GitHub Actions automates deployments.
How OIDC provides secure AWS authentication.
How CloudWatch and SNS support operational monitoring.
The three most important concepts

Terraform manages infrastructure.

GitHub Actions manages application deployments.

CloudWatch monitors the running application.

Together, these form the foundation of a practical AWS DevOps platform.