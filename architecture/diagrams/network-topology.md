# How My Network is Set Up

This diagram shows how I've structured my OCI network. It might look complex, but once you understand the pattern, it makes sense. Let me walk you through it.

```mermaid
graph TB
    subgraph "Internet"
        Internet[Internet]
    end
    
    subgraph "OCI Tenancy"
        subgraph "Platform VCN"
            PlatformVCN[platform-vcn<br/>10.0.0.0/16]
            PlatformPublic[Public Subnet<br/>10.0.1.0/24]
            PlatformPrivate[Private Subnet<br/>10.0.10.0/24]
            PlatformDB[DB Subnet<br/>10.0.20.0/24]
            IGW[Internet Gateway]
            NAT[NAT Gateway]
            SGW[Service Gateway]
            LB[Load Balancer]
        end
        
        subgraph "Ecommerce VCN"
            EcommerceVCN[ecommerce-vcn<br/>10.1.0.0/16]
            EcommercePublic[Public Subnet<br/>10.1.1.0/24]
            EcommercePrivate[Private Subnet<br/>10.1.10.0/24]
            EcommerceDB[DB Subnet<br/>10.1.20.0/24]
        end
        
        subgraph "Finance VCN"
            FinanceVCN[finance-vcn<br/>10.2.0.0/16]
            FinancePublic[Public Subnet<br/>10.2.1.0/24]
            FinancePrivate[Private Subnet<br/>10.2.10.0/24]
            FinanceDB[DB Subnet<br/>10.2.20.0/24]
        end
        
        DRG[Dynamic Routing Gateway]
    end
    
    Internet -->|Public Access| IGW
    IGW --> PlatformPublic
    NAT --> Internet
    PlatformPrivate --> NAT
    PlatformVCN --> DRG
    EcommerceVCN --> DRG
    FinanceVCN --> DRG
    DRG -->|Peering| PlatformVCN
    DRG -->|Peering| EcommerceVCN
    DRG -->|Peering| FinanceVCN
    SGW -->|OCI Services| PlatformVCN
    
    style PlatformVCN fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style EcommerceVCN fill:#50C878,stroke:#2E7D4E,color:#fff
    style FinanceVCN fill:#FF8C00,stroke:#CC7000,color:#fff
    style IGW fill:#FFD700,stroke:#B8860B,color:#000
    style NAT fill:#FFD700,stroke:#B8860B,color:#000
    style DRG fill:#DC143C,stroke:#8B0000,color:#fff
```

## My CIDR Plan

I use a simple pattern for IP addresses. Each VCN gets a `/16` block (that's 65,536 IPs - way more than you'll ever need, but gives you room to grow).

**Platform VCN**: `10.0.0.0/16`
- Public subnet: `10.0.1.0/24` (256 IPs) - for load balancers, bastion
- Private subnet: `10.0.10.0/24` (256 IPs) - for application servers
- DB subnet: `10.0.20.0/24` (256 IPs) - for databases
- I leave `10.0.0.0/24` and some others reserved for future use

**Project VCNs**: Each project gets its own `/16`
- Ecommerce: `10.1.0.0/16`
- Finance: `10.2.0.0/16`
- Analytics: `10.3.0.0/16`
- HR: `10.4.0.0/16`

**Why this pattern?** Easy to remember. Platform is 10.0.x.x, ecommerce is 10.1.x.x, finance is 10.2.x.x. When you see an IP, you immediately know which VCN it's in.

**Subnet pattern**: I use `.1.x` for public, `.10.x` for private, `.20.x` for database. Consistent across all VCNs. Makes it easy to remember.

## How Subnets Work

Here's what goes in each subnet type:

```mermaid
graph TD
    subgraph "VCN: 10.1.0.0/16"
        subgraph "Public Subnet: 10.1.1.0/24"
            PublicLB[Load Balancer]
            PublicBastion[Bastion Service]
            PublicNAT[NAT Gateway]
        end
        
        subgraph "Private Subnet: 10.1.10.0/24"
            PrivateApp1[Application Instance 1]
            PrivateApp2[Application Instance 2]
            PrivateApp3[Application Instance 3]
        end
        
        subgraph "DB Subnet: 10.1.20.0/24"
            DB1[Autonomous Database]
            DB2[MySQL Instance]
        end
        
        subgraph "Backup Subnet: 10.1.30.0/24"
            Backup[Backup Storage]
        end
    end
    
    Internet --> PublicLB
    PublicLB --> PrivateApp1
    PublicLB --> PrivateApp2
    PublicLB --> PrivateApp3
    PrivateApp1 --> DB1
    PrivateApp2 --> DB2
    PrivateApp3 --> Backup
    
    style PublicLB fill:#FFD700,stroke:#B8860B,color:#000
    style PrivateApp1 fill:#50C878,stroke:#2E7D4E,color:#fff
    style PrivateApp2 fill:#50C878,stroke:#2E7D4E,color:#fff
    style PrivateApp3 fill:#50C878,stroke:#2E7D4E,color:#fff
    style DB1 fill:#DC143C,stroke:#8B0000,color:#fff
    style DB2 fill:#DC143C,stroke:#8B0000,color:#fff
```

