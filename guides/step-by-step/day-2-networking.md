# Day 2 - Building Your Network

Alright, Day 2 is all about networking. This is where things get interesting. We're going to create VCNs, subnets, gateways, and route tables. It might seem complex, but once you understand the pattern, it's pretty straightforward.

**Time needed**: 3-4 hours. Networking takes time, but get it right and everything else becomes easier.

**Before you start**: Make sure Day 1 is complete. You need your compartments created. If not, go back and finish Day 1 first.

## What We're Building

Here's the network structure we're creating:

```
Platform VCN (10.0.0.0/16)
├── Public Subnet (10.0.1.0/24)      # Load balancers, bastion
├── Private Subnet (10.0.10.0/24)    # Application servers
└── DB Subnet (10.0.20.0/24)         # Databases

Ecommerce VCN (10.1.0.0/16)
├── Public Subnet (10.1.1.0/24)
├── Private Subnet (10.1.10.0/24)
└── DB Subnet (10.1.20.0/24)
```

**Why two VCNs?** Platform VCN is for shared services. Ecommerce VCN is for the ecommerce project. Keeps things separate and organized.

## Planning Your IP Addresses (CIDR)

Before we start creating things, let's plan your IP addresses. This is important - get it wrong and you'll have to recreate everything later.

### My CIDR Plan

