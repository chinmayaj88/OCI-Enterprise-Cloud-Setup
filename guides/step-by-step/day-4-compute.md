# Day 4 - Launching Compute Resources

Day 4 is where things get real - we're launching actual compute instances, setting up storage, configuring load balancers, and enabling autoscaling. This is the fun part where you see your infrastructure come to life.

**Time needed**: 2-3 hours. Instance creation takes time, but it's worth it.

**Before you start**: Make sure Day 3 (Security) is complete. You need Vault and NSGs set up.

## Getting Ready

Before we launch instances, let's gather what we need:
- Subnet OCIDs (from Day 2) - you'll need these
- NSG OCIDs (from Day 3) - for network security
- SSH key pair - to access instances
- Image selection - Oracle Linux is recommended

### Generate SSH Key Pair (If You Don't Have One)

You'll need an SSH key to access your instances. If you don't have one:

**On Linux/Mac**:
```bash
ssh-keygen -t rsa -b 2048 -f ~/.ssh/oci_key
# This creates:
# Public key: ~/.ssh/oci_key.pub (you'll paste this into OCI)
# Private key: ~/.ssh/oci_key (keep this secure - never share it!)
```

**On Windows**:
- Use PuTTYgen to generate keys
- Or use WSL (Windows Subsystem for Linux)
- Or OCI Console can generate a key pair for you

**Important**: Save your private key securely. If you lose it, you can't access your instances (unless you use console connection, but that's less convenient).

## Launching Your First Instance

Let's start with a development instance. Production will be similar, just with more restrictions.

### Create Development Instance

1. Go to **Compute** → **Instances**
2. Filter by **ecommerce-dev** compartment
3. Click **"Create Instance"**

### Configure Instance Details

