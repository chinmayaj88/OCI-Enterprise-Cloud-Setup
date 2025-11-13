# Day 1 - Building the Foundation

Alright, let's build the foundation of your enterprise cloud. This is Day 1, and it's probably the most important day. Get this right, and everything else becomes easier. Mess this up, and you'll be fixing it later.

**Time needed**: 2-3 hours. Don't rush - take your time and understand what you're doing.

**Before you start**: Make sure you've completed the account setup. Root user secured, IAM admin user created, MFA enabled. If not, go back and do that first.

## Quick Check: Is Your Account Secure?

Before we start building, let's make sure your account is locked down. This should be done from the account setup guide, but let's verify.

### Check Root User Security

1. Sign in as root user (yes, root - we're just checking)
2. Go to **Identity & Security** → **Domains** → **Default** → **Users** → Click your root user
3. Check MFA is **Enabled** - if not, enable it now (see account setup guide)
4. Check recovery email and phone are set

**Why this matters**: Root user is powerful. If someone gets it, they own everything. Lock it down.

### Check IAM Admin User

1. Sign out and sign back in as your IAM admin user (not root)
2. You should see full console access - all menu items visible
3. Check MFA is enabled for admin user too
4. Test MFA by signing out and back in

**From now on**: Use the IAM admin user for everything. Only use root when you absolutely have to.

**✅ Checkpoint**: Both users have MFA, recovery options set, and you can sign in as admin user.

## Creating Your Compartment Structure

Compartments are like folders for organizing your cloud resources. Instead of everything at the root level, you organize things into compartments. Makes management way easier.

### What We're Building

Here's the structure we're creating:

```
Root (Tenancy)
├── platform/              # All the shared stuff
│   ├── platform-network/  # Networking resources
│   ├── platform-security/ # Security services
│   ├── platform-operations/ # Monitoring, automation
│   └── platform-sandbox/   # Where I test things
└── projects/              # Your actual applications
    └── ecommerce/
        ├── ecommerce-dev/    # Development
        ├── ecommerce-stage/  # Staging
        └── ecommerce-prod/    # Production
```

**Why this structure?** Keeps platform stuff separate from projects. Makes it easy to add new projects later. Better for cost tracking and security.

### Step 1: Create Top-Level Compartments

First, we'll create the main compartments under root.

#### Create "platform" Compartment

1. Go to **Identity & Security** → **Compartments**
2. Make sure you're viewing **Root Compartment** (check the breadcrumb at the top)
3. Click **"Create Compartment"**
4. Fill in:
   - **Name**: `platform` (lowercase, no spaces)
   - **Description**: "Platform infrastructure and shared services"
   - **Parent Compartment**: Select **Root Compartment**
5. Click **"Create Compartment"**

**Save the OCID**: After creation, click on the compartment and copy its OCID. You'll need it later. I keep all OCIDs in a password manager.

#### Create "projects" Compartment

1. Still on the Compartments page, click **"Create Compartment"** again
2. Fill in:
   - **Name**: `projects`
   - **Description**: "Parent compartment for all application projects"
   - **Parent Compartment**: Select **Root Compartment**
3. Click **"Create Compartment"**

**Verify**: You should now see both `platform` and `projects` under Root. Save their OCIDs.

### Step 2: Create Platform Sub-Compartments

Now we'll create the sub-compartments under "platform".

#### Create "platform-network"

1. Click on the **"platform"** compartment (you'll see it's empty)
2. Click **"Create Compartment"**
3. Fill in:
   - **Name**: `platform-network`
   - **Description**: "Shared networking: VCNs, gateways, load balancers"
   - **Parent Compartment**: Should already show **platform** (if not, select it)
4. Click **"Create Compartment"**

**What goes here**: VCNs, subnets, gateways, load balancers - all the networking stuff that's shared.

#### Create "platform-security"

1. Still in the platform compartment view, click **"Create Compartment"** again
2. Fill in:
   - **Name**: `platform-security`
   - **Description**: "Security services: Vault, Cloud Guard, Security Zones"
   - **Parent Compartment**: **platform**
3. Click **"Create Compartment"**

**What goes here**: Vault (encryption keys), Cloud Guard, Security Zones, audit logging. Critical security stuff.

#### Create "platform-operations"

1. Click **"Create Compartment"** again
2. Fill in:
   - **Name**: `platform-operations`
   - **Description**: "Operations: Monitoring, alarms, automation, dashboards"
   - **Parent Compartment**: **platform**
3. Click **"Create Compartment"**

**What goes here**: Monitoring dashboards, alarms, automation functions, Resource Manager stacks.

#### Create "platform-sandbox"

1. Click **"Create Compartment"** one more time
2. Fill in:
   - **Name**: `platform-sandbox`
   - **Description**: "Testing environment - safe to break things"
   - **Parent Compartment**: **platform**
3. Click **"Create Compartment"**

**What goes here**: My testing playground. Network experiments, IAM policy testing, trying new things without breaking production.

**Verify**: Under platform, you should now see: network, security, operations, sandbox. Save all the OCIDs.

### Step 3: Create Project Compartments

Now let's create the project structure. We'll use "ecommerce" as an example, but you can use any project name.

#### Create "ecommerce" Project

1. Navigate back to Root (click "Compartments" in breadcrumb or go to Identity & Security → Compartments)
2. Click on **"projects"** compartment
3. Click **"Create Compartment"**
4. Fill in:
   - **Name**: `ecommerce` (or your project name)
   - **Description**: "Ecommerce application project"
   - **Parent Compartment**: Select **projects**
5. Click **"Create Compartment"**

#### Create Environment Compartments

Now we'll create dev, stage, and prod environments under ecommerce.

1. Click on the **"ecommerce"** compartment
2. Create **"ecommerce-dev"**:
   - Click **"Create Compartment"**
   - **Name**: `ecommerce-dev`
   - **Description**: "Ecommerce development environment"
   - **Parent**: **ecommerce**
   - Click **"Create Compartment"**

3. Create **"ecommerce-stage"**:
   - Click **"Create Compartment"**
   - **Name**: `ecommerce-stage`
   - **Description**: "Ecommerce staging environment"
   - **Parent**: **ecommerce**
   - Click **"Create Compartment"**

4. Create **"ecommerce-prod"**:
   - Click **"Create Compartment"**
   - **Name**: `ecommerce-prod`
   - **Description**: "Ecommerce production environment"
   - **Parent**: **ecommerce**
   - Click **"Create Compartment"**

**Verify the structure**: You should have ecommerce → dev, stage, prod. Save all OCIDs.

**Pro tip**: While you're creating these, copy each OCID as you go. Easier than going back later to find them all.

**✅ Checkpoint**: All compartments created. Structure should match the design above.

## Setting Up Tags (For Cost Tracking)

Tags are like labels you put on resources. They help you track costs, organize things, and automate stuff. I didn't tag properly at first, and I regretted it later when I couldn't figure out what was costing what.

### Create Tag Namespace

A tag namespace is like a container for your tags. All your organizational tags go under one namespace.

1. Go to **Governance & Administration** → **Tagging** → **Tag Namespaces**
   - Or: **Identity & Security** → **Tag Namespaces**
2. Click **"Create Tag Namespace"**
3. Fill in:
   - **Name**: `org-tags` (must be unique across your tenancy)
   - **Description**: "Organizational tags for cost tracking and governance"
   - **Compartment**: Select **Root Compartment**
4. Click **"Create Tag Namespace"**

**If name is taken**: Try `org-tags-<yourname>` or something unique. Namespace names must be unique across the entire tenancy.

### Create Tag Keys

Now we'll create the actual tags. Think of these as the categories you'll use.

#### Create "project" Tag

1. Click on **"org-tags"** namespace
2. Click **"Create Tag Key"**
3. Fill in:
   - **Name**: `project`
   - **Description**: "Project or application name"
   - **Tag Value Type**: **String** (free-form text)
   - **Cost Tracking**: ✅ **Enable** (this lets you track costs by project)
4. Click **"Create Tag Key"**

#### Create "env" Tag

1. Click **"Create Tag Key"** again
2. Fill in:
   - **Name**: `env`
   - **Description**: "Environment: dev, stage, prod, sandbox"
   - **Tag Value Type**: **Enum** (restricted values - pick from a list)
   - **Enum Values**: Add these one by one:
     - `dev`
     - `stage`
     - `prod`
     - `sandbox`
     - `shared` (for platform stuff)
   - **Cost Tracking**: ✅ **Enable**
3. Click **"Create Tag Key"**

**Why Enum?** Prevents typos. If you type "deve" instead of "dev", it won't accept it. Keeps things consistent.

#### Create "owner" Tag

1. Click **"Create Tag Key"**
2. Fill in:
   - **Name**: `owner`
   - **Description**: "Who's responsible for this resource"
   - **Tag Value Type**: **String**
   - **Cost Tracking**: ✅ **Enable**
3. Click **"Create Tag Key"**

#### Create "cost_center" Tag

1. Click **"Create Tag Key"**
2. Fill in:
   - **Name**: `cost_center`
   - **Description**: "Billing code for cost allocation"
   - **Tag Value Type**: **String**
   - **Cost Tracking**: ✅ **Enable** (important for cost tracking!)
3. Click **"Create Tag Key"**

#### Create "managed_by" Tag

1. Click **"Create Tag Key"**
2. Fill in:
   - **Name**: `managed_by`
   - **Description**: "How this resource is managed"
   - **Tag Value Type**: **Enum**
   - **Enum Values**:
     - `terraform`
     - `manual`
     - `devops`
     - `resource-manager`
   - **Cost Tracking**: ❌ Disable (not needed for costs)
3. Click **"Create Tag Key"**

**Optional**: You can also create a "lifecycle" tag (active, deprecated, test, sandbox) if you want to track resource lifecycle. I do, but it's optional.

### Tag Your Compartments

Now let's tag all the compartments we created. This is tedious, but worth it.

#### Tag "platform" Compartment

1. Go to **Identity & Security** → **Compartments** → Click **"platform"**
2. Click **"Edit Tags"** or the **"Tags"** tab
3. Click **"Add Tag"** and add:
   - **Namespace**: `org-tags`
   - **Tag Key**: `project` → **Value**: `platform`
   - Click **"Add Tag"** again:
     - **Tag Key**: `env` → **Value**: `shared`
   - Click **"Add Tag"** again:
     - **Tag Key**: `owner` → **Value**: `platform-team` (or your name)
   - Click **"Add Tag"** again:
     - **Tag Key**: `cost_center` → **Value**: `platform-ops`
   - Click **"Add Tag"** again:
     - **Tag Key**: `managed_by` → **Value**: `manual` (we'll change to terraform later)
4. Click **"Save Changes"**

**Repeat this for all compartments**: projects, platform-network, platform-security, platform-operations, platform-sandbox, ecommerce, ecommerce-dev, ecommerce-stage, ecommerce-prod.

**Tag values to use**:
- **platform compartments**: project=platform, env=shared, owner=platform-team, cost_center=platform-ops
- **projects compartment**: project=shared, env=shared, owner=platform-team, cost_center=platform-ops
- **ecommerce compartment**: project=ecommerce, env=shared, owner=ecommerce-team, cost_center=ecommerce
- **ecommerce-dev**: project=ecommerce, env=dev, owner=ecommerce-dev-team, cost_center=ecommerce-dev
- **ecommerce-stage**: project=ecommerce, env=stage, owner=ecommerce-ops-team, cost_center=ecommerce-stage
- **ecommerce-prod**: project=ecommerce, env=prod, owner=ecommerce-prod-admins, cost_center=ecommerce-prod

**Yes, it's a lot of clicking**. But do it now, and you'll thank yourself later when you can see exactly what each project costs.

**✅ Checkpoint**: All compartments tagged. You can verify by clicking on any compartment and checking the Tags tab.

## Creating IAM Groups

Groups make access management way easier. Instead of creating policies for each user, you create groups and add users to groups.

### Create "platform-admins" Group

1. Go to **Identity & Security** → **Domains** → **Default** → **Groups**
2. Click **"Create Group"**
3. Fill in:
   - **Name**: `platform-admins`
   - **Description**: "Platform infrastructure administrators"
4. Click **"Create Group"**

**Who goes here**: People who manage platform stuff (networking, security, operations). Usually a small team.

### Create "ecommerce-dev-team" Group

1. Click **"Create Group"**
2. Fill in:
   - **Name**: `ecommerce-dev-team`
   - **Description**: "Ecommerce development team"
3. Click **"Create Group"**

**Who goes here**: Developers working on the ecommerce project. They get full access to dev, read-only to stage.

### Create "ecommerce-ops-team" Group

1. Click **"Create Group"**
2. Fill in:
   - **Name**: `ecommerce-ops-team`
   - **Description**: "Ecommerce DevOps/SRE team"
3. Click **"Create Group"**

**Who goes here**: DevOps engineers. They manage dev and stage, can read prod (but not modify).

### Create "ecommerce-prod-admins" Group

1. Click **"Create Group"**
2. Fill in:
   - **Name**: `ecommerce-prod-admins`
   - **Description**: "Ecommerce production administrators"
3. Click **"Create Group"**

**Who goes here**: Production administrators. Very few people. Full access to prod only.

### Add Users to Groups (Optional for Now)

If you have other users, add them to groups:

1. Click on a group (e.g., `platform-admins`)
2. Click **"Add User to Group"**
3. Select users
4. Click **"Add"**

**For now**: If it's just you, you can add your IAM admin user to all groups for testing. In production, add users based on their actual roles.

**✅ Checkpoint**: All groups created. You should have 4 groups now.

## Creating IAM Policies

Policies are the rules that say who can do what. This is where least privilege comes in - give people only what they need.

### Create Platform Admin Policy

1. Go to **Identity & Security** → **Policies**
2. Make sure you're in **Root Compartment** (policies can be created at root or compartment level)
3. Click **"Create Policy"**
4. Fill in:
   - **Name**: `platform-admin-policy`
   - **Description**: "Policy for platform administrators"
   - **Compartment**: Select **platform** compartment (this is where the policy applies)
   - **Policy Statements**: Add these one by one:
     ```
     Allow group platform-admins to manage all-resources in compartment platform-network
     Allow group platform-admins to manage all-resources in compartment platform-security
     Allow group platform-admins to manage all-resources in compartment platform-operations
     Allow group platform-admins to manage all-resources in compartment platform-sandbox
     ```
5. Click **"Create Policy"**

**What this does**: Gives platform-admins group full access to all platform sub-compartments. They can create, modify, delete resources in those compartments.

### Create Ecommerce Dev Policy

1. Click **"Create Policy"**
2. Fill in:
   - **Name**: `ecommerce-dev-policy`
   - **Description**: "Policy for ecommerce development team"
   - **Compartment**: Select **ecommerce** compartment
   - **Policy Statements**:
     ```
     Allow group ecommerce-dev-team to manage all-resources in compartment ecommerce-dev
     Allow group ecommerce-dev-team to use virtual-network-family in compartment ecommerce-dev
     Allow group ecommerce-dev-team to read all-resources in compartment ecommerce-stage
     ```
3. Click **"Create Policy"**

**What this does**: Dev team can do anything in dev, can use networking in dev, and can read (but not modify) stage. No access to prod.

### Create Ecommerce Ops Policy

1. Click **"Create Policy"**
2. Fill in:
   - **Name**: `ecommerce-ops-policy`
   - **Description**: "Policy for ecommerce DevOps team"
   - **Compartment**: Select **ecommerce** compartment
   - **Policy Statements**:
     ```
     Allow group ecommerce-ops-team to manage all-resources in compartment ecommerce-dev
     Allow group ecommerce-ops-team to manage all-resources in compartment ecommerce-stage
     Allow group ecommerce-ops-team to read all-resources in compartment ecommerce-prod
     ```
3. Click **"Create Policy"**

**What this does**: Ops team manages dev and stage, can read prod (but not modify). This lets them see what's in prod for troubleshooting, but they can't accidentally break it.

### Create Ecommerce Prod Admin Policy

1. Click **"Create Policy"**
2. Fill in:
   - **Name**: `ecommerce-prod-admin-policy`
   - **Description**: "Policy for ecommerce production administrators"
   - **Compartment**: Select **ecommerce** compartment
   - **Policy Statements**:
     ```
     Allow group ecommerce-prod-admins to manage all-resources in compartment ecommerce-prod
     Allow group ecommerce-prod-admins to read all-resources in compartment ecommerce-stage
     Allow group ecommerce-prod-admins to use virtual-network-family in compartment ecommerce-prod
     ```
3. Click **"Create Policy"**

**What this does**: Prod admins have full access to prod, can read stage (to compare configs), and can manage networking in prod. No access to dev.

**Policy syntax tip**: The format is `Allow group <group-name> to <action> <resource-type> in compartment <compartment-name>`. Get the group name and compartment name exactly right - they're case-sensitive.

**✅ Checkpoint**: All policies created. Verify by going to Policies page and checking they all exist.

## Document Everything

This is boring but important. Document what you created so you remember later.

### Save All OCIDs

Create a document (text file, password manager, whatever) and save:

**Compartment OCIDs**:
- Root: (your tenancy OCID)
- platform: <ocid>
- platform-network: <ocid>
- platform-security: <ocid>
- platform-operations: <ocid>
- platform-sandbox: <ocid>
- projects: <ocid>
- ecommerce: <ocid>
- ecommerce-dev: <ocid>
- ecommerce-stage: <ocid>
- ecommerce-prod: <ocid>

**IAM Groups**:
- platform-admins
- ecommerce-dev-team
- ecommerce-ops-team
- ecommerce-prod-admins

**Tag Namespace**: `org-tags`

**Tag Keys**: project, env, owner, cost_center, managed_by

**Why document?** You'll need these OCIDs for Terraform, policies, and troubleshooting. Better to have them saved now than scramble to find them later.

## Final Verification

Run through this checklist:

- [ ] Root user secured (MFA, recovery)
- [ ] IAM admin user created and secured
- [ ] All compartments created (10 total)
- [ ] All compartments tagged
- [ ] Tag namespace created
- [ ] Tag keys created
- [ ] IAM groups created (4 groups)
- [ ] IAM policies created (4 policies)
- [ ] All OCIDs saved
- [ ] Documentation complete

If everything checks out, you're done with Day 1!

## Common Issues

**"I can't create a compartment"**
- Make sure you're signed in as IAM admin (not root)
- Check compartment name is unique and follows rules (lowercase, hyphens)
- Verify you have proper permissions

**"Tag namespace name is taken"**
- Namespace names must be unique across entire tenancy
- Try `org-tags-<yourname>` or something unique

**"Policy isn't working"**
- Check policy is in the right compartment
- Verify group name matches exactly (case-sensitive)
- Check policy syntax is correct
- Make sure user is in the group

**"Tags aren't showing up"**
- Refresh the page and wait a few seconds
- Tags can be slow to appear
- Verify you're looking at the right resource

## What You've Built

Congratulations! You now have:
- ✅ Secure account setup
- ✅ Complete compartment hierarchy
- ✅ Tagging strategy for cost tracking
- ✅ IAM groups for access control
- ✅ IAM policies with least privilege
- ✅ Foundation for everything else

**What's next?** [Day 2 - Networking](./day-2-networking.md). We'll create VCNs, subnets, and gateways. That's where it gets fun!

**Time check**: How long did this take? If it took 3+ hours, that's fine - you're learning. If it took less than an hour, double-check you did everything!

Ready for Day 2? Let's build some networks! 🚀
