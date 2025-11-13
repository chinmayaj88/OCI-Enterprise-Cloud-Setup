# Getting Familiar with OCI Console

Hey! So you've got your account set up and secured. Now let's take a quick tour of the OCI Console so you know where everything is. Don't worry if it looks overwhelming at first - it did for me too. We'll just focus on the important parts.

**Time needed**: 15-20 minutes. This is just orientation, nothing heavy.

## Sign In and Check You're Using the Right User

First, sign in to cloud.oracle.com. Make sure you're signed in as your **IAM admin user**, not root. Check the top-right corner - you should see your admin username.

If you see root user, sign out and sign back in with your admin credentials. From now on, we'll use the admin user for everything.

## The Console Layout

The OCI Console has a few main areas:

**Top navigation bar**:
- **User menu** (top right): Your profile, settings, sign out
- **Region selector**: Shows your current region. Click it to change regions
- **Notifications**: Alerts and messages (usually empty at first)
- **Help**: Documentation and support links

**Main menu** (hamburger icon, top left):
This is where you'll spend most of your time. Key sections:

- **Identity & Security**: Users, groups, policies, compartments - we'll use this a lot
- **Networking**: VCNs, subnets, gateways - Day 2 stuff
- **Compute**: Instances, images - Day 4 stuff
- **Storage**: Block volumes, object storage, file storage
- **Governance & Administration**: Tagging, budgets, service limits
- **Monitoring & Management**: Dashboards, alarms, logs - Day 5 stuff

**Don't worry about memorizing everything** - you'll learn it as you use it. The search bar at the top is your friend - just type what you're looking for.

## Important Information to Collect

Before we start building, let's gather some info you'll need:

### Your Tenancy OCID

This is like your account ID. You'll need it for policies and Terraform.

1. Go to **Administration** → **Tenancy Details**
2. Find **"OCID"** - it starts with `ocid1.tenancy.oc1..`
3. Copy it and save it somewhere (password manager is best)

**Why you need it**: Policies reference it, Terraform uses it, lots of things need it. Better to have it saved now.

### Your User OCID

Same idea, but for your user account.

1. Go to **Identity & Security** → **Domains** → **Default** → **Users**
2. Click on your admin user
3. Find the **OCID** - starts with `ocid1.user.oc1..`
4. Copy and save it

**You'll need this for**: API configuration, Terraform, some policies

### Your Region

Look at the top navigation bar - you'll see your current region (e.g., `ap-mumbai-1`, `ap-hyderabad-1`).

**Note it down**: Most resources are created in the region you're currently viewing. Make sure you're in the right region before creating things.

**Pro tip**: You can change regions anytime, but resources stay in the region where you created them. So if you create a VCN in Mumbai, it stays in Mumbai even if you switch to viewing Hyderabad.

## Check Out Compartments

Right now, you probably only have the Root Compartment. That's expected.

1. Go to **Identity & Security** → **Compartments**
2. You should see just "Root Compartment"
3. That's fine - we'll create more in Day 1

**What are compartments?** Think of them as folders for organizing your resources. Instead of everything at the root level, you organize things into compartments. Makes management way easier.

## What We're Going to Build

Before we start, here's a quick preview of what we're creating:

```
Root (Tenancy)
├── platform/              # Shared platform stuff
│   ├── platform-network/  # All networking resources
│   ├── platform-security/ # Security services (Vault, etc.)
│   ├── platform-operations/ # Monitoring, automation
│   └── platform-sandbox/  # Where I test things
└── projects/              # Your actual applications
    └── ecommerce/         # Example project
        ├── ecommerce-dev/    # Development environment
        ├── ecommerce-stage/  # Staging environment
        └── ecommerce-prod/    # Production environment
```

**Why this structure?** It keeps platform stuff separate from projects, makes cost tracking easier, and scales well when you add more projects. We'll build this in Day 1.

## Key Concepts to Understand

**Compartments**: Logical containers for resources. Like folders, but with access control built in.

**Tags**: Metadata you attach to resources. Like labels. Helps with cost tracking and automation.

**IAM Policies**: Rules that say who can do what. Applied at compartment level. Follows least-privilege (give people only what they need).

**Don't worry if this doesn't all make sense yet** - you'll understand it better as we build things. For now, just know these concepts exist.

## Verify Your Setup

Quick check to make sure everything from account setup is good:

- [ ] Root user MFA enabled
- [ ] Root user recovery options set
- [ ] IAM admin user created
- [ ] IAM admin user in Administrators group
- [ ] IAM admin user MFA enabled
- [ ] Can sign in as admin user
- [ ] Have full console access

**Test it**: Try navigating to different sections. If you can see everything, you're good. If something is restricted, check that your admin user is in the Administrators group.

## Console Tips I've Learned

**Breadcrumb navigation**: The path at the top shows where you are. Click it to go back. Super useful when you're deep in nested resources.

**Search bar**: At the top of the console. Type what you're looking for - resource name, OCID, whatever. Saves a lot of clicking around.

**Resource details**: Click any resource to see its details. OCIDs are always there, plus tags, relationships, etc. Very useful.

**Compartment filter**: Most pages have a compartment dropdown. Use it to filter resources by compartment. Saves time when you have lots of resources.

**Region selector**: Remember, resources are created in the region you're viewing. Make sure you're in the right region before creating things.

## Getting Ready for Day 1

Before we start building, make sure you have:

- [ ] Tenancy OCID saved
- [ ] User OCID saved  
- [ ] Region name noted
- [ ] Password manager ready for more OCIDs
- [ ] 2-3 hours set aside for Day 1
- [ ] Console access working

**Day 1 will cover**:
1. Verify account security (15 min) - quick check
2. Create compartment hierarchy (45-60 min) - the foundation
3. Set up tagging (30-45 min) - for cost tracking
4. Create IAM groups (30 min) - for access control
5. Create IAM policies (45 min) - who can do what
6. Document everything (15 min) - so you remember later

**Total time**: 2-3 hours. Don't rush - take breaks if you need to.

## Troubleshooting

**"I can't see all menu items"**
- Make sure you're signed in as admin user (not root)
- Check that admin user is in Administrators group
- Sign out and back in

**"I can't find Tenancy Details"**
- Look under **Administration** menu
- Or use the search bar - type "Tenancy Details"

**"Region selector shows wrong region"**
- Click it and choose your home region
- Remember, resources are created in the region you're viewing

## Ready to Start Building?

If everything checks out, you're ready for Day 1!

**Next step**: [Day 1 - Foundation Setup](../step-by-step/day-1-foundation.md)

**What to expect**: Step-by-step instructions, console navigation, checkpoints to verify you're on track, troubleshooting tips. I'll walk you through everything.

**One last thing**: Don't stress if you don't understand everything right now. You'll learn as you go. I didn't know half of this when I started - that's how you learn. Just follow the steps, and it'll start making sense.

Let's build your enterprise cloud! 🚀