**Public subnet**: Things that need to be reachable from the internet. Load balancers, bastion hosts, NAT gateways. These have public IPs.

**Private subnet**: Application servers. They don't need public IPs - they're accessed through the load balancer. They can reach the internet through NAT Gateway (outbound only).

**DB subnet**: Databases. No internet access at all. Only accessible from private subnets. Maximum security.

**Why separate subnets?** Security. If someone gets into your public subnet, they still can't directly access your database. You have to go through multiple layers.

## Routing - How Traffic Flows

This confused me at first. Route tables control where traffic goes.

```mermaid
graph LR
    subgraph "Public Route Table"
        PublicRT[Public Route Table]
        PublicRT -->|0.0.0.0/0| IGW[Internet Gateway]
    end
    
    subgraph "Private Route Table"
        PrivateRT[Private Route Table]
        PrivateRT -->|0.0.0.0/0| NAT[NAT Gateway]
        PrivateRT -->|10.0.0.0/8| DRG[Dynamic Routing Gateway]
        PrivateRT -->|OCI Services| SGW[Service Gateway]
    end
    
    subgraph "DB Route Table"
        DBRT[DB Route Table]
        DBRT -->|10.0.0.0/8| DRG[Dynamic Routing Gateway]
        DBRT -->|OCI Services| SGW[Service Gateway]
        DBRT -.->|No Internet| NoInternet[No Internet Access]
    end
    
    style PublicRT fill:#FFD700,stroke:#B8860B,color:#000
    style PrivateRT fill:#50C878,stroke:#2E7D4E,color:#fff
    style DBRT fill:#DC143C,stroke:#8B0000,color:#fff
```

**Public subnet route table**:
- `0.0.0.0/0` → Internet Gateway (everything goes to internet)
- `10.0.0.0/8` → DRG (for inter-VCN communication)

**Private subnet route table**:
- `0.0.0.0/0` → NAT Gateway (outbound internet, no inbound)
- `10.0.0.0/8` → DRG (inter-VCN communication)
- OCI services → Service Gateway (for Object Storage, etc.)

**DB subnet route table**:
- `10.0.0.0/8` → DRG (can talk to other VCNs)
- OCI services → Service Gateway
- No internet gateway (completely isolated from internet)

**The key**: `0.0.0.0/0` means "everything else". So if traffic doesn't match a more specific route, it goes to the default route.

## Hub and Spoke Model

I use a hub-and-spoke model. Platform VCN is the hub, project VCNs are spokes.

```mermaid
graph TB
    subgraph "Hub: Platform VCN"
        PlatformVCN[Platform VCN<br/>10.0.0.0/16]
        DRG[Dynamic Routing Gateway]
    end
    
    subgraph "Spoke: Project VCNs"
        EcommerceVCN[Ecommerce VCN<br/>10.1.0.0/16]
        FinanceVCN[Finance VCN<br/>10.2.0.0/16]
        AnalyticsVCN[Analytics VCN<br/>10.3.0.0/16]
    end
    
    subgraph "On-Premises"
        OnPrem[Corporate Data Center<br/>192.168.0.0/16]
        VPN[Site-to-Site VPN]
    end
    
    DRG -->|VCN Attachment| EcommerceVCN
    DRG -->|VCN Attachment| FinanceVCN
    DRG -->|VCN Attachment| AnalyticsVCN
    DRG -->|IPSec VPN| VPN
    VPN --> OnPrem
    
    style PlatformVCN fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style DRG fill:#DC143C,stroke:#8B0000,color:#fff
    style EcommerceVCN fill:#50C878,stroke:#2E7D4E,color:#fff
    style FinanceVCN fill:#FF8C00,stroke:#CC7000,color:#fff
    style AnalyticsVCN fill:#9370DB,stroke:#6A4C93,color:#fff
```

**How it works**: All VCNs attach to the DRG. The DRG routes traffic between them. If ecommerce needs to talk to finance, traffic goes through the DRG.

**Why hub-and-spoke?** Centralized management. Shared services (monitoring, security) are in the platform VCN and accessible from all project VCNs. Easy to add new projects - just attach new VCN to DRG.

**On-premises**: If you need to connect to your corporate network, attach a VPN to the DRG. Then all VCNs can reach on-premises.

## Internet Connectivity

Here's how things reach the internet:

