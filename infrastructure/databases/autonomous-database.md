# Autonomous Database Setup Guide - Complete Step-by-Step

## Overview

Autonomous Database is a fully managed database service with automatic patching, scaling, and tuning. This guide provides detailed step-by-step instructions for creating and configuring Autonomous Database in your enterprise OCI environment.

**Estimated Time**: 30-45 minutes  
**Prerequisites**: VCN and subnets from Day 2, database subnet created

## What is Autonomous Database?

Autonomous Database provides:
- **Fully Managed**: Automatic patching, backups, tuning
- **Self-Scaling**: Automatically scales based on workload
- **High Availability**: Built-in redundancy and failover
- **Security**: Encryption, network isolation, access controls
- **Multiple Deployment Types**: ATP, ADW, JSON Database

## Deployment Types

### Autonomous Transaction Processing (ATP)
- **Use Case**: OLTP workloads, transactional applications
- **Workload**: High-frequency reads and writes
- **Examples**: E-commerce, CRM, ERP systems

### Autonomous Data Warehouse (ADW)
- **Use Case**: Analytics, data warehousing, BI
- **Workload**: Complex queries, large datasets
- **Examples**: Business intelligence, reporting, analytics

### Autonomous JSON Database
- **Use Case**: JSON document storage and queries
- **Workload**: Document-based applications
- **Examples**: Content management, catalogs, user profiles

## Task 1: Create Autonomous Database (30 minutes)

### 1.1 Navigate to Autonomous Database

1. **Sign in to OCI Console** as IAM admin user
2. **Navigate to Autonomous Database**:
   - **Oracle Database** → **Autonomous Database**
   - Or search for "Autonomous Database"

3. **Select Compartment**:
   - Use compartment filter: Select **ecommerce-prod** (or your database compartment)
   - **Note**: For production, use production compartment

### 1.2 Create Autonomous Database

1. **Create Autonomous Database**:
   - Click **"Create Autonomous Database"**

2. **Configure Basic Information**:
   - **Compartment**: Select **ecommerce-prod**
   - **Display Name**: `ecommerce-prod-db`
   - **Database Name**: `ECOM_PROD` (uppercase, alphanumeric, max 14 chars)
   - **Deployment Type**: 
     - **Shared Infrastructure** (Recommended for most use cases)
       - Lower cost
       - Suitable for most workloads
     - **Dedicated Infrastructure** (For isolation requirements)
       - Higher cost
       - Complete isolation
   - **Database Type**: 
     - **Autonomous Transaction Processing** (for OLTP)
     - **Autonomous Data Warehouse** (for analytics)
     - **Autonomous JSON Database** (for JSON workloads)
   - Click **"Next"**

3. **Configure Database**:
   - **Choose a workload type**: 
     - **Transaction Processing** (ATP)
     - **Data Warehouse** (ADW)
     - **JSON** (JSON Database)
   - **Choose a deployment type**:
     - **Serverless** (Recommended)
       - Automatic scaling
       - Pay per use
     - **Dedicated**
       - Fixed capacity
       - Predictable costs
   - **Always Free**: ✅ If using Free Tier (or ❌ for paid)
   - **Database Version**: **19c** (or latest available)
   - **OCPU Count**: 
     - **Free Tier**: 1 OCPU (fixed)
     - **Paid**: 1-128 OCPUs (start with 1, can scale)
   - **Storage (TB)**: 
     - **Free Tier**: 1 TB (fixed)
     - **Paid**: 1-512 TB
   - **Auto Scaling**: ✅ **Enable** (recommended)
   - Click **"Next"**

4. **Configure Database Credentials**:
   - **Administrator Credentials**:
     - **Username**: `ADMIN` (default, cannot change)
     - **Password**: Create strong password (12+ characters)
     - **Confirm Password**: Re-enter password
     - **⚠️ Save password securely** - you'll need it to connect
   - **License Type**:
     - **License Included** (recommended)
     - **Bring Your Own License (BYOL)**
   - Click **"Next"**

