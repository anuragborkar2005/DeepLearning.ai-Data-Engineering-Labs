# Solutions — Cert 1 Module 2: AWS Well-Architected & Scalable Infrastructure

## Beginner Solutions
1. **Security:** Restrict ALB SG to port 80; **Reliability:** Multi-AZ ASG; **Performance Efficiency:** Target tracking scaling; **Cost Optimization:** Right-sizing `t3.micro` -> `t3.nano`; **Operational Excellence:** CloudWatch monitoring; **Sustainability:** Scaling in when idle.
2. `aws ec2 describe-security-groups --filters Name=group-name,Values=de-c1w3-alb-sg --query 'SecurityGroups[0].IpPermissions'`
3. `-c 50` sends 50 simultaneous requests, saturating server worker threads and testing queuing/CPU under load, whereas `-c 1` is sequential.
4. Connection timeout (`Operation timed out`) because Security Groups silently drop disallowed packets.
5. `t3.nano` lowers per-instance cost and forces the ASG to demonstrate horizontal scale-out under smaller load.

## Intermediate Solutions
1. Inbound rule on EC2 SG: Protocol `TCP`, Port `80`, Source `<ALB_SG_ID>` (SG-to-SG reference).
2. ASG launch fails or forces all instances into `subnet-123`'s single AZ, breaking Multi-AZ resilience.
3. `360 / 60 = 6` targets (assuming steady metric over the evaluation window).
4. Use **Scheduled Scaling** to pre-warm capacity at 8:50 AM + **Target Tracking** for unexpected intra-day spikes.
5. `aws autoscaling set-desired-capacity --auto-scaling-group-name <ASG_NAME> --desired-capacity 4`

## Advanced Solutions
1. Use **ASG Instance Refresh** with `MinHealthyPercentage=90` and `InstanceWarmup=60` so old instances stay healthy until new ones pass ALB health checks.
2. Deregistration delay (e.g., 30–300s) stops sending *new* requests to a terminating instance while allowing in-flight requests to finish cleanly.
3. Route 53 failover DNS -> Standby Region ALB + Read Replica promoted to Primary RDS (cross-region async replication).

## Real-World Challenges
1. **Flapping:** `scale_in_cooldown` is too short or `instance_warmup` is shorter than actual boot time. Increase cooldowns and enable `DisableScaleIn` if needed, or tune Target Tracking scale-in buffer.
2. **DDoS Protection:** Put **AWS WAF** (rate-based rule, e.g., block IP > 1,000 req/5 min) + **CloudFront** in front of the ALB, and cap ASG `max_size` with CloudWatch billing alarms.

## Mini-Project Solution Outline
Use `urllib.request.urlopen` inside `ThreadPoolExecutor(max_workers=concurrency)`, record `time.perf_counter()` durations, sort latencies, and compute `latencies[int(0.95 * n)]` for p95.
