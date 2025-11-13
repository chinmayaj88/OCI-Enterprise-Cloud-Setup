# Questions People Ask (And My Answers)

Here are the questions I get asked a lot, and how I answer them. Some of these I had to figure out the hard way.

## General Questions

### "What compartment structure should I use?"

I use a three-level hierarchy: platform/projects at the top, then projects, then environments (dev/stage/prod).

**Why three levels?** Keeps platform stuff (networking, security) separate from your actual projects. Makes it easier to manage and scale. When you add a new project, you just create a new compartment tree. No need to reorganize everything.

**Can I use fewer levels?** Sure, but you'll probably regret it later when things get messy. Better to start with the right structure.

### "How do I secure my root account?"

Three things: MFA, recovery options, and don't use it for daily work.

1. **Enable MFA** - Use an authenticator app, not SMS
2. **Set recovery email and phone** - If you lose access, these are your lifeline
3. **Create an IAM admin user** - Use that for daily work, not root

**Why not use root?** Root is powerful. If it gets compromised, everything is compromised. Plus, audit logs are cleaner when you use a regular admin user.

### "What CIDR blocks should I use?"

Use RFC 1918 private ranges. I use:
- `10.0.0.0/16` for platform VCN
- `10.1.0.0/16` for first project
- `10.2.0.0/16` for second project
- And so on...

**Why these ranges?** They're private IP ranges that won't conflict with the internet. OCI uses them internally.

**Can I use public IP ranges?** Technically yes, but don't. It'll cause routing problems. Stick with private ranges.

## Networking Questions

### "When do I use NAT Gateway vs Internet Gateway?"

**Internet Gateway**: For public subnets. Allows both inbound and outbound internet traffic. Use this for load balancers, bastion hosts, things that need to be reachable from the internet.

**NAT Gateway**: For private subnets. Only allows outbound internet traffic (instances can reach out, but nothing can reach in). Use this for application servers, databases, anything that shouldn't be directly accessible from the internet.

**Rule of thumb**: If it needs to be reachable from the internet, use Internet Gateway. If it just needs to reach the internet (for updates, API calls, etc.), use NAT Gateway.

### "How do I connect multiple VCNs?"

Use a Dynamic Routing Gateway (DRG). It's like a router that connects your VCNs together.

**How it works**:
1. Create a DRG
2. Attach each VCN to the DRG
3. Set up route tables to route traffic through the DRG
4. Done - VCNs can now talk to each other

**Why not just use one VCN?** You could, but separate VCNs give you better isolation and security. Each project can have its own network policies.

**Cost**: DRG costs money, but it's usually worth it for enterprise setups. For smaller setups, a single VCN might be fine.

### "What's the difference between Security Lists and NSGs?"

**Security Lists**: Subnet-level rules. Apply to all resources in a subnet. Simpler, but less flexible.

**NSGs (Network Security Groups)**: Resource-level rules. Attach to specific resources. More flexible, better for micro-segmentation.

**Which should I use?** I use both. NSGs for fine-grained control (web tier, app tier, database tier), Security Lists as a backup layer. Defense in depth.

**Pro tip**: Start with Security Lists to get things working, then add NSGs for better control. Don't try to do both perfectly from day one.

## Security Questions

### "How do I implement least privilege?"

Give people only the access they need. Don't give everyone admin access "just in case."

**My approach**:
1. Create groups for different roles (dev team, ops team, prod admins)
2. Create policies that give each group only what they need
3. Add users to groups based on their role
4. Review access regularly

**Example**: Dev team gets full access to dev compartment, read-only to stage, nothing to prod. That's least privilege.

**Why it matters**: If someone makes a mistake or gets compromised, the damage is limited. Dev team can't accidentally delete prod resources.

### "Do I really need Vault?"

For production? Yes. For learning? It's good practice.

**What Vault does**: Stores encryption keys and secrets securely. Instead of hardcoding passwords or API keys, you store them in Vault and retrieve them when needed.

**Why it matters**: If your code gets leaked, secrets aren't exposed. Vault encrypts everything and provides audit logs.

**Can I skip it for now?** Sure, but you'll need it eventually. Better to set it up from the start.

## Cost Questions

### "How do I track costs?"

Tags. Tag everything with project, environment, owner, cost_center.

**Then**: Use OCI Cost Management to view costs by tag. You'll see exactly what each project costs.

**Pro tip**: Enable cost tracking on your tag keys. Makes reporting way easier.

### "How do I prevent cost overruns?"

Set up budget alerts at the compartment level.

**My thresholds**:
- 50% - "Hey, you're halfway there"
- 75% - "Getting close"
- 90% - "Seriously, check your spending"
- 100% - "You've hit the limit"

**Why compartment-level?** More granular. You get alerts when a specific project is spending too much, not just when the whole tenancy hits a limit.

## Operational Questions

### "Should I use Terraform or do it manually?"

For learning: Manual is fine. You'll understand what you're doing.

For production: Use Terraform (or similar). Manual changes are hard to track and reproduce.

**My advice**: Start manual to learn, then convert to Terraform. Or use Terraform from the start if you're comfortable with it.

### "How often should I review access?"

I do it quarterly, but monthly is better if you have a lot of users.

**What to review**:
- Who has access to what
- Are people in the right groups?
- Are there any unused users?
- Are policies still correct?

**Why it matters**: People change roles, leave the company, etc. Access should reflect current needs, not what was needed 6 months ago.

## Still Have Questions?

If you don't see your question here:
1. Check the [Common Issues](./common-issues.md) page
2. Search OCI documentation
3. Ask in OCI Community forum
4. Check the step-by-step guides - they might have the answer

Most questions are variations of these. Once you understand the basics, you can figure out the rest.

Good luck! 🚀
