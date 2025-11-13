# How Data Flows Through My Setup

Understanding data flow is important for security, performance, and troubleshooting. Let me show you how data moves through different scenarios.

## Web Application - The Typical Flow

Here's how a typical web request flows through the system:

```mermaid
sequenceDiagram
    participant User
    participant WAF
    participant LB
    participant App
    participant DB
    participant Storage
    
    User->>WAF: HTTPS Request
    WAF->>WAF: Security Check
    WAF->>LB: Forward Request
    LB->>LB: SSL Termination
    LB->>App: HTTP Request
    App->>DB: Query Data
    DB->>App: Return Data
    App->>Storage: Store Files
    Storage->>App: Confirm Storage
    App->>LB: HTTP Response
    LB->>WAF: Forward Response
    WAF->>User: HTTPS Response
```

**The flow**:
1. User sends HTTPS request
2. WAF checks for attacks (SQL injection, XSS, etc.)
3. Load balancer terminates SSL (decrypts HTTPS)
4. Request goes to app server (HTTP, not HTTPS - internal network)
5. App queries database
6. App stores files in Object Storage
7. Response flows back the same way

**Why this matters**: Understanding the flow helps you troubleshoot. If users can't access your app, check each step: WAF blocking? Load balancer healthy? App servers running? Database accessible?

## Multi-Tier Architecture

Here's how a typical three-tier app is structured:

```mermaid
graph TB
    subgraph "Internet"
        Users[Internet Users]
    end
    
    subgraph "Public Subnet"
        WAF[Web Application Firewall]
        LB[Load Balancer]
    end
    
    subgraph "Private Subnet - Web Tier"
        Web1[Web Server 1]
        Web2[Web Server 2]
        Web3[Web Server 3]
    end
    
    subgraph "Private Subnet - App Tier"
        App1[Application Server 1]
        App2[Application Server 2]
    end
    
    subgraph "DB Subnet - Data Tier"
        DB[Autonomous Database]
        Cache[Redis Cache]
    end
    
    subgraph "Storage"
        ObjectStorage[Object Storage]
        FileStorage[File Storage]
    end
    
    Users --> WAF
    WAF --> LB
    LB --> Web1
    LB --> Web2
    LB --> Web3
    Web1 --> App1
    Web2 --> App2
    Web3 --> App1
    App1 --> DB
    App2 --> DB
    App1 --> Cache
    App2 --> Cache
    App1 --> ObjectStorage
    App2 --> FileStorage
    
    style WAF fill:#DC143C,stroke:#8B0000,color:#fff
    style LB fill:#FF8C00,stroke:#CC7000,color:#fff
    style Web1 fill:#50C878,stroke:#2E7D4E,color:#fff
    style App1 fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style DB fill:#9370DB,stroke:#6A4C93,color:#fff
```

**The tiers**:
- **Web tier**: Web servers (Nginx, Apache) - handle HTTP requests
- **App tier**: Application servers (your code) - process business logic
- **Data tier**: Databases and cache - store data

**Why separate tiers?** Security and scalability. If web tier is compromised, app tier is still protected. You can scale each tier independently.

**Load balancer**: Distributes traffic across multiple web servers. If one fails, others handle traffic.

## CI/CD Pipeline - How Code Gets Deployed

Here's how code flows from development to production:

```mermaid
graph LR
    subgraph "Source Control"
        Git[Git Repository]
    end
    
    subgraph "CI/CD Platform"
        Build[Build Stage]
        Test[Test Stage]
        Security[Security Scan]
        Package[Package Stage]
    end
    
    subgraph "Container Registry"
        Registry[OCI Container Registry]
    end
    
    subgraph "Kubernetes"
        Dev[Dev Cluster]
        Stage[Stage Cluster]
        Prod[Prod Cluster]
    end
    
    Git --> Build
    Build --> Test
    Test --> Security
    Security --> Package
    Package --> Registry
    Registry --> Dev
    Dev --> Stage
    Stage --> Prod
    
    style Git fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style Build fill:#50C878,stroke:#2E7D4E,color:#fff
    style Registry fill:#FF8C00,stroke:#CC7000,color:#fff
    style Prod fill:#DC143C,stroke:#8B0000,color:#fff
```

**The flow**:
1. Developer pushes code to Git
2. CI/CD pipeline triggers
3. Build stage compiles code
4. Test stage runs tests
5. Security scan checks for vulnerabilities
6. Package stage creates container image
7. Image pushed to Container Registry
8. Deployed to dev, then stage, then prod

**Why this matters**: Understanding the flow helps you debug deployment issues. Is the build failing? Tests failing? Security scan blocking? Check each stage.

## Backup and Recovery - Protecting Your Data

Here's how backups flow:

```mermaid
graph TD
    subgraph "Production"
        ProdDB[Production Database]
        ProdStorage[Production Storage]
    end
    
    subgraph "Backup Service"
        Backup[Automated Backup]
        Vault[Backup Vault]
    end
    
    subgraph "Object Storage"
        BackupBucket[Backup Bucket<br/>Standard Tier]
    end
    
    subgraph "Archive Storage"
        ArchiveBucket[Archive Bucket<br/>Archive Tier]
    end
    
    subgraph "Disaster Recovery"
        DRRegion[DR Region]
        DRDB[DR Database]
    end
    
    ProdDB --> Backup
    ProdStorage --> Backup
    Backup --> Vault
    Vault --> BackupBucket
    BackupBucket -->|After 30 days| ArchiveBucket
    BackupBucket --> DRRegion
    DRRegion --> DRDB
    
    style ProdDB fill:#DC143C,stroke:#8B0000,color:#fff
    style Backup fill:#FF8C00,stroke:#CC7000,color:#fff
    style BackupBucket fill:#50C878,stroke:#2E7D4E,color:#fff
    style DRRegion fill:#4A90E2,stroke:#2E5C8A,color:#fff
```