5. **Configure Network Access**:
   - **Network Access Type**:
     - **Secure Access from Everywhere** (Public access with IP whitelist)
       - **Access Control List**: Add IP addresses/CIDR blocks
       - Example: `0.0.0.0/0` (not recommended for production)
       - Better: Specific IPs or corporate CIDR blocks
     - **Private Endpoint** (Recommended for production)
       - **VCN**: Select **ecommerce-prod-vcn**
       - **Subnet**: Select **ecommerce-prod-db-subnet**
       - **Network Security Group**: Select database NSG (if created)
   - **Mutual TLS (mTLS)**: ✅ **Require** (recommended for security)
   - Click **"Next"**

6. **Configure Contact Email**:
   - **Contact Email**: Enter email for operational notifications
   - Click **"Next"**

7. **Review and Create**:
   - Review all settings
   - **Tags**: Add tags:
     - `org-tags.project` = `ecommerce`
     - `org-tags.env` = `prod`
     - `org-tags.owner` = `ecommerce-team`
     - `org-tags.cost_center` = `ecommerce-prod`
     - `org-tags.managed_by` = `manual`
   - Click **"Create Autonomous Database"**

8. **Wait for Provisioning**:
   - Database creation takes 5-10 minutes
   - Status: **Provisioning** → **Available**
   - **Note**: You'll receive email when ready

### 1.3 Note Database Details

1. **View Database Details**:
   - Click on database name
   - **Note Important Information**:
     - **OCID**: Database OCID
     - **Service Console URL**: For database management
     - **Connection Strings**: For application connections
     - **Wallet Location**: Download wallet for secure connections

**✅ Checkpoint**: Autonomous Database created and available.

## Task 2: Configure Database Access (15 minutes)

### 2.1 Download Wallet

1. **Navigate to Database**:
   - Click on **"ecommerce-prod-db"**

2. **Download Wallet**:
   - Click **"DB Connection"** button
   - Click **"Download Wallet"**
   - **Password**: Enter wallet password (save securely)
   - Click **"Download"**
   - Save wallet file securely (contains certificates)

3. **Extract Wallet**:
   - Extract ZIP file
   - Contains: `tnsnames.ora`, `sqlnet.ora`, certificates

### 2.2 Configure Connection Strings

1. **View Connection Strings**:
   - In **DB Connection** page
   - **Connection Type**: 
     - **TLS** (recommended)
     - **Mutual TLS (mTLS)** (more secure)

2. **Connection String Examples**:
   ```
   ecommerce_prod_high = (description=...)
   ecommerce_prod_medium = (description=...)
   ecommerce_prod_low = (description=...)
   ```
   - **High**: For high availability
   - **Medium**: For balanced performance
   - **Low**: For cost optimization

### 2.3 Test Connection

**Using SQL*Plus**:
```bash
# Set TNS_ADMIN to wallet location
export TNS_ADMIN=/path/to/wallet

# Connect
sqlplus ADMIN@ecommerce_prod_high
# Enter password when prompted
```

**Using SQL Developer**:
1. Open SQL Developer
2. New Connection
3. Connection Type: **Cloud Wallet**
4. Browse to wallet location
5. Enter username/password
6. Test connection

**✅ Checkpoint**: Database connection verified.

## Task 3: Configure Database Settings (10 minutes)

### 3.1 Enable Auto Scaling

1. **Navigate to Database**:
   - Click on **"ecommerce-prod-db"**

2. **Edit Database**:
   - Click **"Edit"**

3. **Configure Auto Scaling**:
   - **Auto Scaling**: ✅ **Enabled** (if not already)
   - **Minimum OCPU Count**: **1**
   - **Maximum OCPU Count**: **4** (adjust based on needs)
   - Click **"Save Changes"**

### 3.2 Configure Backups

1. **Navigate to Backups**:
   - Click **"Backups"** in left menu

