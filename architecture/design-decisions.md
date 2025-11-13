# Why I Designed It This Way

Hey! So you're probably wondering why I structured things the way I did. Let me walk you through the key decisions I made and why. I've learned a lot from trial and error, so hopefully this saves you some headaches.

## Compartment Structure - The Three-Level Approach

When I first started with OCI, I thought "why not just put everything at the root level?" Seemed simpler, right? Wrong. After managing a few projects, I realized we needed better organization.

I tried a few approaches:
- **Flat structure**: Everything at root - got messy real quick, couldn't track costs, policies were a nightmare
- **Two levels**: Projects → Environments - better, but platform stuff (networking, security) got mixed in with projects
- **Three levels**: Platform/Projects → Projects → Environments - this is the sweet spot

Here's why the three-level approach works: You keep platform stuff (networking, security, monitoring) completely separate from your actual projects. When you need to add a new project, you just create a new compartment tree under "projects". No confusion, no mixing things up.

The structure looks like this:
```
Root
├── platform/              # All the shared stuff
│   ├── platform-network/  # VCNs, gateways, load balancers
│   ├── platform-security/ # Vault, Cloud Guard, security stuff
│   ├── platform-operations/ # Monitoring, automation, dashboards
│   └── platform-sandbox/   # Where I test things without breaking prod
└── projects/              # Your actual applications
    └── ecommerce/
        ├── ecommerce-dev/
        ├── ecommerce-stage/
        └── ecommerce-prod/
```

**The only downside?** It takes a bit longer to set up initially. But trust me, you'll thank yourself later when you're managing 5+ projects and need to find something quickly.

## Network Architecture - Hub and Spoke with DRG

I went with a hub-and-spoke model using Dynamic Routing Gateway (DRG). Here's why:

**The problem I was trying to solve**: I had multiple VCNs (one for ecommerce, one for finance, etc.) and they needed to talk to each other. I also needed them to access shared services like monitoring and security tools.

**Options I considered**:
1. **Single VCN with subnets** - Simple, but doesn't scale well. What if projects need different network policies?
2. **Multiple isolated VCNs** - Secure, but how do they communicate? VPNs are expensive and complex.
3. **Hub-and-spoke with DRG** - This is what I went with. Platform VCN is the hub, project VCNs are spokes.
4. **Full mesh** - Every VCN connected to every other VCN. Way too complex and expensive.

**Why hub-and-spoke works**:
- Centralized management - all shared services in one place
- Cost-effective - one DRG instead of multiple VPNs
- Easy to add new projects - just attach new VCN to DRG
- Supports on-premises connectivity if you need it later

**The catch**: DRG adds some complexity and costs money. But for enterprise setups, it's worth it. For smaller setups, you might get away with a single VCN.

**CIDR planning tip**: I use 10.0.0.0/16 for platform, then 10.1.0.0/16, 10.2.0.0/16, etc. for each project. Gives you plenty of room and makes it easy to remember which network is which.

## Regional Subnets vs AD-Specific

This one took me a while to figure out. OCI lets you create subnets that are either:
- **AD-specific**: Subnet exists in only one Availability Domain
- **Regional**: Subnet spans all Availability Domains in the region

I went with **regional subnets**. Here's why:

When you create a regional subnet, OCI automatically distributes your resources across ADs. This means if one AD goes down, your stuff in other ADs keeps running. It's like built-in high availability without you having to think about it.

The downside? You have less control over exactly which AD your resource lands in. But honestly, for most use cases, you don't need that level of control. OCI's placement is pretty smart.

**When you might want AD-specific**: If you have specific compliance requirements or need resources in a particular AD for some reason. But for 99% of cases, regional is the way to go.

## Security - Defense in Depth

I'm a big believer in defense in depth. One security layer isn't enough - you need multiple layers so if one fails, others catch it.

**My security layers**:
1. **Identity & Access** - IAM policies, MFA, proper user management
2. **Network Security** - NSGs, security lists, WAF, DDoS protection
3. **Compute Security** - Hardened OS, proper instance management
4. **Data Security** - Encryption everywhere (at rest and in transit), Vault for keys
5. **Monitoring** - Cloud Guard watching for threats, audit logs for everything

**Why not just perimeter security?** Because once someone gets past your perimeter, you're screwed. With defense in depth, even if they get through one layer, there are more layers waiting.

**Zero trust?** That's the goal, but it's a journey. Start with defense in depth, then gradually move toward zero trust. Don't try to do it all at once - you'll overwhelm yourself.

## Network Security Groups vs Security Lists

This confused me at first. OCI has both NSGs and Security Lists, and they seem to do the same thing. So which one do you use?

I use **NSGs as primary, Security Lists as backup**. Here's why:

**NSGs (Network Security Groups)**:
- More granular - attach to specific resources
- Easier to manage - update once, applies everywhere
- Dynamic - can attach/detach without changing subnet
- Better for micro-segmentation

**Security Lists**:
- Subnet-level rules
- Simpler conceptually
- Good as a backup layer
- Defense in depth

**My approach**: I create NSGs for each tier (web, app, database) and attach them to resources. Then I set Security Lists as a backup with broader rules. If someone forgets to attach an NSG, the Security List still protects them.

**Pro tip**: Start with Security Lists to get things working, then add NSGs for fine-grained control. Don't try to do both perfectly from day one.

## IAM - Groups, Not Individual Users