**The flow**:
1. Production data is backed up automatically
2. Backups stored in Backup Vault
3. Vault replicates to Object Storage (Standard tier - fast access)
4. After 30 days, moved to Archive tier (cheaper, slower)
5. Backups also replicated to DR region

**Why this matters**: If production fails, you can restore from backup. If the entire region fails, you can restore in DR region.

**Pro tip**: Test your restore procedures. Don't wait until disaster strikes to find out your backups don't work.

## File Upload Flow - How Users Upload Files

Here's how file uploads work:

```mermaid
graph TD
    subgraph "User"
        User[User Uploads File]
    end
    
    subgraph "Application"
        App[Web Application]
        Validation[File Validation]
    end
    
    subgraph "Storage"
        TempBucket[Temp Bucket<br/>Standard Tier]
        ProcessedBucket[Processed Bucket]
    end
    
    subgraph "Processing"
        Function[OCI Function]
        Notification[Event Notification]
    end
    
    subgraph "Database"
        Metadata[Metadata DB]
    end
    
    User --> App
    App --> Validation
    Validation --> TempBucket
    TempBucket --> Notification
    Notification --> Function
    Function --> ProcessedBucket
    Function --> Metadata
    ProcessedBucket --> User
    
    style User fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style TempBucket fill:#FF8C00,stroke:#CC7000,color:#fff
    style Function fill:#50C878,stroke:#2E7D4E,color:#fff
    style ProcessedBucket fill:#DC143C,stroke:#8B0000,color:#fff
```

**The flow**:
1. User uploads file through web app
2. App validates file (size, type, etc.)
3. File stored in temp bucket
4. Object Storage triggers event notification
5. OCI Function processes file (resize, convert, etc.)
6. Processed file stored in processed bucket
7. Metadata saved to database
8. User can download processed file

**Why this pattern?** Asynchronous processing. User doesn't wait for file processing. Function handles it in the background.

## Monitoring and Logging - How I Track Everything

Here's how logs and metrics flow:

```mermaid
graph TB
    subgraph "Resources"
        Compute[Compute Instances]
        Database[Databases]
        Storage[Storage]
        Network[Network]
    end
    
    subgraph "Logging"
        ServiceLogs[Service Logs]
        CustomLogs[Custom Logs]
        AuditLogs[Audit Logs]
    end
    
    subgraph "Log Analytics"
        LogAnalytics[Log Analytics]
        LogGroups[Log Groups]
    end
    
    subgraph "Monitoring"
        Metrics[Metrics]
        Alarms[Alarms]
        Dashboards[Dashboards]
    end
    
    subgraph "Notifications"
        Email[Email]
        PagerDuty[PagerDuty]
        Slack[Slack]
    end
    
    Compute --> ServiceLogs
    Database --> ServiceLogs
    Storage --> CustomLogs
    Network --> AuditLogs
    ServiceLogs --> LogAnalytics
    CustomLogs --> LogAnalytics
    AuditLogs --> LogAnalytics
    LogAnalytics --> LogGroups
    ServiceLogs --> Metrics
    Metrics --> Alarms
    Alarms --> Dashboards
    Alarms --> Email
    Alarms --> PagerDuty
    Alarms --> Slack
    
    style Compute fill:#50C878,stroke:#2E7D4E,color:#fff
    style LogAnalytics fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style Alarms fill:#DC143C,stroke:#8B0000,color:#fff
    style Notifications fill:#FF8C00,stroke:#CC7000,color:#fff
```

**The flow**:
1. Resources generate logs and metrics
2. Logs go to Log Analytics
3. Metrics go to Monitoring
4. Alarms trigger based on metrics
5. Alarms send notifications (email, PagerDuty, Slack)
6. Dashboards show everything in one place

**Why this matters**: When something breaks, logs and metrics tell you what happened. Alarms alert you before users notice.

## Things I've Learned

**Understand the flow**: When troubleshooting, trace the data flow. Where does it start? Where does it go? Where does it fail?

**Log everything**: You can't debug what you can't see. Log important events, errors, and state changes.

**Monitor proactively**: Don't wait for users to report problems. Monitor metrics and set alarms.

**Test data flows**: Test backup/restore, file uploads, API calls. Make sure everything works before you need it.

**Document flows**: When you understand a flow, document it. You'll forget later, and others need to understand it too.

## Questions?

Understanding data flow helps with:
- **Security**: Know where data goes, where to add security controls
- **Performance**: Identify bottlenecks, optimize slow paths
- **Troubleshooting**: Trace problems through the system
- **Design**: Design better architectures

If you're wondering how data flows in a specific scenario, trace it step by step. Start at the source, follow it through each component, end at the destination.

Check out the monitoring and operations guides for more details on setting this up.
