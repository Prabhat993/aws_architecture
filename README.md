# AWS Infrastructure Assessment
**Name:** Prabhat Kumar Pal
**Date:** December 4, 2025

## Project Overview
This repository contains the Terraform code and documentation for a scalable, highly available AWS infrastructure. The project demonstrates proficiency in Networking (VPC), Compute (EC2), High Availability (Auto Scaling & Load Balancing), Cost Management, and Architecture Design.

---

## Task 1: Networking & Subnetting
**Objective:** Design a custom Virtual Private Cloud (VPC) with network isolation.

**Implementation Details:**
* **VPC CIDR:** `10.0.0.0/16` (Allows for 65,536 IP addresses).
* **Subnets:**
    * **Public Subnets (2):** Hosted in `us-east-1a` and `us-east-1b` for internet-facing resources (NAT Gateway, Load Balancer).
    * **Private Subnets (2):** Hosted in `us-east-1a` and `us-east-1b` for secure workloads (Application servers, Databases).
* **Gateways:**
    * **Internet Gateway (IGW):** Attached to public subnets for external connectivity.
    * **NAT Gateway:** Deployed in a public subnet to allow private instances to initiate outbound connections (e.g., software updates) without accepting inbound traffic.
* **Route Tables:** Configured distinct routing logic for public (via IGW) and private (via NAT) subnets.

---

## Task 2: EC2 Static Website Hosting
**Objective:** Deploy a web server serving a custom HTML resume.

**Implementation Details:**
* **Instance:** `t2.micro` running Amazon Linux 2.
* **Security Group:** * **Inbound:** Port 80 (HTTP) open to `0.0.0.0/0`; Port 22 (SSH) restricted to specific admin IP.
    * **Outbound:** Open to all traffic.
* **User Data Script:** Automated the installation of Nginx and the deployment of a custom `index.html` file upon instance initialization.

---

## Task 3: High Availability & Auto Scaling
**Objective:** Architect a fault-tolerant system using Load Balancers and Auto Scaling.

**Implementation Details:**
* **Application Load Balancer (ALB):** Distributes incoming HTTP traffic across multiple targets in different Availability Zones to prevent overload.
* **Auto Scaling Group (ASG):**
    * **Launch Template:** Defines the instance configuration (`t3.micro`, Nginx installation).
    * **Scaling Policies:** Configured with a minimum of 1 and a maximum of 3 instances. The ASG automatically replaces unhealthy instances and scales out during high traffic.
* **Resiliency:** The architecture survives the loss of a single data center (Availability Zone) by automatically routing traffic to the remaining healthy zone.

---

## Task 4: Billing & Cost Management
**Objective:** Implement safeguards to monitor and control AWS costs.

**Implementation Details:**
* **Billing Preferences:** Enabled "Free Tier Usage Alerts" to receive email notifications when approaching free tier limits.
* **CloudWatch Budget Alarm:**
    * **Metric:** Total Estimated Charge (USD).
    * **Threshold:** > $1.20 USD.
    * **Action:** SNS Topic `Billing_Alerts` triggers an email to the administrator immediately if the threshold is breached.

---

## Task 5: Architecture Diagram
**Objective:** Visual representation of the deployed infrastructure.

The architecture diagram illustrates the flow of traffic from the user through the Internet Gateway and Load Balancer, down to the private EC2 instances and data layer.

*(See the file `Architecture_Diagram.png` located in the Task_5_Architecture folder for the visual design.)*

---

## Prerequisites & Tools Used
* **Infrastructure as Code:** Terraform v1.x
* **Cloud Provider:** AWS (us-east-1 region)
* **Diagramming:** draw.io (AWS 2024 Shape Pack)
* **Version Control:** Git/GitHub