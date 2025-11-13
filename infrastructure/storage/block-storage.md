# Block Storage Guide - Complete Step-by-Step

## Overview

Block Volumes provide persistent block storage for compute instances. This guide provides detailed step-by-step instructions for creating, attaching, and managing block volumes in your enterprise OCI environment.

**Estimated Time**: 20-30 minutes per volume  
**Prerequisites**: Compute instances from Day 4, Vault keys from Day 3 (for encryption)

## What are Block Volumes?

Block Volumes are:
- **Persistent Storage**: Data persists after instance termination
- **High Performance**: Low latency, high IOPS
- **Scalable**: Can expand volumes without downtime
- **Encrypted**: Support for encryption at rest
- **Backup Capable**: Automated and manual backups

## Task 1: Create Block Volume (15 minutes)

### 1.1 Navigate to Block Volumes

1. **Sign in to OCI Console** as IAM admin user
2. **Navigate to Block Volumes**:
   - **Storage** → **Block Volumes**
   - Or search for "Block Volumes"

3. **Select Compartment**:
   - Use compartment filter: Select **ecommerce-prod** (or your target compartment)

### 1.2 Create Block Volume

1. **Create Block Volume**:
   - Click **"Create Block Volume"**

2. **Configure Volume Details**:
   - **Name**: `ecommerce-prod-data-01`
   - **Compartment**: Select **ecommerce-prod**
   - **Availability Domain**: 
     - **AD-1** (or let OCI choose for regional)
     - **Regional**: For volumes that can attach to instances in any AD
   - **Volume Size**: 
     - **50 GB** (minimum)
     - **100 GB** (recommended starting size)
     - **1 TB+** (for large datasets)
     - Can expand later without downtime
   - **Volume Performance**:
     - **Balanced** (Recommended for most workloads)
       - Good balance of performance and cost
     - **Higher Performance** (For I/O-intensive workloads)
       - Higher IOPS
       - Higher cost
     - **Lower Cost** (For less critical workloads)
       - Lower IOPS
       - Lower cost
   - Click **"Next"**

3. **Configure Backup**:
   - **Backup Policy**: 
     - **Bronze**: Daily backups, 30-day retention
     - **Silver**: Daily backups, 60-day retention
     - **Gold**: Hourly backups, 30-day retention (recommended for production)
     - **None**: No automatic backups
   - Click **"Next"**

4. **Configure Encryption**:
   - **Encryption**: ✅ **Encrypt this volume with a key you manage**
     - **Encryption Key**: Select key from Vault (e.g., `platform-master-key`)
     - **Note**: Required for production (Security Zone enforces this)
   - Or: **Encrypt this volume with Oracle-managed keys** (less secure)
   - Click **"Next"**

5. **Review and Create**:
   - Review all settings
   - **Tags**: Add tags:
     - `org-tags.project` = `ecommerce`
     - `org-tags.env` = `prod`
     - `org-tags.owner` = `ecommerce-team`
     - `org-tags.cost_center` = `ecommerce-prod`
     - `org-tags.managed_by` = `manual`
   - Click **"Create Block Volume"**

6. **Wait for Creation**:
   - Volume creation takes 1-2 minutes
   - Status: **Available**

### 1.3 Note Volume Details

1. **View Volume Details**:
   - Click on volume name
   - **Note**:
     - **Volume OCID**
     - **Size**
     - **Performance Tier**
     - **Encryption Status**

**✅ Checkpoint**: Block volume created.

## Task 2: Attach Volume to Instance (10 minutes)

### 2.1 Attach Volume

1. **Navigate to Instance**:
   - **Compute** → **Instances**
   - Click on target instance (e.g., `ecommerce-prod-app-01`)

2. **Attach Block Volume**:
   - Click **"Attached Block Volumes"** in left menu
   - Click **"Attach Block Volume"**

3. **Configure Attachment**:
   - **Block Volume**: Select **ecommerce-prod-data-01**
   - **Attachment Type**: 
     - **Paravirtualized** (Recommended)
       - Better performance
       - Works with all instance types
     - **iSCSI** (For specific requirements)
       - More control
       - Requires manual configuration
   - **Access**: **Read/Write** (or Read-Only for shared volumes)
   - **Device Path**: Let OCI assign (e.g., `/dev/oracleoci/oraclevdb`)
   - **Is Shareable**: ❌ **No** (unless sharing between instances)
   - Click **"Attach"**

4. **Wait for Attachment**:
   - Attachment takes 10-30 seconds
   - Status: **Attached**

### 2.2 Verify Attachment

1. **Check Instance**:
   - Volume should appear in **Attached Block Volumes** list
   - **State**: **Attached**
   - **Attachment Type**: Paravirtualized or iSCSI

**✅ Checkpoint**: Volume attached to instance.

## Task 3: Configure Volume in Operating System (15 minutes)

### 3.1 Connect to Instance

1. **SSH to Instance**:
   - Use bastion service or VPN
   - Or use instance console connection
   - SSH command: `ssh opc@<instance-ip>`

### 3.2 Identify Volume Device

**For Paravirtualized Attachment**:
```bash
# List block devices
lsblk

# Should see device like: /dev/oracleoci/oraclevdb
# Or: /dev/sdb, /dev/sdc, etc.
```

**For iSCSI Attachment**:
```bash
# Discover iSCSI device
sudo iscsiadm -m discovery -t st -p <volume-ip>

# Login to iSCSI
sudo iscsiadm -m node -l
```

