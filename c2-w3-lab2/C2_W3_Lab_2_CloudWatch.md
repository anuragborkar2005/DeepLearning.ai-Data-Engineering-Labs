# Week 3 Optional Lab:<br>Implementing Monitoring with Amazon CloudWatch

In this lab, you will use Amazon CloudWatch tools to monitor a bastion host architecture.

**IMPORTANT: Please make sure that you have set up your student AWS environment as described in the [README](./README.md).**

# Table of Contents
- [ 1 - Introduction](#1)
- [ 2 - Infrastructure deployment using Terraform](#2)
- [ 3 - Test the Infrastructure](#3)
- [ 4 - CloudWatch Logs and Metrics](#4)
  - [ 4.1 - CloudWatch Showcase](#4-1)
  - [ 4.2 - Monitoring your Metrics](#4-2)
- [ 5 - Monitoring your Architecture with CloudWatch Alarms](#5)
  - [ 5.1 - Creating the Alarms](#5-1)
  - [ 5.2 - Creating New Alerts for RDS](#5-2)
  - [ 5.3 - Trigger the Alarm](#5-3)
- [ 6 - Tear Down your Infrastructure](#6)

<div id='1'/>

## 1 - Introduction

Your team is responsible for designing, developing and deploying database instances 
via a bastion host (also known as a jump server). This intermediary server acts 
as a gateway, allowing secure access to other servers within a private 
network. A new requirement has come from leadership to your team, they want 
to closely monitor the architecture and set up an alarm in case the bastion 
host fails. Your task for this lab is to learn more about the monitoring 
tools provided by Amazon CloudWatch while working with a similar architecture 
as the previous lab.

The infrastructure consists of the following components:

- `VPC`: A Virtual Private Cloud
in which your solution will reside.
- `EC2`: A virtual instance that will work as a bastion host on a 
public subnet.
- `RDS`: A relational database instance that will reside in a private subnet group.
- `Public Subnet`: Subnet inside the VPC with internet access.
- `Private Subnets`: Subnets inside the VPC without internet access.

<div id='2'/>

## 2 - Infrastructure deployment using Terraform

The first step in this lab will be setting up the infrastructure using 
Terraform. In your terminal, run the following command:

```bash
source scripts/setup.sh
```

Change the working directory to the `terraform` folder:

```bash
cd terraform
```

and then, run the initialization command:

```bash
terraform init
```

Execute the following command to generate the execution plan:

```bash
terraform plan
```

To deploy infrastructure, run the command

```bash
terraform apply
```

Type `yes` and you will see the process of resources creation. This process will 
take around 7-10 minutes.

You are already familiar with this infrastructure. There are only some small 
changes: one is the user data installing some packages in your bastion host; 
the second one is in your RDS in which the performance insights to monitor 
your Database has been enabled. 
To check that, open the [terraform/modules/bastion_host/rds.tf](./terraform/modules/bastion_host/rds.tf) file. 
At the `resource "aws_db_instance" "database"`, you will see a new key 
named `performance_insights_enabled` set to `true`, which allows you to keep 
track of several metrics in your RDS.

<div id='3'/>

## 3 - Test the Infrastructure

Once the infrastructure has been deployed successfully, you will connect to 
the database using the bastion host. You can get the database endpoint from the 
previous output or running the command:

```bash
terraform output db_host
```

This command will output the database password:

```bash
terraform output db_master_password
```

You can save these values in your own machine so you can reuse them in this lab. Alternatively,
run the two commands below to save them to this [text file](./scratchpad.txt):

```bash
echo "<RDS-HOST>: $(terraform output --raw db_host)" >> $HOME/scratchpad.txt
echo "<DB-PASSWORD>: $(terraform output --raw db_master_password)" >> $HOME/scratchpad.txt
```

You will need these values whenever you see `<RDS-HOST>` and `<DB-PASSWORD>` placeholders
in this lab.

<br>

Press the AWS button to get to the AWS Console.

![aws_green](./images/aws_green.png)

*Note:* If you see the window like in the following screenshot, click on **logout** link, 
close the window and click on console link again.

![AWSLogout](images/AWSLogout.png)

<br>
<br>

To test the infrastructure, connect to the bastion host using EC2 Connect. 
In the AWS Console, search for **EC2**. In the left panel, click 
on **Instances**. Search for your bastion host instance `de-c2w3lab2-bastion-host` 
and click on its ID. Then, click on **Connect**.

![EC2_connect](./images/EC2_connect.png)

<br>

Then use EC2 Instance Connect to connect via public IP:

![Connect_to_instance](./images/EC2_instance_connect.png)

This will bastion host's terminal in a new tab. Run the following command to access the databse. 
Replace the placeholder `<RDS-HOST>` (output from `terraform output db_host` earlier):

```bash
psql -h <RDS-HOST> -U postgres_admin -p 5432 -d postgres --password
```
 
You will be prompted to write down the database password (output from `terraform output db_master_password`). 
**Make sure not to include quotation marks (") in both the host and password**.

You should see a `postgres=>` prompt in the terminal (if not, you might have put the wrong password 
and need to try again). Run the following command:

```sql
CREATE DATABASE sbtest;
```

To exit, type `\q` the `Enter`. You can now close this tab.

<div id='4'/>

## 4 - CloudWatch Logs and Metrics

Amazon CloudWatch is a comprehensive monitoring and observability service. It 
provides a unified view of operational health and performance across 
AWS resources and applications enable effective monitoring, logging, and alerting. 
To showcase the Cloudwatch capabilities, you are going to create a Cloudwatch 
dashboard to show some metrics from the deployed RDS. 

<div id='4-1'/>

### 4.1 - CloudWatch Showcase

Open the [main.tf](./terraform/main.tf) file from the `terraform` folder. **Uncomment the module named 
`monitoring` (lines 12 to 19).** You can use hotkeys `Ctrl+/` or `Cmd+/`. Alternatively, if this doesn't work, 
you can click on the beginning of the first line, then `Shift+Alt+Click` at the beginning 
of the last line you want to comment. Then hit `delete` twice, this should remove the first 
two characters (`# `) from all the selected lines. Save changes to the file.

Then, in the `terraform/modules/monitoring` folder, open [cloudwatch.tf](./terraform/modules/monitoring/cloudwatch.tf) and 
**uncomment only the resources `"aws_cloudwatch_dashboard" "rds_dashboard"` (lines
1 to 100)**. Save changes to the file.

In this resource, there is a key named `dashboard_body` (line 13); 
this is where you define the position, size and content of the dashboard elements. 
Inspect this key, you will find some widgets of text type, 
like the title of the dashboard, and other widgets of metric type. Between the 
metrics that you are going to monitor you can find the CPU Utilization, Free 
Storage Space, Read/Write IOPS and the number of Database Connections in your RDS. 
Those metrics are shown as an average over a window of 30 seconds.

In your terminal, deploy your new resources with the following commands:

```bash
terraform init
terraform plan
terraform apply
```

Remember to write `yes` to apply the changes. 

**Note**: If you closed the Terminal inside VSCode earlier, then you might see errors when running the commands above. 
You should run the two commands below first, then run the terraform commands again. **You can ignore this if you didn't get any errors above**. 

```bash
source scripts/setup.sh
cd terraform
```

Go back to the AWS console. Now, search for **Cloudwatch**, and click on **Dashboards** button in the 
left panel. You will find the dashboard that you just deployed.

![Cloudwatch_dashboard](./images/Cloudwatch_dashboards.png)


Open your dashboard and you will see the four metrics that were created.

![RDS_dashboard](./images/RDS_dashboard.png)


You can export those metrics to Cloudwatch and add those metrics to the dashboard. 
You can find more information on this 
[AWS video tutorial](https://www.youtube.com/watch?v=YLIzUrXRzd0).

<div id='4-2'/>

### 4.2 - Monitoring your Metrics

To monitor your metrics, you are going to perform some tests with a tool 
named [`sysbench`](https://github.com/akopytov/sysbench). Sysbench is a popular 
open-source benchmarking tool designed to evaluate the performance of various 
system components, including databases like PostgreSQL. It is particularly useful 
for stress testing and performance tuning. Sysbench can benchmark CPU, memory, 
file I/O, and database performance. It also supports multiple databases, 
including MySQL, PostgreSQL, and Oracle. You are provided in an installation 
of `sysbench` in your bastion host. 

Go back again to the AWS console and search for **EC2**. In the left panel, click 
on **Instances**. Search for your bastion host instance `de-c2w3lab2-bastion-host` 
and click on its ID. Then, click on **Connect** and use **EC2 Instance Connect** as you did earlier.

You should see **the bastion host's terminal** again. There, you can perform a first test by 
running the following command. 

**NOTES:**

* This is just one command separated by backslashes. Please paste **the entire command** instead of per line.
* **Make sure to replace the <RDS_HOST> and <DB-PASSWORD> placeholders with the values you saved earlier**. You can first compose the entire command in the [scratchpad.txt](./scratchpad.txt) file if you want, then paste that to the bastion host's terminal.
* You may need to use `Shift + Ctrl + V` or `Shift + Cmd + V` to paste this command in the bastion host's terminal:

```bash
sysbench /usr/share/sysbench/oltp_insert.lua \
  --db-driver=pgsql \
  --table-size=1000000 \
  --tables=15 \
  --threads=1 \
  --pgsql-host=<RDS-HOST> \
  --pgsql-port=5432 \
  --pgsql-user=postgres_admin \
  --pgsql-password=<DB-PASSWORD> \
  prepare
```

Let's understand what this command does and the options used:
- `--table-size=1000000`: Sets the size of each OLTP (Online Transaction Processing) 
    table to 1.000.000 rows. This defines how many rows will be inserted into each 
    table during the preparation phase.
- `--tables=15`: Specifies the number of OLTP tables to be created. 
    In this case, 15 tables will be created.
- `--threads=1:` Defines the number of threads to use. Here, only one thread is being used.
- `/usr/share/sysbench/oltp_insert.lua`: This is 
the path to the Lua script that Sysbench will execute. The `oltp_insert.lua` 
script is used to prepare the database by creating the necessary tables and populating them with data.
`prepare`: The action to perform. In this case, it tells Sysbench to prepare the database.

This command connects to a PostgreSQL Database, and executes the `oltp_insert.lua` 
to prepare the database by creating 15 OLTP tables, each one with one million rows.

Once the command is running, go back to your Cloudwatch Dashboard to monitor 
the state changes of your defined metrics. 



You should see a peak in the CPU Utilization and Read/Write IOPs charts, while the 
Free Storage Space will start decreasing. This setup can take between 5 to 7 minutes. 

![!Sysbench_test1](./images/Sysbench_test1.png)

<div id='5'/>

## 5 - Monitoring your Architecture with CloudWatch Alarms

<div id='5-1'/>

### 5.1 - Creating the Alarms

Now, open the [cloudwatch.tf](./terraform/modules/monitoring/cloudwatch.tf) file again. 
**Uncomment the resources associated with the **Alerts** (lines 102 to 215).** Save
changes. 

This is the description of the recourses:
- `aws_cloudwatch_metric_alarm`: This resource creates a CloudWatch alarm that 
    monitors the status of a bastion host instance in EC2.
- `aws_sns_topic`: This resource creates an SNS topic to send notifications 
    when the CloudWatch alarm is triggered.
- `aws_sns_topic_subscription`: This resource creates a subscription to the SNS 
    topic, allowing notifications to be sent to an email address.

**Make sure to only uncomment those 3 resources; the RDS Alert must remain 
commented as you will work on that later.**

Open the [terraform/variables.tf](./terraform/variables.tf) file and search for the variable 
named `notification_email`. **In the default key, write down your e-mail replacing
the placeholder `<EMAIL-FOR-MONITORING>` (line 47)**. 
This e-mail will be used to send you notifications and alerts.

Then, deploy the new infrastructure:

```bash
terraform plan
terraform apply
```

Once those resources have been deployed, a subscription should be sent to 
the e-mail that you added as the notification mail.

![Subscription_confirmation](./images/Subscription_confirmation.png)

**Make sure to click "confirm subscription" in the email above so you can get the 
notifications later. You should see this confirmation after that:**

![Subscription_confirmed](./images/Subscription_confirmed.png)

Monitoring your infrastructure is a vital part of keeping it reliable and it 
allows you to detect failures early and bring the system back online after 
any unforeseen issue. In this lab, the `monitoring` module created a CloudWatch 
alarm to keep a check on the health of the bastion host and an SNS topic and 
subscription to send an email in case the alarm is triggered. The subscription 
you accepted before was to this SNS topic, when the bastion host fails you should
get a notification.

<div id='5-2'/>

### 5.2 - Creating New Alerts for RDS

**EXERCISE:** Now, you are going to create a new alert for your RDS instance. Go back to 
the [cloudwatch.tf](./terraform/modules/monitoring/cloudwatch.tf) file and **uncomment the last section
(lines 217 to 258) and complete the code associated with the resource `RdCpuUsage`**: 

- Set the number of evaluation periods to `2`.
- You will check the CPU Utilization. The associated metric name is `CPUUtilization`.
- Set the period to `60` seconds.
- Your CPU utilization threshold is 20%. Set the `threshold` key to `20`.

<details><summary><strong>CLICK HERE for the solution</strong></summary>

```python
    ### START CODE HERE ### (~ 20 lines of code)
    command = join(" ", [
      "TOPIC_ARN=$(aws sns list-topics",
      "--region ${var.region}",
      "--output text",
      "--query 'Topics[?contains(TopicArn,`${var.project}-cloudwatch-notifications`)].TopicArn') &&",
      "aws cloudwatch put-metric-alarm",
      "--alarm-name '${var.project}-rds-status'",
      "--comparison-operator GreaterThanThreshold",
      "--evaluation-periods 2", # Set the number of evaluation periods to 2
      "--metric-name CPUUtilization", # Use the CPUUtilization metric
      "--namespace AWS/RDS",
      "--period 60", # Set the period to 60
      "--statistic Maximum",
      "--threshold 20", # Set the threshold to 20. This is 20% of CPU utilization
      "--alarm-description 'This metric monitors RDS CPU Utilization'",
      "--alarm-actions \"$TOPIC_ARN\"", # Get the arn of the sns topic cloudwatch_updates
      "--dimensions Name=DBInstanceIdentifier,Value=${var.rds_instance_id}",
      "--region ${var.region}"
    ])
  }
  ### END CODE HERE ###
```
</details>

<br>

Don't forget to save the changes. Then, deploy your new resources with:

```bash
terraform plan
terraform apply
```

**Go back to your bastion host's terminal** to create a new sysbench test with the following command.
**You will need to replace the placeholders `<RDS-HOST>` and `<DB-PASSWORD>` with the values you saved earlier.**

```bash
sysbench /usr/share/sysbench/oltp_read_write.lua \
  --db-driver=pgsql \
  --report-interval=5 \
  --table-size=1000000 \
  --tables=15 \
  --threads=64 \
  --time=300 \
  --pgsql-host=<RDS-HOST> \
  --pgsql-port=5432 \
  --pgsql-user=postgres_admin \
  --pgsql-password=<DB-PASSWORD> \
  --pgsql-db=sbtest \
  run
```

This script will mimic some real-world OLTP transactions over the database. 
In this case, the options used are the following:
* `--report-interval=5`: Sets the interval (in seconds) at which Sysbench will 
    report intermediate results.
* `--threads=64`: Specifies the number of threads used in the test. This will 
    increase the number of simultaneous database connections.
* `--time=300`: The duration of the test in seconds.
* `oltp_read_write.lua`: These scripts simulate an OLTP workload. It executes a mix of read 
    and write operations to simulate this real-world workload composed of 
    read (`SELECT`), write (`INSERT`) and update/delete operations.

This test will last for 5 minutes. You can check your dashboard to see the increase 
in CPU Utilization. Furthermore, a new notification should be sent to your 
e-mail reporting that the CPU usage has reached the threshold you expected.

<div id='6'/>

### 5.3 - Trigger the Alarm

You will artificially trigger an alarm by shutting the network interface of the 
bastion host. Now run the following command in the bastion host terminal:

```bash
sudo ifconfig ens5 down
```

**Note: there will be an empty line as an output from this command. This will shutdown the terminal, this is fine as we no longer need to connect to the bastion host.**

The alarm will take some time to trigger, but **after about 10 minutes** you should 
have received an email with the details of the alarm. Such as this:

![Alarm](./images/alarm.png)

**Optional:** In your own projects, you may want to re-enable your EC2 instance whenever you get alarms like this.
To do so in this lab, go to the AWS Console again, then go to **EC2** then **Instances**. Select your bastion host 
and click on **Instance State** then click on **Reboot instance**.

## 6 - Tear Down your Infrastructure

Another important advantage of using an IaC tool to manage your infrastructure 
is that you can easily destroy some resources or even tear down your whole 
infrastructure. The cleaning process is easier to perform when you are not going
to use a certain infrastructure anymore. To do so, check that you are in the 
`terraform` directory inside the VS Code terminal. Then, run the following command:

```bash
terraform destroy
```  

This will clean up the resources you built earlier. You will see the execution plan 
for the destruction process and will be asked for confirmation. 
Answer `yes` to perform the cleanup process. It will take a few minutes to finish. After that,
you can verify that the resources (such as the bastion host instance) no longer appears
in the AWS Console.

**Congratulations! In this lab, you've successfully implemented DataOps 
principles using Terraform as an Infrastructure as Code (IaC) tool. You 
created some monitoring and alerting resources, such as an Amazon CloudWatch dashboard 
and email notifications to check the status of your resources.**
