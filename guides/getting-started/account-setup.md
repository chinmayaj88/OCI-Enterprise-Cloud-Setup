# Setting Up Your OCI Account

Alright, let's get your OCI account created and secured. This is the foundation of everything, so let's do it right. I'll walk you through each step and explain why it matters.

**Time needed**: About 30-45 minutes. Don't rush this - security is important.

## Step 1: Create Your Account

### Getting Started

Head over to **cloud.oracle.com** and click "Start for Free". 

If you already have an Oracle account (maybe from Java downloads or something), you can just sign in with that. Saves you from creating another account.

### Choosing Account Type

**For learning/portfolio** (recommended if you're new):
- Choose **"Always Free"** tier
- No credit card needed for Always Free resources
- You get: 2 compute instances, 2 databases, 10GB storage
- Perfect for learning and building your portfolio

**For production**:
- Choose **"Pay As You Go"** or **"Monthly Flex"**
- Credit card required
- Access to all services
- Better for real workloads

**My advice**: Start with Free Tier even if you plan to go production later. You can always upgrade, and the Always Free stuff doesn't expire. I've been using mine for months.

### Registration Details

When you register, you'll need to provide:

- **Cloud Account Name**: Pick something unique. I used `chinmaya-enterprise-cloud`. Make it something you'll remember.
- **Home Region**: Choose the closest one to you. For India, that's Mumbai or Hyderabad. This matters for latency, but you can use other regions later too.
- **Email**: Use a real email - you'll need to verify it
- **Password**: Make it strong. 12+ characters, mix of upper/lower/numbers/symbols. Don't reuse a password from somewhere else.

**Important**: After you register, check your email and click the verification link. You have 24 hours to verify, but do it right away.

### First Login

Once your account is created (usually takes 5-10 minutes), you'll get a welcome email. Then:

1. Go back to cloud.oracle.com
2. Click "Sign In"
3. Enter your cloud account name or email
4. Enter your password
5. You'll land in the OCI Console

**First impression**: The console might look overwhelming. Don't worry - we'll get familiar with it. There's a lot there, but you don't need to understand everything right away.

## Step 2: Secure Your Root User (DO THIS FIRST!)

This is critical. Your root user has full access to everything. If someone gets access to it, they own your entire cloud. So let's lock it down.

### Enable MFA (Multi-Factor Authentication)

MFA means even if someone gets your password, they still need your phone to get in. It's like a second lock on your door.

**How to do it**:
1. Click your username in the top right
2. Click on your user (the root user)
3. Click "Edit" or look for "MFA Settings"
4. Click "Enable MFA"
5. Choose your method:
   - **TOTP** (recommended): Use an app like Google Authenticator, Microsoft Authenticator, or Authy. I use Authy because it backs up to the cloud.
   - **SMS**: Less secure, but easier. Not recommended for production.
6. Follow the on-screen instructions
7. **SAVE THE BACKUP CODES** - If you lose your phone, these codes are your only way back in. Store them somewhere safe (password manager).

**Test it**: Sign out and sign back in. You should be prompted for the MFA code. Enter the code from your app. If it works, you're good!

**Pro tip**: Use an authenticator app, not SMS. SMS can be intercepted. Apps are more secure.

### Set Up Recovery Options

If you lose access to your account, recovery options are your lifeline. Set these up:

**Recovery Email**:
- Go to User Settings → Recovery Email
- Add a different email than your primary one
- Verify it (they'll send a code)

**Recovery Phone**:
- Go to User Settings → Recovery Phone  
- Add your mobile number
- Verify with SMS code

**Why this matters**: If you lose your phone or forget your password, these are how you get back in. Without them, you're locked out forever. Trust me, I've seen it happen.

### Document Your Root Credentials

**⚠️ Store this in a password manager** (not in a text file, not in email):

- Cloud Account Name: `_________________`
- Root User Email: `_________________`
- MFA Backup Codes: `_________________`
- Recovery Email: `_________________`
- Recovery Phone: `_________________`
- Tenancy OCID: (We'll get this in a minute)

**Why document it**: You'll need this info later. Better to have it saved now than scramble to find it when you need it.

### Root User Best Practices

**DO use root user for**:
- Emergency account recovery
- Billing stuff
- Things that absolutely require root

**DON'T use root user for**:
- Daily work
- Deploying applications
- Regular admin tasks

**Why?** Root user is powerful. If it gets compromised, everything is compromised. Plus, audit logs are cleaner when you use a regular admin user. We'll create one next.

## Step 3: Create an IAM Admin User

This is a best practice. Instead of using root for everything, create a separate admin user. This way, if something goes wrong, you can disable that user without losing root access.

### Create the User

1. Go to **Identity & Security** → **Domains** → **Default** → **Users**
2. Click **"Create User"**
3. **Name**: Something like `cloud-admin` or `yourname.cloud.admin`. I use `chinmaya.cloud.admin`.
4. **Description**: "Admin user for daily operations" or whatever makes sense
5. **Email**: Can be same as root or different
6. Click **"Create"**

**Save the User OCID**: You'll see it on the user details page. Copy it and save it - you'll need it later.

### Add to Administrators Group

The user needs permissions. Easiest way is to add them to the Administrators group:

1. Go to **Groups** (same area as Users)
2. Find **"Administrators"** group and click it
3. Click **"Add User to Group"**
4. Select your new admin user
5. Click **"Add"**

**Why this works**: The Administrators group has a default policy that gives full access. Perfect for an admin user.

### Enable MFA for Admin User Too

Same process as root user:
1. Go to your admin user
2. Enable MFA
3. Save backup codes
4. Test it

**Important**: Both root and admin should have MFA. No exceptions.

### Test the Admin User

1. Sign out (as root)
2. Sign in with your admin user credentials
3. You should have full access to everything
4. MFA should prompt you

If everything works, you're good! From now on, use the admin user for daily work. Only use root when you absolutely have to.

## Step 4: API Keys (If You Need Them)

API keys let you use OCI CLI, Terraform, and other automation tools. If you're just using the console for now, you can skip this and come back later.

### Generate API Key Pair

**Option 1: Using Console** (easiest)

1. Go to your admin user
2. Scroll to **"API Keys"** section
3. Click **"Add API Key"**
4. Choose **"Generate API Key Pair"**
5. **Download the private key** - You can only download it once! Save it somewhere safe.
6. Click **"Add"**
7. Copy the **Configuration File Preview** - You'll need this for OCI CLI

**Save the private key**: Put it in `~/.oci/oci_api_key.pem` (Linux/Mac) or `C:\Users\<yourname>\.oci\oci_api_key.pem` (Windows). Set permissions to 600 (Linux/Mac): `chmod 600 ~/.oci/oci_api_key.pem`

**Option 2: Using OpenSSL** (more secure, but more steps)

If you want to generate the key yourself:

```bash
# Create .oci directory if it doesn't exist
mkdir -p ~/.oci

# Generate private key
openssl genrsa -out ~/.oci/oci_api_key.pem 2048

# Generate public key
openssl rsa -pubout -in ~/.oci/oci_api_key.pem -out ~/.oci/oci_api_key_public.pem

# Then upload the public key in OCI Console
# Identity & Security → Users → Your User → API Keys → Add API Key → Paste Public Key
```

**Why Option 2?** You control the key generation. Some security teams prefer this.

### Configure OCI CLI (Optional)

If you installed OCI CLI, configure it:

```bash
oci setup config
```

It will ask for:
- User OCID (from your user details)
- Tenancy OCID (from Administration → Tenancy Details)
- Region (your home region)
- Private key path (where you saved the .pem file)

**Test it**:
```bash
oci iam user get --user-id <your-user-ocid>
```

If it works, you're configured! If not, double-check your OCIDs and key path.

## Step 5: Verify Everything Works

Let's make sure everything is set up correctly:

**Security checklist**:
- [ ] Root user MFA enabled
- [ ] Root user recovery email set
- [ ] Root user recovery phone set
- [ ] IAM admin user created
- [ ] IAM admin user in Administrators group
- [ ] IAM admin user MFA enabled
- [ ] Can sign in as admin user
- [ ] API keys generated (if needed)
- [ ] OCI CLI works (if configured)
- [ ] All credentials saved securely

**Quick test**:
1. Sign in as admin user
2. Try navigating to different sections (Networking, Compute, etc.)
3. Everything should be accessible
4. Sign out and back in - MFA should prompt

If everything checks out, you're ready for the next step!

## Common Issues

**"I can't enable MFA"**
- Make sure email is verified
- Try a different authenticator app
- Clear browser cache and try again

**"I can't add user to Administrators group"**
- Make sure you're signed in as root user
- Check that the user exists
- Verify you're in the same identity domain

**"API key generation fails"**
- Make sure you have proper permissions
- Try as root user first
- Check browser console for errors

**"OCI CLI doesn't work"**
- Double-check all OCIDs are correct
- Make sure private key file exists
- Verify region name is correct (e.g., `ap-mumbai-1`)

## What's Next?

Once your account is secure:

1. **[First Steps](./first-steps.md)** - Get familiar with the console
2. **[Day 1 - Foundation](../step-by-step/day-1-foundation.md)** - Start building your infrastructure

**Important**: Keep all your credentials, OCIDs, and backup codes in a password manager. Never commit these to Git or share them. I've seen people accidentally commit API keys - don't be that person.

**Time check**: How long did this take? If it took more than an hour, that's fine. Security is worth taking time on. If it took less than 20 minutes, double-check you did everything!

Ready to move on? Let's get familiar with the console!
