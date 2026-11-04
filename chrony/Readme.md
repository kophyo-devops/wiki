# NTP ( Network Time Protol ) 

1. [NTP Server Installation](./server/installation.md)
2. [NTP Server Configuration](./server/configuration.md)
3. [NTP Client Installation](./client/installation.md)
4. [NTP Client Configuration](./client/configuration.md)

```mermaid
graph TD
    EXT[("External NTP Pool\n(time.google.com)")]
    
    subgraph "Datacenter Infrastructure"
        NTPSRV["NTP Master Server\n(Stratum 2)\nIP: 192.168.10.100"]
        
        APP["App Servers"]
        DB["Database Servers"]
        INFRA["Network Devices"]
    end

    EXT -- "Sync Time (UDP 123)" --> NTPSRV
    NTPSRV -.-> APP
    NTPSRV -.-> DB
    NTPSRV -.-> INFRA

```