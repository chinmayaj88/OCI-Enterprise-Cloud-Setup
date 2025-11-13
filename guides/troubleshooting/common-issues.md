# Problems I've Run Into (And How to Fix Them)

Hey! So you're probably going to hit some issues. I've hit most of them already, so here's what I learned. These are the common problems and how I fixed them.

## Network Problems

### "My private subnet can't reach the internet"

This one got me stuck for like an hour the first time. Your instances are running, but they can't download packages or reach external APIs.

**What's probably wrong**:
- NAT Gateway isn't created or attached
- Route table doesn't have a route to NAT Gateway
- Security list is blocking outbound traffic

**How to fix it**:
1. Check if NAT Gateway exists in your VCN
2. Check your private subnet's route table - should have `0.0.0.0/0` pointing to NAT Gateway
3. Check security list - should allow outbound traffic (usually does by default, but check)

**Pro tip**: The route table is usually the culprit. Make sure your private subnet's route table has the NAT Gateway route. I've forgotten this step more times than I care to admit.

### "I can't access OCI services from my VCN"

Your instances can't reach Object Storage, or other OCI services aren't accessible.

**What's probably wrong**:
- Service Gateway isn't created
- Route table doesn't have Service Gateway route
- You're trying to access services in a different region

**How to fix it**:
1. Create Service Gateway (if you haven't)
2. Add route to Service Gateway in your route table - destination should be "All Services in Oracle Services Network"
3. Make sure you're accessing services in the same region

**Note**: Service Gateway is free, so there's no reason not to create it. It's also needed for things like Object Storage access from private subnets.

## IAM Problems

### "I'm getting access denied errors"

Super frustrating. You think you have permissions, but OCI says no.

**What's probably wrong**:
- User isn't in the right group
- Policy doesn't exist or is in wrong compartment
- Policy syntax is wrong
- You're in the wrong compartment

**How to fix it**:
1. Check which groups your user is in
2. Check if policies exist for those groups
3. Verify policy statements are correct (typos are easy to miss)
4. Make sure you're trying to access resources in the right compartment

**Common mistakes I've made**:
- Forgot to add user to group
- Policy in wrong compartment (policies apply to the compartment they're created in)
- Typo in group name in policy (must match exactly)
- Wrong compartment selected when creating resource

**Pro tip**: Use the Policy Simulator in OCI Console. It lets you test if a user has access without actually trying to do something. Super useful for debugging.

## Compute Problems

### "I can't access my instance"

You created an instance, but can't SSH to it or access it.

**What's probably wrong**:
- Security list blocking SSH (port 22)
- Instance doesn't have public IP (if you're trying to access from internet)
- Wrong SSH key
- Instance isn't running

**How to fix it**:
1. Check security list - should allow inbound SSH (port 22) from your IP
2. Check if instance has public IP - if not, you'll need VPN or bastion
3. Verify you're using the right SSH key (the one you specified when creating instance)
4. Check instance state - make sure it's "Running"

**SSH key tip**: Make sure you're using the public key when creating the instance, not the private key. I've made that mistake before. Also, the key format matters - should be `ssh-rsa AAAAB3...` format.

### "Instance creation is taking forever"

Sometimes instances take a while to provision, especially if you're using a custom image.

**What's normal**:
- 2-5 minutes for standard images
- 5-10 minutes for custom images
- Longer if you're using large shapes

**What's not normal**:
- More than 15 minutes usually means something's wrong
- Check service limits - you might have hit a limit
- Check if there are any errors in the instance details

**Pro tip**: While waiting, check the instance details page. Sometimes there are error messages that explain what's wrong.

## Compartment Problems

### "I can't create a compartment"

Usually a permissions issue or naming problem.

**What's probably wrong**:
- Not signed in as admin user
- Compartment name already exists
- Name doesn't follow rules (lowercase, hyphens, no spaces)

**How to fix it**:
- Make sure you're using your IAM admin user, not root
- Check if compartment name already exists
- Use lowercase, hyphens for spaces (e.g., `platform-network` not `Platform Network`)

### "I can't find my compartment"

You created it, but can't see it.

**What's probably wrong**:
- Wrong compartment filter selected
- Looking in wrong parent compartment
- Compartment was deleted (check if you can see it in root)

**How to fix it**:
- Clear compartment filter or select "All Compartments"
- Check parent compartment - compartments are nested
- Use search bar to find it by name

## Tagging Problems

### "My tags aren't showing up"

You added tags, but they're not visible.

**What's probably wrong**:
- Tags take a moment to appear (refresh the page)
- Looking at wrong resource
- Tag namespace doesn't exist
- Wrong tag key name

**How to fix it**:
- Refresh the page and wait a few seconds
- Make sure you're looking at the right resource
- Verify tag namespace exists
- Check tag key spelling (must match exactly)

**Pro tip**: Tags can be slow to appear sometimes. If you just created them, give it 30 seconds and refresh.

## Policy Problems

### "My policy isn't working"

You created a policy, but users still can't access resources.

**What's probably wrong**:
- Policy in wrong compartment
- Group name typo in policy
- Policy syntax error
- User not in the group

**How to fix it**:
- Policies apply to the compartment they're created in (or child compartments)
- Check group name matches exactly (case-sensitive)
- Verify policy syntax - common mistake is missing "Allow" or "Deny"
- Make sure user is actually in the group

**Common syntax mistakes**:
- Forgot "Allow" or "Deny" at the start
- Wrong group name (must match exactly)
- Wrong compartment name in statement
- Missing "in compartment" part

## General Tips

**When in doubt**:
1. Check the error message - OCI usually tells you what's wrong
2. Verify you're in the right region
3. Check you're using the right user (admin, not root)
4. Refresh the page (sometimes UI doesn't update)
5. Check service limits (you might have hit a limit)

**Use the search bar**: OCI Console has a search bar at the top. Type what you're looking for - resource name, OCID, whatever. Saves a lot of clicking.

**Check the documentation**: OCI docs are actually pretty good. If you're stuck, search the official docs.

**Ask for help**: OCI Community forum is helpful. Someone has probably had the same problem.

## Still Stuck?

If none of this helps:
1. Check the [FAQ](./faq.md) - might have your answer
2. Search OCI documentation
3. Check OCI Community forum
4. Review the error message carefully - it usually tells you what's wrong

Most problems are simple mistakes (wrong compartment, typo in name, etc.). Take a break, come back with fresh eyes, and you'll probably spot it.

Good luck! 🍀
