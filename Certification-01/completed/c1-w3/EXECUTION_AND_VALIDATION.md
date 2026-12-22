# C1-W3: Good Data Architecture & Scalability — Execution & Validation

## Original vs. Completed Status
- **Original folder:** [c1-w3](../../../c1-w3/C1_W3_Assignment.md) (preserved untouched)
- **Type:** AWS Console & CLI architecture/scalability lab (no local application or Terraform code).
- **Utility scripts:** `scripts/aws_file_checker.sh`, `scripts/open_aws_files.sh` are complete.

## Validation Status
| Component | Status | Method |
|---|---|---|
| Console/CLI tasks | Untested locally | Requires live AWS sandbox with pre-provisioned ALB (`de-c1w3-alb`) and ASG |

## Execution Instructions (AWS Sandbox)
1. **Locate ALB DNS & test baseline:**
   ```bash
   aws elbv2 describe-load-balancers --names de-c1w3-alb --query 'LoadBalancers[0].DNSName' --output text
   ```
2. **Load test (baseline):**
   ```bash
   ab -n 7000 -c 50 http://<ALB-DNS>/
   ```
3. **Harden Security Group (`de-c1w3-alb-sg`):**
   - Restrict inbound rules to TCP port `80` only (remove `All TCP` / port `90`).
4. **Update Launch Template & ASG:**
   - Create a new Launch Template version with `t3.nano` and subnet set to *"Don't include in launch template"*.
   - Update ASG to use `Latest` version and terminate older `t3.micro` instances.
5. **Configure Target Tracking Scaling Policy:**
   - Policy name: `de-c1w3-scaling-policy`, Metric: `ALBRequestCountPerTarget`, Target value: `60`, Warmup: `60`s.
   - Stress-test: `ab -n 1000000 -c 200 http://<ALB-DNS>/`

## Expected Output
- Port `90` requests time out / fail after SG hardening; port `80` returns `200 OK`.
- Refreshing the web page shows rotating internal IPs across multiple Availability Zones.
- Under `ab -n 1000000 -c 200`, CloudWatch `ALBRequestCountPerTarget` triggers ASG scale-out.
