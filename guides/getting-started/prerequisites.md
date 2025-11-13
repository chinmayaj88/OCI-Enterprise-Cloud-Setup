# What You'll Need Before Starting

Hey! Before we dive into setting up your OCI cloud, let's make sure you have everything ready. I learned this the hard way - nothing's worse than getting halfway through setup and realizing you're missing something. So let's check off the basics first.

This isn't just a checklist - I'll explain why each thing matters and share some tips I picked up along the way.

## Your OCI Account

First thing - you need an OCI account. Head over to cloud.oracle.com and sign up. 

**For learning/portfolio**: Go with the Free Tier. It's actually pretty generous - 2 compute instances, 2 databases, 10GB storage. No credit card needed for the Always Free stuff. Perfect for learning and building your portfolio.

**For production**: You'll need a paid account (Pay As You Go or Monthly Flex). Credit card required, but you get access to everything.

**Pro tip**: Even if you're planning production later, start with Free Tier. You can always upgrade, and the Always Free resources don't expire. I've been using mine for months.

## What You Should Know

You don't need to be an expert, but some basics help:

**Must know**:
- Basic cloud concepts (what's IaaS, PaaS, etc.)
- Networking basics (IP addresses, subnets, what a CIDR block is)
- Security basics (what IAM is, why encryption matters)
- How to use a command line (at least basic commands)

**Nice to have**:
- Terraform (we'll use it later, but you can learn as you go)
- CI/CD concepts (helps understand automation)
- Monitoring/logging basics (helps with operations)

**Don't worry if you're new**: I'll explain things as we go. The guides are written so someone new to OCI can follow along.

## Tools You'll Need

**Essential**:
- A web browser (Chrome, Firefox, Edge - whatever you prefer)
- Text editor (VS Code, Notepad++, even Notepad works)

**Really helpful**:
- **OCI CLI** - Command line tool for OCI. Makes some things way faster. [Install it here](https://docs.oracle.com/en-us/iaas/Content/API/SDKDocs/cliinstall.htm) if you want, but it's optional.
- **Terraform** - We'll use this for automation. [Get it here](https://www.terraform.io/downloads). Again, optional for now.
- **Git** - For version control if you're storing your configs. [Download here](https://git-scm.com/downloads).

**SSH client**: You'll need this to connect to compute instances later. Windows has built-in options now, or use PuTTY. Mac/Linux have it built in.

**My recommendation**: Start with just the browser and text editor. Add other tools as you need them. Don't install everything at once - you'll get overwhelmed.

## Your Computer

**Minimum**:
- Windows 10/11, Mac, or Linux
- 4GB RAM (8GB is better)
- 10GB free space
- Decent internet connection

**Browser**: Make sure it's updated. OCI Console works best with recent versions. I use Chrome, but Firefox and Edge work fine too.

**Important**: Make sure JavaScript is enabled and pop-up blocker is off for the OCI console. You'll run into weird issues otherwise.

## OCI Service Limits

Before you start, know that OCI has limits. Free Tier has specific limits, and even paid accounts have default limits.

**Free Tier**:
- 2 Always Free compute instances (small ones, but free forever)
- 2 Always Free Autonomous Databases
- 10GB Object Storage
- 10GB Block Storage

**Paid accounts**: Have default limits that vary by service. If you hit a limit, you can request an increase in the console. Usually approved quickly.

**Pro tip**: Check your service limits before you start. Nothing worse than planning a big setup and hitting a limit halfway through.

## Time Commitment

Let's be realistic about time:

- **Account setup**: 30-45 minutes (creating account, securing it, setting up MFA)
- **Day 1 (Foundation)**: 2-3 hours (compartments, IAM, tagging)
- **Day 2 (Networking)**: 3-4 hours (VCNs, subnets, gateways)
- **Day 3 (Security)**: 2-3 hours (Vault, Cloud Guard, NSGs)
- **Day 4 (Compute)**: 2-3 hours (instances, storage, load balancers)
- **Day 5 (Operations)**: 2-3 hours (monitoring, logging, cost management)

**Total**: About 12-18 hours if you do it all at once. Or spread it over a week doing one day at a time.

**My advice**: Don't rush. Take your time, understand what you're doing. It's better to go slow and get it right than rush and mess things up.

## Quick Checklist

Before you start, make sure you have:

- [ ] OCI account created (or ready to create)
- [ ] Email verified
- [ ] Phone ready for MFA setup
- [ ] Browser updated
- [ ] Text editor ready
- [ ] 2-3 hours for initial setup (at minimum)
- [ ] Basic understanding of cloud concepts (or willingness to learn)

**Optional but recommended**:
- [ ] OCI CLI installed (we can do this later)
- [ ] Terraform installed (we'll use this later)
- [ ] Git installed (if you want version control)

## Where to Get Help

**Stuck?** Here are some resources:

- **OCI Documentation**: [docs.oracle.com/iaas](https://docs.oracle.com/en-us/iaas/Content/home.htm) - Official docs, pretty comprehensive
- **OCI Community**: [community.oracle.com](https://community.oracle.com/tech/developers/categories/oracle-cloud-infrastructure) - People are helpful there
- **YouTube**: Oracle has a good channel with tutorials

**My tip**: Don't be afraid to search. Someone has probably had the same problem. Google is your friend.

## What's Next?

Once you have everything ready:

1. **[Account Setup](./account-setup.md)** - Create and secure your account
2. **[First Steps](./first-steps.md)** - Get familiar with the console
3. **[Day 1 - Foundation](../step-by-step/day-1-foundation.md)** - Start building!

## One Last Thing

Don't stress if you don't have everything perfect. You can always go back and fix things. The important thing is to start. I made plenty of mistakes when I started - that's how you learn.

Ready? Let's get your account set up!
