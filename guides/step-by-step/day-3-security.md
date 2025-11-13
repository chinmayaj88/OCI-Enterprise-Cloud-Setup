# Day 3 - Locking Down Security

Day 3 is all about security. We're going to set up Vault for key management, enable Cloud Guard to watch for threats, create Security Zones to enforce policies, and set up Network Security Groups for fine-grained network control. This is important stuff - get it right and your cloud is much more secure.

**Time needed**: 2-3 hours. Security takes time, but it's worth it.

**Before you start**: Make sure Day 2 (Networking) is complete. You need your VCNs and subnets created.

## Setting Up OCI Vault

Vault is where you store encryption keys and secrets. Instead of hardcoding passwords or API keys in your code, you store them in Vault. Much more secure.

### Create the Vault

1. Go to **Identity & Security** → **Vault**
2. Make sure the compartment filter shows **platform-security**
3. Click **"Create Vault"**
4. Fill in:
   - **Name**: `platform-vault`
   - **Compartment**: Select **platform-security**
   - **Vault Type**: **Virtual Private Vault** (this is fine for most use cases)
     - **Note**: HSM (Hardware Security Module) is available if you need higher security, but it costs more and is usually overkill
5. Click **"Create Vault"**

**Wait time**: Vault creation takes 2-5 minutes. Grab a coffee. Status will change from "Creating" to "Active" when ready.

**Save the Vault OCID**: You'll need it later. Copy it and save it.

### Create Master Encryption Key

Now let's create an encryption key. This is what you'll use to encrypt data.