2. **Review Backup Configuration**:
   - **Backup Retention**: **60 days** (default, can adjust)
   - **Backup Window**: Automatic (can customize)

3. **Manual Backup** (Optional):
   - Click **"Create Backup"**
   - **Backup Name**: `manual-backup-<date>`
   - Click **"Create Backup"**

### 3.3 Configure Maintenance

1. **Navigate to Maintenance**:
   - Click **"Maintenance"** in left menu

2. **Review Maintenance Windows**:
   - Automatic maintenance is scheduled
   - Can customize maintenance window
   - Updates are automatic

## Task 4: Secure Database Access (10 minutes)

### 4.1 Configure Network Security

1. **Update Access Control List** (if using public access):
   - **Database** → **"DB Connection"** → **"Edit Access Control List"**
   - Add specific IP addresses or CIDR blocks
   - Remove `0.0.0.0/0` if present
   - Click **"Save Changes"**

2. **Use Private Endpoint** (Recommended):
   - If not already configured, consider migrating to private endpoint
   - More secure
   - No internet exposure

### 4.2 Enable Database Security Features

1. **Navigate to Database**:
   - Click on database

2. **Security Features** (Automatic):
   - ✅ Encryption at rest (automatic)
   - ✅ Encryption in transit (TLS/mTLS)
   - ✅ Network isolation
   - ✅ Access controls

### 4.3 Configure Database Users

1. **Access Service Console**:
   - Click **"Service Console"** button
   - Or use Service Console URL from database details

2. **Create Application Users**:
   - Navigate to **Administration** → **Database Users**
   - Click **"Create User"**
   - **Username**: `app_user`
   - **Password**: Strong password
   - **Roles**: Select appropriate roles
   - Click **"Create User"**

**✅ Checkpoint**: Database secured and configured.

## Best Practices

### 1. Network Security
- ✅ Use private endpoints for production
- ✅ Restrict access control lists
- ✅ Use NSGs for additional security
- ✅ Enable mTLS for connections

### 2. Performance
- ✅ Enable auto scaling
- ✅ Right-size initial OCPU count
- ✅ Monitor performance metrics
- ✅ Use appropriate connection type (high/medium/low)

### 3. Cost Optimization
- ✅ Start with minimum OCPU count
- ✅ Use auto scaling
- ✅ Monitor usage and optimize
- ✅ Use appropriate storage tier

### 4. Backup and Recovery
- ✅ Automatic backups enabled
- ✅ Test restore procedures
- ✅ Document recovery procedures
- ✅ Regular backup verification

## Troubleshooting

### Issue: Cannot create database
- **Solution**: Verify compartment permissions
- Check service limits
- Verify network configuration
- Check quota limits

### Issue: Cannot connect to database
- **Solution**: Verify wallet is downloaded
- Check access control list (if public)
- Verify network security groups (if private)
- Check connection string is correct
- Verify password is correct

### Issue: Database performance issues
- **Solution**: Check OCPU utilization
- Enable auto scaling
- Review slow queries
- Consider increasing OCPU count

### Issue: Backup not working
- **Solution**: Verify backup configuration
- Check backup retention settings
- Review backup logs
- Contact support if needed

## Well-Architected Framework Alignment

**Security and Compliance** ✅:
- Encryption at rest and in transit
- Network isolation
- Access controls
- Audit logging

**Reliability and Resilience** ✅:
- Automatic backups
- High availability
- Auto scaling
- Failover capabilities

**Performance and Cost Optimization** ✅:
- Auto scaling
- Right-sizing
- Cost-effective storage
- Performance monitoring

## Related Documentation

- [Database Strategy](./database-strategy.md)
- [Backup and Disaster Recovery](./backup-disaster-recovery.md)
- [MySQL and PostgreSQL](./mysql-postgresql.md)

---

**Completion Time**: Record your completion time. Typical setup takes 30-45 minutes.

**Next Steps**: Configure application connections, set up monitoring, implement backup strategies.