I use a simple pattern:
- **Platform VCN**: `10.0.0.0/16` (that's 65,536 IPs - way more than you need, but gives room to grow)
  - Public subnet: `10.0.1.0/24` (256 IPs)
  - Private subnet: `10.0.10.0/24` (256 IPs)
  - DB subnet: `10.0.20.0/24` (256 IPs)
  - I leave `10.0.0.0/24` and some others reserved for future use

- **Ecommerce VCN**: `10.1.0.0/16`
  - Public: `10.1.1.0/24`
  - Private: `10.1.10.0/24`
  - DB: `10.1.20.0/24`

- **Reserved for future projects**:
  - `10.2.0.0/16` - Finance
  - `10.3.0.0/16` - Analytics
  - `10.4.0.0/16` - HR
  - `192.168.0.0/16` - For VPN/on-premises connectivity

**Why this pattern?** Easy to remember. Platform is 10.0.x.x, ecommerce is 10.1.x.x. When you see an IP, you know which VCN it's in.

**Write this down**: Create a quick reference document with your CIDR plan. You'll need it later.

**✅ Checkpoint**: CIDR plan documented. Make sure there are no overlaps.

## Creating the Platform VCN

Let's start with the platform VCN. This is where shared services will live.

### Step 1: Create the VCN

1. Go to **Networking** → **Virtual Cloud Networks**
2. Make sure you're in the right region (check the top navigation bar)
3. Use the compartment filter and select **platform-network** compartment
4. Click **"Create Virtual Cloud Network"**
5. Choose **"Create VCN with Internet Connectivity"** - this automatically creates an Internet Gateway, which is handy
6. Click **"Next"**

### Step 2: Configure VCN Details

Fill in:
- **Name**: `platform-vcn`
- **Compartment**: Select **platform-network**
- **IPv4 CIDR Block**: `10.0.0.0/16`
- **DNS Label**: `platformvcn` (optional, but useful for internal DNS)
- **Use DNS Hostnames in this VCN**: ✅ **Enable** (makes things easier later)
- Click **"Next"**

### Step 3: Configure Gateways

The wizard will ask about gateways. Here's what to choose:

- **Create Internet Gateway**: ✅ **Yes** (needed for public subnets)
- **Create NAT Gateway**: ✅ **Yes** (needed for private subnets to reach internet)
  - **NAT Gateway Name**: `platform-nat-gateway`
  - The public subnet for NAT will be created automatically - that's fine
- **Create Service Gateway**: ✅ **Yes** (needed for accessing OCI services like Object Storage)
- Click **"Next"**

**Why all three?** Internet Gateway for public access, NAT Gateway for private outbound, Service Gateway for OCI services. You'll use all of them.

### Step 4: Review and Create

Review everything, then click **"Create"**. It'll take 30-60 seconds to create.

### Step 5: Verify What Got Created

After creation, click on **"platform-vcn"** to see the details. You should see:
- Internet Gateway (created automatically)
- NAT Gateway (created automatically)
- Service Gateway (created automatically)
- Default route tables (one for public, one for private)
- Default security lists

**Save the VCN OCID**: You'll need it later. Copy it and save it somewhere.

**✅ Checkpoint**: Platform VCN created with all gateways. Everything should be in "Available" state.

## Creating Subnets

Now let's create the subnets. We need three: public, private, and database.

### Create Public Subnet

1. In the **platform-vcn** details page, click **"Subnets"** in the left menu
2. Click **"Create Subnet"**
3. Fill in:
   - **Name**: `platform-public-subnet`
   - **Subnet Type**: **Regional** (this spans all Availability Domains - recommended for high availability)
   - **IPv4 CIDR Block**: `10.0.1.0/24`
   - **Route Table**: Select the **Default Route Table for platform-vcn** (this one has the Internet Gateway route)
   - **Subnet Access**: **Public Subnet** (allows public IPs)
   - **Security List**: Select **Default Security List for platform-vcn** (we'll create custom ones later)
4. Click **"Create Subnet"**

**Verify**: Subnet should appear with status "Available". Save the subnet OCID.

### Create Private Subnet

1. Click **"Create Subnet"** again
2. Fill in:
   - **Name**: `platform-private-subnet`
   - **Subnet Type**: **Regional**
   - **IPv4 CIDR Block**: `10.0.10.0/24`
   - **Route Table**: We'll use the default for now, then create a custom one (see next section)
   - **Subnet Access**: **Private Subnet** (no public IPs)
   - **Security List**: **Default Security List**
3. Click **"Create Subnet"**

### Create Database Subnet

1. Click **"Create Subnet"** again
2. Fill in:
   - **Name**: `platform-db-subnet`
   - **Subnet Type**: **Regional**
   - **IPv4 CIDR Block**: `10.0.20.0/24`
   - **Route Table**: Default for now (we'll create a custom one with no internet)
   - **Subnet Access**: **Private Subnet**
   - **Security List**: **Default Security List**
3. Click **"Create Subnet"**

### Tag the Subnets

Let's tag them for cost tracking:

1. Click on **"platform-public-subnet"**
2. Click **"Edit Tags"**
3. Add tags:
   - `org-tags.project` = `platform`
   - `org-tags.env` = `shared`
   - `org-tags.owner` = `platform-team`
   - `org-tags.cost_center` = `platform-ops`
   - `org-tags.managed_by` = `manual`
4. Click **"Save Changes"**

**Repeat for the other two subnets**: Private and DB subnets get the same tags.

**✅ Checkpoint**: All three subnets created and tagged. You should see public, private, and DB subnets in the list.

## Setting Up Route Tables

Route tables control where traffic goes. We need custom route tables for private and DB subnets.

### Create Private Route Table

1. In **platform-vcn**, click **"Route Tables"** in the left menu
2. Click **"Create Route Table"**
3. Fill in:
   - **Name**: `platform-private-route-table`
   - **Compartment**: **platform-network**
4. Click **"Create Route Table"**

### Add Routes to Private Route Table

Now we'll add routes so private subnets can reach the internet (via NAT) and OCI services:

1. Click on **"platform-private-route-table"**
2. Click **"Add Route Rules"**
3. **Route Rule 1** (Internet via NAT):
   - **Target Type**: **NAT Gateway**
   - **Destination Type**: **CIDR Block**
   - **Destination CIDR Block**: `0.0.0.0/0` (this means "everything else")
   - **Target NAT Gateway**: Select **platform-nat-gateway**
   - Click **"Add Route Rules"**
4. **Route Rule 2** (OCI Services):
   - **Target Type**: **Service Gateway**
   - **Destination Type**: **Service CIDR**
   - **Destination Service**: **All Services in Oracle Services Network**
   - **Target Service Gateway**: Select **platform Service Gateway**
   - Click **"Add Route Rules"**
5. Click **"Save Changes"**

**What this does**: Private subnet can reach the internet (outbound only, through NAT) and can access OCI services (Object Storage, etc.) without going through the internet.

### Create Database Route Table

1. Click **"Create Route Table"**
2. Fill in:
   - **Name**: `platform-db-route-table`
3. Click **"Create Route Table"**

### Add Routes to DB Route Table

Database subnets should NOT have internet access. Only OCI services:

1. Click on **"platform-db-route-table"**
2. Click **"Add Route Rules"**
3. **Route Rule** (OCI Services only):
   - **Target Type**: **Service Gateway**
   - **Destination Type**: **Service CIDR**
   - **Destination Service**: **All Services in Oracle Services Network**
   - **Target Service Gateway**: Select **platform Service Gateway**
   - Click **"Add Route Rules"**
4. Click **"Save Changes"**

**Important**: No internet gateway route! Databases should never have internet access. Only OCI services.

### Associate Route Tables with Subnets

Now we need to tell the subnets which route table to use:

1. Go to **Subnets** → **platform-private-subnet**
2. Click **"Edit"**
3. **Route Table**: Select **platform-private-route-table**
4. Click **"Save Changes"**

**Repeat for DB subnet**:
1. **Subnets** → **platform-db-subnet** → **Edit**
2. **Route Table**: Select **platform-db-route-table**
3. Click **"Save Changes"**

**Public subnet**: Already uses the default route table (which has Internet Gateway route). That's fine, leave it.

**✅ Checkpoint**: Route tables created and associated. Private subnet uses NAT, DB subnet has no internet.

## Creating Ecommerce VCN

Now let's create the ecommerce VCN. Same process, different compartment and CIDR.

### Create Ecommerce VCN

1. Go to **Networking** → **Virtual Cloud Networks**
2. Filter by **ecommerce-prod** compartment (or ecommerce compartment)
3. Click **"Create Virtual Cloud Network"**
4. Choose **"Create VCN with Internet Connectivity"**
5. Fill in:
   - **Name**: `ecommerce-prod-vcn`
   - **Compartment**: **ecommerce-prod**
   - **IPv4 CIDR Block**: `10.1.0.0/16`
   - **DNS Label**: `ecommerceprodvcn`
   - **Use DNS Hostnames**: ✅ **Enable**
6. Click **"Next"**
7. Configure gateways (same as platform):
   - Internet Gateway: ✅ **Yes**
   - NAT Gateway: ✅ **Yes** (name: `ecommerce-prod-nat-gateway`)
   - Service Gateway: ✅ **Yes**
8. Click **"Next"** → **"Create"**

### Create Ecommerce Subnets

Same structure as platform:
1. **Public Subnet**: `ecommerce-prod-public-subnet` - `10.1.1.0/24`
2. **Private Subnet**: `ecommerce-prod-private-subnet` - `10.1.10.0/24`
3. **DB Subnet**: `ecommerce-prod-db-subnet` - `10.1.20.0/24`

Follow the same process as platform subnets. Use regional subnets, tag them with:
- `org-tags.project` = `ecommerce`
- `org-tags.env` = `prod`
- `org-tags.owner` = `ecommerce-team`
- `org-tags.cost_center` = `ecommerce-prod`

### Configure Ecommerce Route Tables

Create the same route tables:
- Private route table with NAT and Service Gateway routes
- DB route table with Service Gateway only (no internet)

Associate them with the subnets.

**✅ Checkpoint**: Ecommerce VCN created with subnets and route tables. Should match platform structure.

## Setting Up Security Lists

Security lists are like firewalls at the subnet level. We'll create custom ones for better control.

### Create Public Security List

1. In **platform-vcn**, click **"Security Lists"**
2. Click **"Create Security List"**
3. Fill in:
   - **Name**: `platform-public-security-list`
   - **Compartment**: **platform-network**
4. Click **"Create Security List"**

### Add Ingress Rules (Inbound Traffic)

1. Click on **"platform-public-security-list"**
2. Click **"Add Ingress Rules"**
3. **Rule 1** (HTTP):
   - **Source Type**: **CIDR**
   - **Source CIDR**: `0.0.0.0/0` (from anywhere - it's public)
   - **IP Protocol**: **TCP**
   - **Destination Port Range**: `80`
   - **Description**: "Allow HTTP from internet"
   - Click **"Add Ingress Rules"**
4. **Rule 2** (HTTPS):
   - **Source Type**: **CIDR**
   - **Source CIDR**: `0.0.0.0/0`
   - **IP Protocol**: **TCP**
   - **Destination Port Range**: `443`
   - **Description**: "Allow HTTPS from internet"
   - Click **"Add Ingress Rules"**
5. Click **"Save Changes"**

### Add Egress Rules (Outbound Traffic)

1. Click **"Add Egress Rules"**
2. **Rule 1** (All Traffic):
   - **Destination Type**: **CIDR**
   - **Destination CIDR**: `0.0.0.0/0` (to anywhere)
   - **IP Protocol**: **All Protocols**
   - **Description**: "Allow all outbound traffic"
   - Click **"Add Egress Rules"**
3. Click **"Save Changes"**

**Why allow all outbound?** Public subnets need to respond to requests. This is normal for public-facing resources.

### Create Private Security List

1. Click **"Create Security List"**
2. **Name**: `platform-private-security-list`
3. Click **"Create Security List"**

### Add Ingress Rules for Private Subnet

1. Click on **"platform-private-security-list"**
2. **Rule 1** (From Public Subnet):
   - **Source Type**: **CIDR**
   - **Source CIDR**: `10.0.1.0/24` (public subnet)
   - **IP Protocol**: **TCP**
   - **Destination Port Range**: `8080` (or whatever port your app uses)
   - **Description**: "Allow traffic from public subnet"
   - Click **"Add Ingress Rules"**
3. **Rule 2** (From Private Subnet - Internal):
   - **Source Type**: **CIDR**
   - **Source CIDR**: `10.0.10.0/24` (private subnet itself)
   - **IP Protocol**: **All Protocols**
   - **Description**: "Allow internal private subnet traffic"
   - Click **"Add Ingress Rules"**
4. Click **"Save Changes"**

**Egress**: Allow all outbound (for NAT Gateway access).

### Create Database Security List

1. Click **"Create Security List"**
2. **Name**: `platform-db-security-list`
3. Click **"Create Security List"**

### Add Ingress Rules for DB Subnet (Very Restrictive)

1. Click on **"platform-db-security-list"**
2. **Rule 1** (From Private Subnet Only):
   - **Source Type**: **CIDR**
   - **Source CIDR**: `10.0.10.0/24` (private subnet ONLY - not public!)
   - **IP Protocol**: **TCP**
   - **Destination Port Range**: `3306` (MySQL) or `1521` (Oracle) - adjust for your database
   - **Description**: "Allow database access from private subnet only"
   - Click **"Add Ingress Rules"**
3. Click **"Save Changes"**

**Egress**: Allow outbound to private subnet only. Database shouldn't reach the internet.

**Why so restrictive?** Databases are sensitive. Only allow access from application servers (private subnet), never from public.

### Associate Security Lists with Subnets

1. **Subnets** → **platform-public-subnet** → **Edit**
   - **Security Lists**: Select **platform-public-security-list**
   - Click **"Save Changes"**

2. **Subnets** → **platform-private-subnet** → **Edit**
   - **Security Lists**: Select **platform-private-security-list**
   - Click **"Save Changes"**

3. **Subnets** → **platform-db-subnet** → **Edit**
   - **Security Lists**: Select **platform-db-security-list**
   - Click **"Save Changes"**

**✅ Checkpoint**: Security lists created and associated. Each subnet type has appropriate rules.

## Quick Verification

Let's make sure everything is set up correctly:

### Check VCNs
- Platform VCN: `10.0.0.0/16` - Available
- Ecommerce VCN: `10.1.0.0/16` - Available

### Check Subnets
- Platform: public (`10.0.1.0/24`), private (`10.0.10.0/24`), DB (`10.0.20.0/24`)
- Ecommerce: public (`10.1.1.0/24`), private (`10.1.10.0/24`), DB (`10.1.20.0/24`)
- All should be Regional and Available

### Check Gateways
- Both VCNs should have: Internet Gateway, NAT Gateway, Service Gateway
- All should be Available

### Check Route Tables
- Public route tables: Have Internet Gateway route (`0.0.0.0/0` → IGW)
- Private route tables: Have NAT Gateway and Service Gateway routes
- DB route tables: Have Service Gateway only (no internet)

If everything checks out, you're good!

## Common Issues

**"CIDR already in use"**
- Check if you already have a VCN with that CIDR
- Make sure there are no overlaps
- Use a different CIDR block

**"Subnet creation fails"**
- Make sure CIDR is within VCN CIDR (e.g., `10.0.1.0/24` is within `10.0.0.0/16`)
- Check subnet doesn't overlap with existing subnets
- Make sure route table exists

**"Can't associate route table"**
- Route table must be in the same VCN
- Check route table exists and is Available
- Subnet can't be in use (delete resources first if needed)

**"Security list rules not working"**
- Make sure rules are saved (click "Save Changes")
- Check source/destination CIDRs are correct
- Verify security list is associated with subnet
- Rules can take a few seconds to apply

## What You've Built

Congratulations! You now have:
- ✅ Platform VCN with subnets and gateways
- ✅ Ecommerce VCN with subnets and gateways
- ✅ Route tables configured (public, private, DB)
- ✅ Security lists configured (public, private, DB)
- ✅ Network foundation ready for compute resources

**What's next?** [Day 3 - Security](./day-3-security.md). We'll set up Vault, Cloud Guard, and Security Zones.

**Time check**: How long did this take? If it took 4+ hours, that's normal - networking is complex. If it took less than 2 hours, double-check you did everything!

Ready for Day 3? Let's lock down security! 🔒