1. Click on **"platform-vault"**
2. Click **"Keys"** in the left menu
3. Click **"Create Key"**
4. Fill in:
   - **Name**: `platform-master-key`
   - **Key Shape**: **AES** (256-bit is recommended - strong enough for most things)
   - **Protection Mode**: **Software** (unless you're using HSM vault)
5. Click **"Create Key"**

**Verify**: Key should appear in the list with state "Enabled". Save the Key OCID.

### Enable Key Rotation (Recommended)

Keys should be rotated regularly. OCI can do this automatically.

1. Click on **"platform-master-key"**
2. Click **"Edit"**
3. **Automatic Key Rotation**: ✅ **Enable**
4. **Rotation Interval**: **90 days** (recommended - balances security and convenience)
5. Click **"Save Changes"**

**Why rotate keys?** If a key gets compromised, rotating it limits the damage. Plus, it's a compliance requirement for many organizations.

### Create a Test Secret (Optional)

Let's create a secret to see how it works:

1. In the vault, click **"Secrets"**
2. Click **"Create Secret"**
3. Fill in:
   - **Name**: `example-secret` (just for testing)
   - **Secret Type**: **Plain Text** or **Base64** (your choice)
   - **Secret Contents**: Enter a test value (like "my-secret-password")
   - **Encryption Key**: Select **platform-master-key**
4. Click **"Create Secret"**

**How to use secrets**: Your applications can retrieve secrets from Vault using the OCI SDK or API. Never hardcode secrets in your code.

**✅ Checkpoint**: Vault created with master key. You're storing secrets securely now!

## Enabling Cloud Guard

Cloud Guard watches your cloud for security issues. It's like having a security guard that never sleeps.

### Enable Cloud Guard

1. Go to **Identity & Security** → **Cloud Guard**
2. If it's not enabled, you'll see a "Get Started" or "Enable Cloud Guard" button
3. Click it
4. Fill in:
   - **Compartment**: Select **platform-security** (where Cloud Guard resources will live)
   - **Target Compartment**: Select **Root Compartment** (to monitor your entire tenancy)
5. Click **"Enable Cloud Guard"**

**Wait time**: Activation takes 5-10 minutes. Cloud Guard needs to set up detectors and start scanning.

### Verify Targets

1. In Cloud Guard, click **"Targets"**
2. You should see a default target for Root Compartment
3. Status should be **Active**

**What targets do**: They tell Cloud Guard which compartments to monitor. Root compartment target monitors everything.

**Optional**: You can add specific targets for individual compartments if you want more granular monitoring.

### Review Detector Recipes

Cloud Guard uses "detector recipes" to find problems:

1. Click **"Detector Recipes"**
2. You should see default recipes:
   - **OCI Configuration Detector Recipe**: Finds misconfigurations (like public buckets, missing encryption)
   - **OCI Activity Detector Recipe**: Finds suspicious activities (like unusual API calls)

**These are enabled by default** - that's good. They'll start finding issues automatically.

**Optional**: You can customize recipes to enable/disable specific detectors or adjust severity levels. For now, defaults are fine.

### Configure Responder Recipes

Responder recipes define what Cloud Guard does when it finds a problem:

1. Click **"Responder Recipes"**
2. Review the default rules:
   - Can mark resources for deletion
   - Can send notifications
   - Can trigger other actions

**Auto-response**: You can enable automated remediation, but **be careful**. Test in non-production first. You don't want Cloud Guard automatically deleting production resources.

**My recommendation**: Start with notifications only. Review findings manually, then enable auto-response once you're comfortable.

**✅ Checkpoint**: Cloud Guard enabled and watching for threats. It'll start finding issues soon.

## Setting Up Security Zones

Security Zones are like compartments with enforced security policies. You literally cannot create insecure resources in a Security Zone - OCI blocks it.

### Create Security Zone for Production

1. Go to **Identity & Security** → **Security Zones**
2. Click **"Create Security Zone"**
3. Fill in:
   - **Name**: `ecommerce-prod-security-zone`
   - **Compartment**: Select **ecommerce-prod**
   - **Security Zone Recipe**: Select **Maximum Security Zone Recipe** (recommended - enforces the strictest policies)
4. Click **"Create Security Zone"**

**What this does**: The Security Zone recipe enforces:
- No public IPs allowed
- Encryption required for all data
- Vault required for key management
- Cloud Guard must be enabled
- Comprehensive audit logging

**Verify**: Security Zone should appear with status "Active".

### Understand What Security Zones Do

1. Click on **"ecommerce-prod-security-zone"**
2. Review the enforced policies:
   - **No Public IPs**: You can't create instances with public IPs
   - **Encryption Required**: All storage must be encrypted
   - **Vault Required**: Must use OCI Vault for keys
   - **Cloud Guard Enabled**: Security monitoring is mandatory
   - **Audit Logging**: Everything is logged

**The impact**: Any resource you try to create in `ecommerce-prod` will be validated. If it doesn't meet security requirements, OCI will reject it. This is good - it prevents mistakes.

**Example**: Try creating a compute instance in `ecommerce-prod` without encryption. OCI will block it. That's Security Zone working.

**✅ Checkpoint**: Security Zone created. Production compartment is now protected.

## Setting Up Network Security Groups

NSGs give you fine-grained network control. Instead of subnet-level rules (Security Lists), you can control access at the resource level.

### Create Web Tier NSG

1. Go to **Networking** → **Network Security Groups**
2. Filter by **ecommerce-prod** compartment
3. Click **"Create Network Security Group"**
4. Fill in:
   - **Name**: `ecommerce-prod-web-nsg`
   - **Compartment**: **ecommerce-prod**
   - **VCN**: Select **ecommerce-prod-vcn**
5. Click **"Create Network Security Group"**

### Add Ingress Rules (What Can Come In)

1. Click on **"ecommerce-prod-web-nsg"**
2. Click **"Add Ingress Rules"**
3. **Rule 1** (HTTP from Internet):
   - **Source Type**: **CIDR**
   - **Source CIDR**: `0.0.0.0/0` (from anywhere - it's public)
   - **IP Protocol**: **TCP**
   - **Destination Port Range**: `80`
   - **Description**: "Allow HTTP from internet"
   - Click **"Add Ingress Rules"**
4. **Rule 2** (HTTPS from Internet):
   - **Source Type**: **CIDR**
   - **Source CIDR**: `0.0.0.0/0`
   - **IP Protocol**: **TCP**
   - **Destination Port Range**: `443`
   - **Description**: "Allow HTTPS from internet"
   - Click **"Add Ingress Rules"**
5. Click **"Save Changes"**

### Add Egress Rules (What Can Go Out)

1. Click **"Add Egress Rules"**
2. **Rule 1** (To App Tier):
   - **Destination Type**: **NSG** (this is the cool part - you can reference other NSGs!)
   - **Destination NSG**: We'll create the app NSG next, so you can come back and add this
   - **IP Protocol**: **TCP**
   - **Destination Port Range**: `8080` (or whatever port your app uses)
   - **Description**: "Allow traffic to app tier"
   - Click **"Add Egress Rules"**
3. Click **"Save Changes"**

**Pro tip**: You can reference other NSGs in rules. This makes it easy to say "web tier can talk to app tier" without worrying about IP addresses.

### Create Application Tier NSG

1. Click **"Create Network Security Group"**
2. Fill in:
   - **Name**: `ecommerce-prod-app-nsg`
   - **VCN**: **ecommerce-prod-vcn**
3. Click **"Create Network Security Group"**

### Add Rules for App Tier

**Ingress Rules**:
- From Web Tier: Allow traffic from web NSG on port 8080
- From App Tier: Allow internal app tier communication (app servers talking to each other)

**Egress Rules**:
- To DB Tier: Allow traffic to database NSG on port 3306 (MySQL) or 1521 (Oracle)
- To Internet: Allow outbound (for updates, API calls) - this goes through NAT Gateway

### Create Database Tier NSG

1. Click **"Create Network Security Group"**
2. Fill in:
   - **Name**: `ecommerce-prod-db-nsg`
   - **VCN**: **ecommerce-prod-vcn**
3. Click **"Create Network Security Group"**

### Add Rules for DB Tier (Very Restrictive)

**Ingress Rules**:
- From App Tier ONLY: Allow traffic from app NSG on port 3306 (or 1521)
- Nothing else. Database should only accept connections from application servers.

**Egress Rules**:
- To App Tier: Allow responses to app tier
- No internet. Database should never reach the internet.

**Why so restrictive?** Databases are sensitive. If someone compromises your database, you're in big trouble. Limit access as much as possible.

### Attach NSGs to Resources

NSGs are attached when you create compute instances (we'll do this in Day 4):

- Web tier instances → attach web NSG
- App tier instances → attach app NSG
- Database instances → attach db NSG

**You can also attach them later**: Go to the instance → Attached VNICs → Edit → Add NSG.

**✅ Checkpoint**: NSGs created for three-tier architecture. Network is micro-segmented now.

## Enabling Audit Logging

Audit logging records everything. Who did what, when, where. Important for compliance and security.

### Verify Audit is Enabled

1. Go to **Governance & Administration** → **Audit**
   - Or: **Identity & Security** → **Audit**
2. **Good news**: Audit is enabled by default in OCI. You don't need to enable it.
3. Click **"Audit Events"** to see recent events

**What gets logged**: All API calls, all administrative actions, all resource changes. Everything.

### Review Audit Events

1. Click **"Audit Events"** to view recent events
2. You'll see:
   - **Who**: Which user made the call
   - **What**: What action they performed
   - **When**: Timestamp
   - **Where**: Which compartment/resource

**This is useful**: If something goes wrong, audit logs tell you exactly what happened.

### Configure Audit Retention

1. Go to **Governance & Administration** → **Audit** → **Configuration**
2. **Default retention**: 365 days (1 year)
3. You can extend this for compliance requirements

**Export logs** (optional): You can export audit logs to Object Storage or integrate with external SIEM systems if needed.

**✅ Checkpoint**: Audit logging is working. Everything is being logged.

## Quick Security Review

Let's make sure everything is in place:

**Security checklist**:
- [ ] OCI Vault created with master key
- [ ] Key rotation enabled (90 days)
- [ ] Cloud Guard enabled and monitoring
- [ ] Security Zone created for production
- [ ] NSGs created (web, app, db)
- [ ] Audit logging verified
- [ ] All resources tagged

**Test Security Zone** (optional):
- Try creating a resource in `ecommerce-prod` without encryption
- OCI should reject it
- This confirms Security Zone is working

**Review Cloud Guard findings**:
- Go to **Cloud Guard** → **Problems**
- Review any detected issues
- Address critical findings (they're usually right)

**Verify NSG rules**:
- Review NSG rules for correctness
- Make sure least privilege is applied (database is most restrictive)

## Common Issues

**"Can't create Vault"**
- Check you have proper IAM permissions
- Make sure you're in platform-security compartment
- Check service limits (you might have hit a limit)

**"Cloud Guard not finding issues"**
- Cloud Guard needs time to scan (15-30 minutes after enabling)
- Make sure targets are configured correctly
- Check that detectors are enabled

**"Security Zone blocking legitimate resources"**
- Review Security Zone recipe requirements
- Make sure resources meet all requirements (encryption, Vault, etc.)
- You might need to adjust the Security Zone recipe (but be careful - don't weaken security)

**"NSG rules not working"**
- Make sure NSG is attached to the resource VNIC
- Check rules are saved correctly
- Verify source/destination are correct
- Rules can take a few seconds to apply

## What You've Built

Congratulations! You now have:
- ✅ OCI Vault for secure key and secret management
- ✅ Cloud Guard watching for threats
- ✅ Security Zones enforcing policies
- ✅ Network Security Groups for micro-segmentation
- ✅ Comprehensive audit logging
- ✅ Defense-in-depth security architecture

**What's next?** [Day 4 - Compute](./day-4-compute.md). We'll launch compute instances and set up storage.

**Time check**: How long did this take? If it took 3+ hours, that's fine - security is important. If it took less than an hour, double-check you did everything!

Ready for Day 4? Let's launch some compute! 🚀