### 3.3 Partition and Format Volume

1. **Create Partition** (if new volume):
```bash
# Create partition table
sudo fdisk /dev/oracleoci/oraclevdb
# Follow prompts: n (new), p (primary), 1 (partition), Enter (defaults), w (write)

# Or use parted for GPT
sudo parted /dev/oracleoci/oraclevdb
# mklabel gpt
# mkpart primary ext4 0% 100%
# quit
```

2. **Format Volume**:
```bash
# Format as ext4 (Linux)
sudo mkfs.ext4 /dev/oracleoci/oraclevdb1

# Or xfs (alternative)
sudo mkfs.xfs /dev/oracleoci/oraclevdb1
```

### 3.4 Mount Volume

1. **Create Mount Point**:
```bash
sudo mkdir /data
```

2. **Mount Volume**:
```bash
sudo mount /dev/oracleoci/oraclevdb1 /data
```

3. **Verify Mount**:
```bash
df -h
# Should show /data mounted
```

4. **Make Mount Permanent**:
```bash
# Add to /etc/fstab
echo '/dev/oracleoci/oraclevdb1 /data ext4 defaults,_netdev 0 2' | sudo tee -a /etc/fstab

# Verify fstab
cat /etc/fstab
```

5. **Set Permissions**:
```bash
# Set ownership (adjust user as needed)
sudo chown opc:opc /data
sudo chmod 755 /data
```

**✅ Checkpoint**: Volume mounted and ready for use.

## Task 4: Expand Volume (If Needed)

### 4.1 Expand Volume Size

1. **Navigate to Volume**:
   - **Storage** → **Block Volumes**
   - Click on volume

2. **Edit Volume**:
   - Click **"Edit"**

3. **Increase Size**:
   - **Volume Size**: Increase to desired size (e.g., 200 GB)
   - Click **"Save Changes"**

4. **Wait for Expansion**:
   - Expansion takes a few minutes
   - No downtime required

### 4.2 Resize File System

1. **SSH to Instance**

2. **Resize File System**:
```bash
# For ext4
sudo resize2fs /dev/oracleoci/oraclevdb1

# For xfs
sudo xfs_growfs /data

# Verify new size
df -h
```

**✅ Checkpoint**: Volume expanded successfully.

## Task 5: Configure Backups (10 minutes)

### 5.1 Create Manual Backup

1. **Navigate to Volume**:
   - Click on volume

2. **Create Backup**:
   - Click **"Backups"** in left menu
   - Click **"Create Backup"**

3. **Configure Backup**:
   - **Backup Name**: `ecommerce-prod-data-backup-<date>`
   - **Backup Type**: **Full Backup**
   - Click **"Create Backup"**

4. **Wait for Backup**:
   - Backup creation takes time based on volume size
   - Status: **Available**

### 5.2 Restore from Backup

1. **Navigate to Backups**:
   - **Storage** → **Block Volume Backups**

2. **Create Volume from Backup**:
   - Click on backup
   - Click **"Create Volume"**
   - Configure new volume
   - Click **"Create Volume"**

## Best Practices

### 1. Performance
- ✅ Use Balanced tier for most workloads
- ✅ Use Higher Performance for I/O-intensive apps
- ✅ Right-size volumes (can expand later)
- ✅ Monitor IOPS and throughput

### 2. Security
- ✅ Always encrypt production volumes
- ✅ Use Vault-managed keys
- ✅ Regular access reviews
- ✅ Secure mount points

### 3. Backup
- ✅ Enable backup policies
- ✅ Regular manual backups before major changes
- ✅ Test restore procedures
- ✅ Document backup/restore process

### 4. Management
- ✅ Use volume groups for organization
- ✅ Tag all volumes
- ✅ Document volume purposes
- ✅ Regular cleanup of unused volumes

## Troubleshooting

### Issue: Cannot attach volume
- **Solution**: Verify instance is running
- Check instance and volume are in same AD (unless regional)
- Verify attachment limits (check service limits)
- Check IAM permissions

### Issue: Volume not visible in OS
- **Solution**: Check device path
- Verify attachment is complete
- Run `lsblk` to list devices
- Check system logs: `sudo dmesg | tail`

### Issue: Cannot mount volume
- **Solution**: Verify volume is formatted
- Check file system type matches mount command
- Verify mount point exists and has permissions
- Check `/etc/fstab` syntax

### Issue: Performance issues
- **Solution**: Check volume performance tier
- Monitor IOPS utilization
- Consider upgrading to Higher Performance tier
- Review application I/O patterns

## Well-Architected Framework Alignment

**Reliability and Resilience** ✅:
- Persistent storage
- Automated backups
- Easy restore procedures

**Performance and Cost Optimization** ✅:
- Right-sized volumes
- Appropriate performance tiers
- Can expand without downtime

**Security and Compliance** ✅:
- Encryption at rest
- Access controls
- Audit logging

## Related Documentation

- [Storage Backup Strategy](./backup-strategy.md)
- [File Storage](./file-storage.md)
- [Object Storage](./object-storage.md)
- [Day 4 - Compute Setup](../../guides/step-by-step/day-4-compute.md)

---

**Completion Time**: Record your completion time. Typical setup takes 20-30 minutes per volume.

**Next Steps**: Configure application to use mounted volume, set up monitoring, implement backup strategy.

