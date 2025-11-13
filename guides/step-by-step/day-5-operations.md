# Day 5 - Setting Up Operations

Day 5 is the final day! We're setting up monitoring, logging, cost management, and automation. This is what makes your cloud actually operational - you can't manage what you can't see.

**Time needed**: 2-3 hours. Operations setup is important but straightforward.

**Before you start**: Make sure Day 4 (Compute) is complete. You need instances running to monitor them.

## Setting Up Monitoring Dashboards

Dashboards give you a visual view of what's happening. Much better than checking individual resources.

### Create Enterprise Dashboard

1. Go to **Monitoring & Management** → **Dashboards**
2. Filter by **platform-operations** compartment
3. Click **"Create Dashboard"**
4. Fill in:
   - **Name**: `enterprise-overview-dashboard`
   - **Compartment**: **platform-operations**
   - **Description**: "Enterprise-wide monitoring dashboard"
5. Click **"Create Dashboard"**

### Add Widgets

Now let's add some widgets to see what's happening:

1. Click **"Add Widget"**
2. **Widget Type**: **Line Chart** (shows metrics over time)
3. **Metric**: Select **CPU Utilization** for compute instances
4. **Compartment**: Select **ecommerce-prod**
5. **Resource**: Select your instances (or all instances in compartment)
6. **Time Range**: **Last 24 hours**
7. Click **"Add Widget"**

**Repeat for other metrics**:
- Memory Utilization
- Network In/Out
- Disk I/O
- Whatever else you care about

### Add Summary Widgets

1. Click **"Add Widget"** again
2. **Widget Type**: **Summary** (shows counts)
3. **Metric**: **Resource Count** or **Instance Count**
4. This gives you a quick overview of how many resources you have

### Add Alarm Status Widget

1. **Widget Type**: **Alarm Status**
2. Shows which alarms are firing
3. Quick way to see if anything needs attention

### Add Cost Widget (If Available)

1. **Widget Type**: **Cost** (if available in your region)
2. Shows current spending
3. Useful for keeping an eye on costs

**Save the dashboard**: Click **"Save Changes"**. Now you have a central place to see everything.

### Create Project-Specific Dashboard

You might also want a dashboard just for ecommerce:

1. Click **"Create Dashboard"**
2. **Name**: `ecommerce-prod-dashboard`
3. **Compartment**: **ecommerce-prod**
4. Add widgets for:
   - Application metrics (CPU, memory, requests)
   - Database metrics (if you have databases)
   - Load balancer metrics (requests, response times)
   - Instance health (which instances are up/down)

**✅ Checkpoint**: Dashboards created. You can now see what's happening at a glance.

## Setting Up Alarms and Notifications

Alarms alert you when something goes wrong. Much better than finding out from users.

### Create Notification Topic

First, we need a place to send notifications:

1. Go to **Monitoring & Management** → **Notifications**
   - Or: **Application Integration** → **Notifications**
2. Click **"Create Topic"**
3. Fill in:
   - **Name**: `enterprise-alerts-topic`
   - **Compartment**: **platform-operations**
   - **Description**: "Topic for enterprise-wide alerts"
4. Click **"Create Topic"**

### Add Email Subscription

1. Click on the topic
2. Click **"Subscriptions"**
3. Click **"Create Subscription"**
4. Fill in:
   - **Protocol**: **Email**
   - **Email Address**: Enter your email
5. Click **"Create Subscription"**
6. **Verify email**: Check your inbox and click the confirmation link

**Add more subscriptions** (optional):
- PagerDuty (for on-call)
- Slack (for team notifications)
- SMS (for critical alerts)

### Create High CPU Alarm

Let's create an alarm for high CPU usage:

1. Go to **Monitoring & Management** → **Alarms**
2. Filter by **ecommerce-prod** compartment
3. Click **"Create Alarm"**
4. Fill in:
   - **Name**: `ecommerce-prod-high-cpu`
   - **Compartment**: **ecommerce-prod**
   - **Metric**:
     - **Metric Namespace**: **oci_computeagent**
     - **Metric Name**: **CpuUtilization**
     - **Compartment**: **ecommerce-prod**
     - **Resource Group**: Select your instances (or leave blank for all)
   - **Trigger Rule**:
     - **Statistic**: **Mean** (average CPU across instances)
     - **Threshold**: **75** (percentage)
     - **Operator**: **Greater than**
     - **Trigger Delay Minutes**: **5** (don't alarm on brief spikes)
   - **Notifications**:
     - **Notification Destination**: Select **enterprise-alerts-topic**
5. Click **"Create Alarm"**

**How it works**: If average CPU goes above 75% for 5 minutes, you get an email. Adjust the threshold based on your needs.

### Create More Alarms

Create alarms for other important things:

- **High Memory**: Memory utilization > 80%
- **Instance Down**: Instance state != Running
- **Load Balancer Health**: Backend health check failures
- **Storage Full**: Block volume usage > 90%
- **Cost Alert**: Budget threshold (we'll set this up next)

**Pro tip**: Don't create too many alarms at first. Start with the critical ones (CPU, instance down), then add more as you learn what you need to monitor.

**✅ Checkpoint**: Alarms configured. You'll be notified when things go wrong.

## Setting Up Log Analytics

Logs tell you what happened. Essential for troubleshooting.

### Create Log Group

1. Go to **Observability & Management** → **Logging** → **Log Groups**
   - Or: **Monitoring & Management** → **Logging**
2. Click **"Create Log Group"**
3. Fill in:
   - **Name**: `platform-logs`
   - **Compartment**: **platform-operations**
   - **Description**: "Centralized logging for platform resources"
4. Click **"Create Log Group"**

### Create Custom Log

1. Go to **Logging** → **Custom Logs**
2. Click **"Create Custom Log"**
3. Fill in:
   - **Name**: `ecommerce-app-logs`
   - **Log Group**: Select **platform-logs**
   - **Compartment**: **ecommerce-prod**
   - **Log Type**: **Service Log** (or **Custom Log** if you're sending application logs)
   - **Service**: **Compute**
   - **Resource**: Select your compute instances
4. Click **"Create Custom Log"**

**What this does**: Collects logs from your compute instances. You can view them in one place instead of SSHing to each instance.

### Configure Log Retention

1. Click on **"platform-logs"** log group
2. **Retention Period**: **30 days** (or longer for compliance - costs more)
3. Click **"Save Changes"**

**Retention trade-off**: Longer retention = more cost, but better for compliance and troubleshooting old issues.

### Create Log Search Queries

1. Go to **Logging** → **Log Explorer**
2. **Query**: `search "ERROR"` (example - finds all error logs)
3. **Time Range**: **Last 24 hours**
4. **Log Groups**: Select **platform-logs**
5. Click **"Run Query"**

**Save queries** (optional): If you have queries you run often, save them. Saves time later.

**Create alerts from logs** (advanced): You can create alarms based on log content. For example, alert if you see "CRITICAL ERROR" in logs.

**✅ Checkpoint**: Log analytics enabled. You can now search and analyze logs.

## Setting Up Cost Management

Cost management is important. You don't want surprise bills.

### Create Budget

1. Go to **Governance & Administration** → **Budgets**
   - Or: **Cost Management** → **Budgets**
2. Click **"Create Budget"**
3. Fill in:
   - **Name**: `ecommerce-prod-budget`
   - **Compartment**: **ecommerce-prod**
   - **Amount**: Enter monthly budget (e.g., `1000` USD - adjust based on your needs)
   - **Reset Period**: **Monthly**
   - **Target**: **Compartment** → **ecommerce-prod**
4. Click **"Next"**

### Configure Budget Alerts

Set up alerts so you know when you're spending too much:

1. **Alert 1**: **50%** of budget - "Hey, you're halfway there"
2. **Alert 2**: **75%** of budget - "Getting close, might want to check"
3. **Alert 3**: **90%** of budget - "Seriously, check your spending"
4. **Alert 4**: **100%** of budget - "You've hit the limit"
5. **Notification Topic**: Select **enterprise-alerts-topic**
6. Click **"Create Budget"**

**Why multiple alerts?** Gives you time to react. If you only get an alert at 100%, it's too late.

### Create More Budgets

Create budgets for other compartments:
- **Platform Budget**: Overall platform spending
- **Development Budget**: Dev environment (usually lower)
- **Tenancy Budget**: Overall tenancy spending (catch-all)

### Review Cost Analysis

1. Go to **Cost Management** → **Cost Analysis**
2. **View by Compartment**: See what each compartment costs
3. **View by Tag**: Filter by tags (project, env, cost_center) - this is where your tagging pays off!
4. **Identify cost drivers**: See what's costing the most

**Use this for**: Chargeback (billing projects), showback (showing costs), optimization (finding expensive resources).

**✅ Checkpoint**: Cost management configured. You'll know when spending gets high.

## Setting Up Automation (Optional)

Automation makes your life easier. Set it up once, it runs forever.

### Create OCI Function (Advanced - Optional)

Functions are serverless - you write code, OCI runs it:

1. Go to **Developer Services** → **Functions** → **Applications**
2. Click **"Create Application"**
3. Fill in:
   - **Name**: `platform-automation`
   - **Compartment**: **platform-operations**
   - **VCN**: Select platform VCN
   - **Subnet**: Select private subnet
4. Click **"Create Application"**

**Deploying functions**: Requires Docker and Fn CLI. This is advanced - you can skip it for now and come back later.

### Configure Events Service

Events Service reacts to things happening in your cloud:

1. Go to **Application Integration** → **Events Service** → **Rules**
2. Click **"Create Rule"**
3. Fill in:
   - **Name**: `auto-stop-dev-instances` (example)
   - **Compartment**: **ecommerce-dev**
   - **Rule Condition**:
     - **Event Type**: **Instance - Launch End** (when an instance is created)
     - **Attribute**: **Compartment** = **ecommerce-dev**
   - **Actions**:
     - **Action Type**: **Notifications**
     - **Topic**: Select notification topic (sends email when dev instance is created)
4. Click **"Create Rule"**

**What you can do**: React to instance creation, deletion, state changes, etc. Useful for automation.

**Example use case**: Auto-stop dev instances at night to save money. Auto-start them in the morning.

### Set Up Resource Manager (Optional)

Resource Manager runs Terraform in the cloud:

1. Go to **Developer Services** → **Resource Manager** → **Stacks**
2. Click **"Create Stack"**
3. **Source**: **Upload** (upload your Terraform files)
4. Upload your Terraform configuration
5. Configure variables
6. Click **"Create"**

**Why Resource Manager?** Runs Terraform in OCI instead of on your laptop. Better for teams and CI/CD.

**✅ Checkpoint**: Automation services configured (if you set them up). Your cloud is getting smarter.

## Final Verification

Let's make sure everything is set up:

**Complete checklist**:
- [ ] Monitoring dashboards created
- [ ] Alarms configured and tested
- [ ] Notification topics and subscriptions active
- [ ] Log analytics enabled
- [ ] Budgets created
- [ ] Cost analysis accessible
- [ ] Automation configured (if applicable)
- [ ] All resources tagged
- [ ] Documentation updated

**Test alarms**: Trigger a test alarm to make sure notifications work. You can temporarily set a very low threshold.

**Review dashboards**: Check that metrics are showing up. If not, wait a few minutes - metrics can be delayed.

**Check logs**: Make sure logs are being collected. Run a log query to verify.

## What You've Built - Complete Enterprise Cloud!

Congratulations! You've built a complete enterprise-grade OCI cloud from scratch!

### Day 1 - Foundation ✅
- Secure account setup
- Enterprise compartment hierarchy
- Comprehensive tagging strategy
- IAM groups and policies

### Day 2 - Networking ✅
- Platform and project VCNs
- Subnets (public, private, database)
- Gateways (Internet, NAT, Service)
- Route tables and security lists

### Day 3 - Security ✅
- OCI Vault for key management
- Cloud Guard for threat detection
- Security Zones for production
- Network Security Groups

### Day 4 - Compute ✅
- Compute instances
- Block storage
- Load balancers
- Autoscaling

### Day 5 - Operations ✅
- Monitoring dashboards
- Alarms and notifications
- Log analytics
- Cost management
- Automation

## Next Steps

Now that your cloud is set up:

1. **Deploy Applications**: Use your infrastructure to deploy actual applications
2. **Expand**: Add more projects, environments, or regions
3. **Optimize**: Review costs, right-size resources, optimize performance
4. **Automate**: Convert manual setup to Terraform (Infrastructure as Code)
5. **Monitor**: Regularly review dashboards, logs, and costs
6. **Maintain**: Keep documentation updated, review security regularly

## Resources

- **OCI Documentation**: [docs.oracle.com/iaas](https://docs.oracle.com/en-us/iaas/Content/home.htm)
- **Best Practices**: [OCI Best Practices](https://docs.oracle.com/en/solutions/oci-best-practices/)
- **Architecture Center**: [OCI Architecture Center](https://www.oracle.com/cloud/architecture-center/)

## You Did It! 🎉

You now have a production-ready, enterprise-grade OCI environment that demonstrates:
- Senior architect-level design
- Security best practices
- Operational excellence
- Cost optimization
- Scalability and reliability

**This is perfect for your portfolio and CV!** Recruiters will be impressed. You've shown you can design and build enterprise cloud infrastructure from scratch.

**Time to celebrate!** Then start deploying applications and showing off what you built. 🚀

Good luck with your career! You've got this.