```mermaid
graph LR
    subgraph "Public Resources"
        PublicLB[Load Balancer]
        PublicBastion[Bastion Service]
    end
    
    subgraph "Private Resources"
        PrivateApp[Application Instances]
        NAT[NAT Gateway]
    end
    
    Internet[Internet]
    
    Internet <-->|Direct| PublicLB
    Internet <-->|Bastion| PublicBastion
    PrivateApp -->|Outbound Only| NAT
    NAT --> Internet
    
    style PublicLB fill:#FFD700,stroke:#B8860B,color:#000
    style PublicBastion fill:#FFD700,stroke:#B8860B,color:#000
    style PrivateApp fill:#50C878,stroke:#2E7D4E,color:#fff
    style NAT fill:#4A90E2,stroke:#2E5C8A,color:#fff
```

**Public resources**: Load balancers and bastion hosts have public IPs and connect directly to the internet through Internet Gateway. Two-way traffic (inbound and outbound).

**Private resources**: Application instances use NAT Gateway. Only outbound traffic - they can reach the internet, but nothing can reach them from the internet. Much more secure.

**Why NAT Gateway?** Your app servers need to download packages, call APIs, etc. But they don't need to be directly accessible from the internet. NAT Gateway gives them internet access without exposing them.

## Network Security Groups

I use NSGs for fine-grained control:

```mermaid
graph TD
    subgraph "Web Tier NSG"
        WebNSG[Web Tier NSG]
        WebNSG -->|Allow 80,443| Internet
        WebNSG -->|Allow 8080| AppNSG
    end
    
    subgraph "Application Tier NSG"
        AppNSG[Application Tier NSG]
        AppNSG -->|Allow 3306| DBNSG
        AppNSG -->|Allow 8080| WebNSG
    end
    
    subgraph "Database Tier NSG"
        DBNSG[Database Tier NSG]
        DBNSG -->|Allow 3306| AppNSG
        DBNSG -.->|Deny All| Internet
    end
    
    style WebNSG fill:#FFD700,stroke:#B8860B,color:#000
    style AppNSG fill:#50C878,stroke:#2E7D4E,color:#fff
    style DBNSG fill:#DC143C,stroke:#8B0000,color:#fff
```

**How NSGs work**: You create NSGs for each tier (web, app, database), then attach them to resources. Web tier can talk to app tier, app tier can talk to database tier, but database can't talk to internet.

**Why NSGs?** Micro-segmentation. Even if someone gets into your web tier, they can't directly access the database. They have to go through the app tier, which has its own security.

## High Availability - Multi-AD

For production, I deploy across multiple Availability Domains:

```mermaid
graph TB
    subgraph "Region: ap-mumbai-1"
        subgraph "AD-1"
            AD1Public[Public Subnet AD1]
            AD1Private[Private Subnet AD1]
            AD1DB[DB Subnet AD1]
        end
        
        subgraph "AD-2"
            AD2Public[Public Subnet AD2]
            AD2Private[Private Subnet AD2]
            AD2DB[DB Subnet AD2]
        end
        
        subgraph "AD-3"
            AD3Public[Public Subnet AD3]
            AD3Private[Private Subnet AD3]
            AD3DB[DB Subnet AD3]
        end
        
        LB[Load Balancer<br/>Multi-AD]
    end
    
    LB --> AD1Public
    LB --> AD2Public
    LB --> AD3Public
    AD1Private --> AD1DB
    AD2Private --> AD2DB
    AD3Private --> AD3DB
    
    style LB fill:#DC143C,stroke:#8B0000,color:#fff
    style AD1Public fill:#50C878,stroke:#2E7D4E,color:#fff
    style AD2Public fill:#50C878,stroke:#2E7D4E,color:#fff
    style AD3Public fill:#50C878,stroke:#2E7D4E,color:#fff
```

**How it works**: I use regional subnets that span all Availability Domains. OCI automatically distributes resources across ADs. If one AD goes down, resources in other ADs keep running.

**Load balancer**: Distributes traffic across all ADs. If one AD fails, traffic automatically goes to other ADs.

**Why multi-AD?** High availability. Protects against AD failures. For production, it's worth the extra cost.

## Things I've Learned

**CIDR planning**: Plan your IP ranges before you start. Once you create a VCN, changing the CIDR is a pain. Better to get it right from the start.

**Subnet separation**: Keep public, private, and database subnets separate. Makes security way easier.

**Route tables**: One per subnet type. Public subnet gets public route table, private gets private route table, DB gets DB route table. Don't mix them up.

**DRG costs money**: But for enterprise setups, it's worth it. Makes inter-VCN communication easy and supports on-premises connectivity.

**Regional subnets**: Use regional subnets (span all ADs) unless you have a specific reason not to. Automatic high availability.

**NSGs vs Security Lists**: I use both. NSGs for fine-grained control, Security Lists as backup. Defense in depth.

## Questions?

If you're wondering why I did something a certain way, it's probably because I learned the hard way. Feel free to adapt this to your needs.

The key is understanding the flow: Internet → Internet Gateway → Public Subnet → Load Balancer → Private Subnet → Database Subnet. Each layer adds security.

Check out the Day 2 guide for step-by-step instructions on building this.