Fill in the basics:
- **Name**: `ecommerce-dev-app-01` (clear naming helps later)
- **Compartment**: Select **ecommerce-dev**
- **Placement**: 
  - **Availability Domain**: **AD-1** (or let OCI choose - it's smart)
  - **Fault Domain**: Let OCI choose
- **Image**: Click **"Change Image"**
  - Select **Oracle Linux** (latest version - usually 8 or 9)
  - **Image Shape**: **VM.Standard.E2.1.Micro** (if you're on Free Tier) or **VM.Standard2.1** (paid)
  - Click **"Select Image"**
- **Shape**: 
  - **Shape Series**: **VM.Standard2**
  - **Shape**: **VM.Standard2.1** (1 OCPU, 15GB RAM - fine for dev)
  - Click **"Change Shape"** if you need something different
- Click **"Next"**

**Shape selection tip**: For dev, smaller is fine. For production, you'll want more resources. You can always resize later (though it requires stopping the instance).

### Configure Networking

This is where we use the networking we built in Day 2:

- **Virtual Cloud Network**: Select **ecommerce-prod-vcn** (or create a dev VCN if you want)
- **Subnet**: Select **ecommerce-prod-private-subnet** (private subnet - more secure)
- **Assign a public IPv4 address**: ❌ **No** (it's a private subnet - use NAT Gateway for internet access)
- **Network Security Groups**: Select **ecommerce-prod-app-nsg** (from Day 3 - this applies the NSG rules)
- Click **"Next"**

**Why no public IP?** Private subnets are more secure. Instances can still reach the internet through NAT Gateway, but nothing can reach them from the internet. Use a bastion host or VPN if you need SSH access.

### Add SSH Keys

This is how you'll access the instance:

- **SSH Key Source**: **Paste public keys** (easiest) or **Upload public key files**
- Paste your public key content (from `~/.ssh/oci_key.pub`)
  - It should look like: `ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQ...`
- Click **"Next"**

**Pro tip**: You can add multiple keys. Useful if multiple people need access.

### Configure Boot Volume

Storage for the operating system:

- **Use default boot volume settings**: ✅ **Yes** (recommended - 50GB is usually enough)
- **Encryption**: ✅ **Encrypt this volume with a key you manage**
  - **Encryption Key**: Select key from Vault (the one we created in Day 3)
- Click **"Next"**

**Why encrypt?** Security best practice. Plus, Security Zone (if you created one) requires it for production.

### Review and Create

1. Review all settings - make sure everything looks right
2. **Tags**: Add tags (important for cost tracking):
   - `org-tags.project` = `ecommerce`
   - `org-tags.env` = `dev`
   - `org-tags.owner` = `ecommerce-team`
   - `org-tags.cost_center` = `ecommerce-dev`
   - `org-tags.managed_by` = `manual`
3. Click **"Create Instance"**

### Wait for Provisioning

Instance creation takes 2-5 minutes. You'll see status change:
- **Provisioning** → **Starting** → **Running**

**While you wait**: Check the instance details. You can see the console connection, boot volume, networking, etc.

**✅ Checkpoint**: Development instance is running. You should see it in the instances list with status "Running".

## Launching Production Instance

Production is similar, but with stricter requirements:

1. **Create Instance**:
   - **Name**: `ecommerce-prod-app-01`
   - **Compartment**: **ecommerce-prod**
   - **Subnet**: **ecommerce-prod-private-subnet**
   - **Shape**: **VM.Standard2.2** (2 OCPUs, 30GB RAM - more resources for production)
   - **No Public IP**: ✅ (private subnet)
   - **NSG**: **ecommerce-prod-app-nsg**
   - **Encryption**: ✅ Required (Security Zone will enforce this)

2. **Security Zone validation**: If you created a Security Zone for `ecommerce-prod`, OCI will validate the instance:
   - Must have encryption enabled ✅
   - Must use Vault for keys ✅
   - No public IPs allowed ✅
   - If any requirement fails, OCI will reject the instance creation

**Why stricter?** Production is where your real users are. Security is critical.

**✅ Checkpoint**: Production instance created (or at least attempted - Security Zone will validate it).

## Setting Up Block Storage

Sometimes you need extra storage beyond the boot volume. That's what block volumes are for.

### Create Block Volume

1. Go to **Storage** → **Block Volumes**
2. Filter by **ecommerce-prod** compartment
3. Click **"Create Block Volume"**
4. Fill in:
   - **Name**: `ecommerce-prod-data-01`
   - **Compartment**: **ecommerce-prod**
   - **Volume Size**: **100 GB** (adjust based on your needs)
   - **Volume Performance**: **Balanced** (good for most cases) or **Higher Performance** (for production databases)
   - **Backup Policy**: Select **Bronze** (daily backups) or **Gold** (hourly - for critical data)
   - **Encryption**: ✅ **Encrypt this volume with a key you manage**
     - **Encryption Key**: Select key from Vault
5. Click **"Create Block Volume"**

**Wait time**: Volume creation takes 1-2 minutes. Status will be "Available" when ready.

### Attach Volume to Instance

Now let's attach it to your instance:

1. Go to **Compute** → **Instances** → **ecommerce-prod-app-01**
2. Click **"Attached Block Volumes"** in the left menu
3. Click **"Attach Block Volume"**
4. Fill in:
   - **Block Volume**: Select **ecommerce-prod-data-01**
   - **Attachment Type**: **Paravirtualized** (recommended - better performance)
   - **Access**: **Read/Write**
   - **Device Path**: Let OCI assign (it'll be something like `/dev/oracleoci/oraclevdb`)
5. Click **"Attach"**

### Mount the Volume in the OS

After attaching, you need to mount it in the operating system. SSH to your instance first (via bastion or console connection):

```bash
# SSH to instance first
# Check if volume is attached
lsblk

# You should see the new volume (e.g., /dev/oracleoci/oraclevdb)

# Partition and format (if it's a new volume)
sudo fdisk /dev/oracleoci/oraclevdb
# Follow prompts: n (new partition), p (primary), 1 (partition number), enter (defaults), w (write)

# Format the partition
sudo mkfs.ext4 /dev/oracleoci/oraclevdb1

# Create mount point
sudo mkdir /data

# Mount the volume
sudo mount /dev/oracleoci/oraclevdb1 /data

# Make it permanent (add to fstab)
echo '/dev/oracleoci/oraclevdb1 /data ext4 defaults,_netdev 0 2' | sudo tee -a /etc/fstab
```

**Verify**: Run `df -h` and you should see `/data` mounted with your volume size.

**✅ Checkpoint**: Block volume created, attached, and mounted. You now have extra storage.

## Setting Up Load Balancer

Load balancers distribute traffic across multiple instances. Essential for high availability.

### Create Load Balancer

1. Go to **Networking** → **Load Balancers**
2. Filter by **ecommerce-prod** compartment
3. Click **"Create Load Balancer"**
4. Fill in:
   - **Name**: `ecommerce-prod-lb`
   - **Compartment**: **ecommerce-prod**
   - **Load Balancer Type**: **Internet-facing** (or **Private** for internal-only)
   - **Shape**: **10 Mbps** (or higher for production - costs more but handles more traffic)
   - **Virtual Cloud Network**: **ecommerce-prod-vcn**
   - **Subnet 1**: **ecommerce-prod-public-subnet** (AD-1)
   - **Subnet 2**: **ecommerce-prod-public-subnet** (AD-2) - if you have multiple ADs
   - Click **"Next"**

**Why multiple subnets?** High availability. If one AD fails, the load balancer in the other AD keeps working.

### Configure Backend Servers

This is where you tell the load balancer which instances to send traffic to:

1. **Backend Set Name**: `ecommerce-prod-backend-set`
2. **Backend Servers**: Click **"Add Backends"**
   - Select your compute instances
   - **Port**: `8080` (or whatever port your app uses)
   - **Weight**: `1` (equal distribution - all instances get equal traffic)
3. **Health Check**:
   - **Protocol**: **HTTP**
   - **Port**: `8080`
   - **URL Path**: `/health` (or `/` if you don't have a health endpoint)
   - **Interval**: `10000` ms (check every 10 seconds)
4. Click **"Next"**

**Health checks**: The load balancer regularly checks if your instances are healthy. If an instance fails the health check, the load balancer stops sending traffic to it.

### Configure Listener

The listener is what receives incoming traffic:

1. **Listener Name**: `ecommerce-prod-listener`
2. **Protocol**: **HTTP** (or **HTTPS** if you have an SSL certificate)
3. **Port**: `80` (or `443` for HTTPS)
4. **Backend Set**: Select **ecommerce-prod-backend-set**
5. Click **"Next"**

**HTTPS later**: You can start with HTTP and add HTTPS later. You'll need an SSL certificate (from Let's Encrypt or a certificate authority).

### Review and Create

1. Review everything
2. Add tags (same as instances)
3. Click **"Create Load Balancer"**

**Wait time**: Load balancer creation takes 2-5 minutes. When ready, note the **Public IP Address** - that's what users will connect to.

**✅ Checkpoint**: Load balancer created. You should have a public IP address.

## Setting Up Autoscaling

Autoscaling automatically adds or removes instances based on demand. Saves money and handles traffic spikes.

### Create Instance Configuration

First, we need a template for what instances should look like:

1. Go to **Compute** → **Instance Configurations**
2. Filter by **ecommerce-prod** compartment
3. Click **"Create Instance Configuration"**
4. **Source**: **Existing Instance**
5. **Instance**: Select **ecommerce-prod-app-01** (the one we just created)
6. Click **"Next"**

**Review the configuration**: OCI will copy all settings from your instance (shape, image, networking, storage, etc.). Review and modify if needed.

7. **Name**: `ecommerce-prod-app-config`
8. **Compartment**: **ecommerce-prod**
9. Add tags
10. Click **"Create Instance Configuration"**

**What this does**: Creates a template. When autoscaling needs to add an instance, it uses this template.

### Create Instance Pool

Instance pools are groups of identical instances:

1. Go to **Compute** → **Instance Pools**
2. Click **"Create Instance Pool"**
3. Fill in:
   - **Name**: `ecommerce-prod-app-pool`
   - **Compartment**: **ecommerce-prod**
   - **Instance Configuration**: Select **ecommerce-prod-app-config**
   - **Placement Configuration**:
     - **Availability Domain**: **AD-1** and **AD-2** (if available - for high availability)
     - **Primary Subnet**: **ecommerce-prod-private-subnet**
   - **Size**: **2** (minimum instances - always keep at least 2 running)
4. Click **"Create Instance Pool"**

**Wait time**: Pool creation takes a few minutes. OCI will launch the minimum number of instances.

### Create Autoscaling Configuration

Now let's tell it when to scale:

1. Go to **Compute** → **Autoscaling Configurations**
2. Click **"Create Autoscaling Configuration"**
3. Fill in:
   - **Name**: `ecommerce-prod-autoscaling`
   - **Compartment**: **ecommerce-prod**
   - **Resource Type**: **Instance Pool**
   - **Instance Pool**: Select **ecommerce-prod-app-pool**
   - **Autoscaling Policy**:
     - **Policy Type**: **Threshold-based** (simplest - scales based on metrics)
     - **Scale-out Rule** (add instances when busy):
       - **Metric**: **CPU Utilization**
       - **Operator**: **Greater than**
       - **Threshold**: **75%** (if CPU is above 75%, add an instance)
       - **Action**: **Add 1 instance**
     - **Scale-in Rule** (remove instances when idle):
       - **Metric**: **CPU Utilization**
       - **Operator**: **Less than**
       - **Threshold**: **25%** (if CPU is below 25%, remove an instance)
       - **Action**: **Remove 1 instance**
   - **Limits**:
     - **Minimum**: **2** (never go below 2 instances)
     - **Maximum**: **10** (never go above 10 instances - prevents runaway costs)
4. Click **"Create Autoscaling Configuration"**

**How it works**: OCI monitors CPU utilization. If it goes above 75% for a while, it adds an instance. If it stays below 25%, it removes an instance. Simple but effective.

**Other metrics**: You can also scale based on memory, network, or custom metrics. CPU is usually the best starting point.

**✅ Checkpoint**: Autoscaling configured. Your infrastructure will now scale automatically!

## Quick Verification

Let's make sure everything works:

### Check Instances
- All instances should be **Running**
- Check console connections work
- Verify you can SSH (via bastion if needed)

### Check Storage
- Block volumes should be **Attached**
- Verify they're mounted in the OS (SSH and check `df -h`)

### Check Load Balancer
- Load balancer should be **Active**
- Test using the public IP address
- Verify health checks are passing (check backend set status)

### Check Autoscaling
- Instance pool should have minimum instances running
- Check autoscaling configuration is **Active**
- Monitor metrics (CPU should be visible)

## Common Issues

**"Can't SSH to instance"**
- Check SSH key is correct (the one you pasted during creation)
- Verify security list/NSG allows SSH (port 22) from your IP
- If instance is in private subnet, use bastion service or VPN
- Make sure instance is actually running (not stopped)

**"Block volume not mounting"**
- Check volume is attached (in instance details)
- Verify device path (might be different than expected)
- Check OS logs: `sudo dmesg | tail` or `sudo journalctl -xe`
- Make sure you created the file system (`mkfs`)

**"Load balancer health checks failing"**
- Verify backend instances are running
- Check health check URL is accessible (try `curl http://instance-ip:8080/health`)
- Verify security lists/NSGs allow health check traffic (from load balancer subnet)
- Make sure your application is actually listening on the port

**"Autoscaling not working"**
- Verify autoscaling configuration is **Active**
- Check metrics are being collected (go to Monitoring → Metrics)
- Verify instance pool has capacity (not at maximum)
- Review autoscaling logs (in instance pool details)

## What You've Built

Congratulations! You now have:
- ✅ Compute instances running (dev and prod)
- ✅ Block storage configured and mounted
- ✅ Load balancer distributing traffic
- ✅ Autoscaling handling demand automatically
- ✅ Production-ready compute infrastructure

**What's next?** [Day 5 - Operations](./day-5-operations.md). We'll set up monitoring, logging, and cost management.

**Time check**: How long did this take? If it took 3+ hours, that's normal - there's a lot to configure. If it took less than an hour, make sure you tested everything!

Ready for Day 5? Let's set up monitoring and operations! 📊
