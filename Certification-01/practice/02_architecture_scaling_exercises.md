# Practice Exercises — Cert 1 Module 2: AWS Well-Architected & Scalable Infrastructure

> **Solutions:** [02_architecture_scaling_solutions.md](02_architecture_scaling_solutions.md)

## Beginner Exercises (5)
1. List the 6 pillars of the AWS Well-Architected Framework and map each to one action from `c1-w3`.
2. Write the AWS CLI command to list all Security Group inbound rules for `de-c1w3-alb-sg`.
3. Explain why `ab -n 7000 -c 50` tests concurrency differently from `ab -n 7000 -c 1`.
4. What HTTP status code / behavior do you expect on port `90` after restricting `de-c1w3-alb-sg` to port `80`?
5. Why did the lab instruct changing instance type from `t3.micro` to `t3.nano`?

## Intermediate Exercises (5)
1. Write a Security Group rule design where the EC2 instances only accept port `80` from `de-c1w3-alb-sg` (and nowhere else).
2. Explain what happens if a Launch Template hardcodes `subnet-123` while the ASG is configured with 3 subnets across 3 AZs.
3. Calculate how many EC2 targets an ASG will aim for if `ALBRequestCountPerTarget` target = `60` and current total requests/min across 2 instances = `360`.
4. Compare **Target Tracking**, **Step Scaling**, and **Scheduled Scaling** for a data ingestion API with predictable 9 AM spikes.
5. Write an AWS CLI command to set an ASG's desired capacity to `4` manually.

## Advanced Exercises (3)
1. Design a **Zero-Downtime Rolling Replacement** strategy (Instance Refresh) when upgrading the AMI or user-data script in a Launch Template.
2. Explain how **Connection Draining (Deregistration Delay)** on an ALB Target Group prevents dropped ETL webhook requests during scale-in.
3. Design a Multi-Region Active-Passive disaster recovery architecture for a critical ingestion ALB + RDS stack (RPO < 5 min, RTO < 15 min).

## Real-World Engineering Challenges (2)
1. **Flapping Auto Scaling:** Your ASG scales out to 10 instances at 10:00, scales in to 2 at 10:05, and immediately scales out again at 10:08. Diagnose the root causes and fix the policy parameters.
2. **DDoS / Bot Flood on Port 80:** An attacker floods your public ALB with 50,000 req/s, causing your ASG to scale to `max_size=50` and spiking your AWS bill. How do you protect the architecture?

## Mini-Project (1)
Write a Python script (`load_simulator.py`) using `concurrent.futures.ThreadPoolExecutor` that sends configurable concurrent HTTP GET requests to a local Python `http.server`, measures p50/p95/p99 latency and error rate, and prints a summary report (a lightweight Python alternative to `ab`).