I learned this the hard way. At first, I was creating policies for individual users. Big mistake. When you have 20+ users, managing individual policies is a nightmare.

**My approach now**: Users → Groups → Policies

1. Create groups (platform-admins, ecommerce-dev-team, etc.)
2. Add users to groups
3. Create policies for groups
4. Done.

**Why this works**:
- When someone joins/leaves, just add/remove from group
- Policies stay the same
- Easy to audit - just look at group membership
- Scales to hundreds of users

**Least privilege**: This is important. Don't give people more access than they need. Dev team doesn't need prod access. Ops team doesn't need to manage security compartment. Be strict, it'll save you later.

## Service Principals for Automation

For automation (Terraform, CI/CD, etc.), I use service principals instead of user API keys. Here's why:

**User API keys**: 
- Tied to a user account
- If user leaves, keys break
- Hard to track who's using what
- Security risk if compromised

**Service principals**:
- Not tied to a user
- Can have specific permissions
- Better audit trail
- Easier to rotate

**Dynamic groups**: For compute instances that need to access OCI services, I use dynamic groups. The instance gets permissions based on tags or compartment, not a static credential. Much more secure.

**Pro tip**: Create separate service principals for different purposes. Terraform gets one, CI/CD gets another, monitoring gets another. If one gets compromised, others are safe.

## Tagging - Do It Right From the Start

I made the mistake of not tagging properly at first. Then when I needed to track costs, I was screwed. Everything was untagged, couldn't tell what belonged to what project.

**My tagging strategy**:
- `project`: Which project (ecommerce, finance, etc.)
- `env`: Environment (dev, stage, prod)
- `owner`: Who's responsible (team name)
- `cost_center`: Where to bill it
- `managed_by`: How it's managed (terraform, manual, etc.)

**Why this matters**:
- Cost tracking - see exactly what each project costs
- Automation - scripts can find resources by tags
- Governance - enforce policies based on tags
- Cleanup - find orphaned resources easily

**The pain**: Tagging everything manually is annoying. But do it from day one, and it becomes a habit. Or use Terraform - it tags everything automatically.

## Budgets - Catch Problems Early

I set up budget alerts at the compartment level. Here's why:

**Tenancy-level budgets**: Too broad. By the time you hit the limit, you've already spent too much.

**Compartment-level budgets**: Much better. You get alerts when a specific project is spending too much. Catch problems early.

**My alert thresholds**:
- 50% - "Hey, you're halfway there"
- 75% - "Getting close, might want to check things"
- 90% - "Seriously, check your spending"
- 100% - "You've hit the limit, time to investigate"

**Pro tip**: Set budgets a bit higher than you think you'll need. Alerts are warnings, not hard stops. You want to know about problems before they become emergencies.

## High Availability - Multi-AD for Prod

For production, I deploy across multiple Availability Domains. For dev, single AD is fine (saves money).

**Why multi-AD**:
- If one AD fails, others keep running
- Meets SLA requirements
- Standard practice for production
- Load balancers work better across ADs

**Cost consideration**: Multi-AD costs more. For dev/stage, single AD is usually fine. For prod, the extra cost is worth it.

**My deployment strategy**:
- Production: All 3 ADs (if available in your region)
- Staging: 2 ADs (good enough for testing HA)
- Development: 1 AD (save money, who cares if it goes down)

## Disaster Recovery - Start Simple

DR can get complex fast. I started simple and evolved.

**My approach**: Backup and restore with cross-region replication.

**Why not active-active multi-region?** Too expensive and complex for most use cases. Start with backups, test restores, then evolve if needed.

**What I do**:
- Daily automated backups
- Replicate to different region
- Test restore procedures quarterly
- Document everything (because you'll forget when disaster strikes)

**Pro tip**: Test your restore procedures BEFORE you need them. Nothing worse than finding out your backup doesn't work when you're trying to recover from a disaster.

## Monitoring - OCI Native First

I use OCI's native monitoring tools first, then integrate with external tools if needed.

**Why OCI native**:
- Already integrated - no setup needed
- Cost-effective - included or cheap
- Works well with other OCI services
- Can always add external tools later

**My monitoring stack**:
- OCI Monitoring for metrics
- Log Analytics for logs
- Cloud Guard for security
- Custom dashboards for visibility
- PagerDuty/Slack for alerts

**Don't overthink it**: Start with OCI monitoring. If you need more later, add it. Don't try to build the perfect monitoring setup from day one.

## What I'd Do Differently

Looking back, here's what I'd change:

1. **Start with Terraform earlier** - I did a lot manually, then had to convert. Should have started with IaC.
2. **Tag from day one** - I was lazy, paid for it later.
3. **Document as I go** - I waited until the end, forgot a lot of details.
4. **Test DR procedures earlier** - Found issues that could have been caught sooner.

## Future Plans

Things I'm thinking about:
- Moving toward zero trust (gradually)
- Multi-region active-active (if we need it)
- More serverless (Functions, less infrastructure to manage)
- Better automation (less manual work)

But honestly, the setup I have now works well. Don't over-engineer. Start simple, evolve as needed.

## Questions?

If you're wondering why I made a specific choice, it's probably because I learned the hard way. Feel free to adapt this to your needs - what works for me might not work for you. The important thing is understanding the trade-offs.

Check out the diagrams in the diagrams folder - they help visualize this stuff better than words.
