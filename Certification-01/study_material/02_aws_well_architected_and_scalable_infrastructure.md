# Certification 01 — Module 2: AWS Well-Architected & Scalable Infrastructure

> **Linked Assignment:** [c1-w3](../../c1-w3/C1_W3_Assignment.md) | [Execution Checklist](../completed/c1-w3/EXECUTION_AND_VALIDATION.md)

---

## Concept 1: Designing Secure, Reliable, and Elastic Data Infrastructure

### 1. Basic Explanation
Data platforms don't just run queries—they serve APIs, ingestion endpoints, and dashboards that must stay **secure**, **highly available**, and **elastic** under traffic spikes. In **c1-w3**, you harden an Application Load Balancer (ALB) Security Group, verify Multi-AZ distribution, right-size EC2 instances (`t3.micro` -> `t3.nano`), and configure **Target Tracking Auto Scaling**.

### 2. Detailed Technical Explanation
- **AWS Well-Architected Pillars:**
  1. **Security:** Principle of least privilege at network (Security Groups, NACLs) and IAM layers.
  2. **Reliability:** Multi-AZ deployment so an Availability Zone outage does not bring down the service.
  3. **Performance Efficiency & Cost Optimization:** Right-sizing compute (`t3.nano`) paired with horizontal Auto Scaling.
- **Target Tracking Scaling:** Instead of manual step rules, you declare a target metric (e.g., `ALBRequestCountPerTarget = 60`), and AWS Auto Scaling continuously adjusts desired capacity using CloudWatch alarms.

### 3. Internal Working
1. **ALB (`de-c1w3-alb`):** Terminates client HTTP on port 80, checks target health (`/`) across multiple AZs, and distributes requests round-robin to healthy EC2 targets.
2. **Security Group (`de-c1w3-alb-sg`):** Stateful virtual firewall. Removing `All TCP (0-65535)` and allowing only `TCP 80` from `0.0.0.0/0` blocks unauthorized ports (like port 90) at the ENI level before traffic reaches the ALB.
3. **Launch Template + ASG:** When `ALBRequestCountPerTarget > 60` for the evaluation window, CloudWatch triggers the scale-out alarm. ASG launches new EC2 instances from the **Latest** Launch Template version across configured ASG subnets (requiring *"Don't include in launch template"* for subnet so ASG can spread across AZs).

### 4. Architecture and Diagrams
```mermaid
flowchart TB
    Client["Clients / Apache Benchmark (ab)"] -->|HTTP :80 only| ALBSG["ALB Security Group (TCP 80)"]
    ALBSG --> ALB["Application Load Balancer (Multi-AZ)"]
    ALB -->|Target Group| AZ1["AZ-1: EC2 (t3.nano)"]
    ALB -->|Target Group| AZ2["AZ-2: EC2 (t3.nano)"]
    CW["CloudWatch Alarm: ALBRequestCountPerTarget > 60"] -->|Scale Out / In| ASG["Auto Scaling Group (Latest Launch Template)"]
    ASG --> AZ1
    ASG --> AZ2
```

### 5. Real-World Applications
- Auto-scaling ingestion APIs during Black Friday or IoT telemetry bursts.
- Multi-AZ stateless microservices backing real-time feature stores or recommendation APIs.

### 6. Complete Code Examples (AWS CLI Verification)
```bash
# 1. Inspect ALB DNS
aws elbv2 describe-load-balancers \
  --names de-c1w3-alb \
  --query 'LoadBalancers[0].DNSName' --output text

# 2. Restrict ALB Security Group to port 80 only (example)
aws ec2 authorize-security-group-ingress \
  --group-id <SG_ID> --protocol tcp --port 80 --cidr 0.0.0.0/0

# 3. Load test with Apache Benchmark
ab -n 1000000 -c 200 http://<ALB-DNS>/
```

### 7. Line-by-Line Explanation of Important Code
- `ab -n 1000000 -c 200`: Sends 1,000,000 total HTTP requests with 200 concurrent connections to saturate `ALBRequestCountPerTarget`.
- `--query 'LoadBalancers[0].DNSName' --output text`: JMESPath filter extracting only the DNS string for scripting.

### 8. Execution Instructions
Follow the 6-step AWS Console/CLI checklist in [c1-w3/EXECUTION_AND_VALIDATION.md](../completed/c1-w3/EXECUTION_AND_VALIDATION.md).

### 9. Expected Output
- Port `90` times out after SG hardening; port `80` returns `200 OK`.
- Refreshing the web page alternates internal IPs and AZs.
- CloudWatch shows `ALBRequestCountPerTarget` crossing `60`, triggering ASG scale-out.

### 10. Common Errors and Debugging
- **ASG fails to launch across multiple AZs:** Launch Template hardcoded a specific Subnet ID instead of *"Don't include in launch template"*.
- **Target Group shows `Unhealthy`:** EC2 security group doesn't allow traffic from `de-c1w3-alb-sg`, or health check path returns non-200.

### 11. Best Practices
- Always reference the **ALB Security Group ID** as the source in the EC2 Security Group (rather than `0.0.0.0/0`).
- Set an appropriate **instance warmup** (`60s`) so ASG doesn't over-provision while new instances are booting.

### 12. Security and Performance Considerations
- **Security:** Use HTTPS (TLS 1.2+/ACM) on port 443 in production and restrict SG rules to least privilege.
- **Performance:** Target Tracking scales out aggressively on breach and scales in conservatively to prevent flapping.

### 13. Interview Questions and Answers
1. **Q: Why must you omit the subnet in an EC2 Launch Template used by a Multi-AZ Auto Scaling Group?**
   - **A:** If a subnet is hardcoded in the Launch Template, all instances launch in that single AZ, defeating Multi-AZ high availability.
2. **Q: What is the difference between a Security Group and a NACL?**
   - **A:** Security Groups are stateful (return traffic automatically allowed) and operate at the ENI/instance level with allow rules only; NACLs are stateless and operate at the subnet level with both allow and deny rules.
