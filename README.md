# Dental Clinic IT Troubleshooting Log

## Part 1: SQL Server TCP/IP Reachability Troubleshooting



### Problem Statement

- Client workstations on the local clinic network failed to connect to the SQL Server database instance used by the dental practice management software.



### Root Causes & Fixes Applied

- **Enable TCP/IP Protocol:** Opened **SQL Server Configuration Manager** > **SQL Server Network Configuration** > **Protocols**, enabled **TCP/IP**, and set static TCP port `1433` under `IPAll`.

- **Restart Database Service:** Restarted the **SQL Server** service in `services.msc` so the updated network listener settings took effect.

- **Windows Defender Firewall Rules:** Created inbound firewall rules on the host allowing **TCP port `1433`** (and **UDP port `1434`** for SQL Server Browser if using named instances) scoped to the private clinic subnet.

- **Client Connectivity Verification:** Verified host-to-server port reachability via PowerShell (`Test-NetConnection <DB_HOST> -Port 1433` -> `TcpTestSucceeded : True`) and confirmed full database login from client workstations.

---

## Part 2: 3Shape TRIOS 5 Wireless Connection Troubleshooting

## Environment & Hardware
* **Scanner:** 3Shape TRIOS 5 (`[REDACTED_SERIAL]`) — Direct Wireless Mode
* **OS:** Windows 11
* **3Shape USB Adapter:** TP-Link 3Shape Wireless USB Adapter (Listed as `Wi-Fi 3`, hosting `ScannerNet`)
* **Clinic Internet Adapter:** Secondary USB Wi-Fi Module (`Wi-Fi 2`, connected to `[CLINIC_WIFI_2.4GHZ]`)

## Problem Statement & Symptoms
* The TRIOS 5 scanner worked properly on a different clinic PC, confirming the scanner hardware itself was healthy.
* On this workstation, the scanner wand LED continuously **pulsated/rotated blue** (searching for host) while **3Shape Unite** failed to detect or pair with it.
* Secondary symptoms during troubleshooting included momentary connection drops, `ScannerNet` remaining stuck on *"Identifying..."*, and the software prompting *"Apply scanner tip"* once paired.

## Complete Troubleshooting & Root Causes Solved

### 1. USB Port & USB-C Adapter Bottleneck (Primary Hardware Fix)
* **Problem:** Due to limited native USB-A ports on the PC, the 3Shape Wireless USB Adapter was plugged into a **USB-C adapter**, preventing stable power and data communication during pairing. Additionally, the PC relies on an external USB Wi-Fi module (`Wi-Fi 2`) because its internal wireless card is inactive.
* **Solution:** Moved the **3Shape Wireless USB Adapter (`Wi-Fi 3`) directly into a native USB-A port** on the PC and moved the secondary clinic internet Wi-Fi module (`Wi-Fi 2`) onto the USB-C adapter instead.

### 2. Adapter Identification & Frequency Separation
* **Problem:** With two TP-Link USB adapters attached, `Wi-Fi 2` listed nearby Wi-Fi networks, initially making the 3Shape dongle appear misconfigured.
* **Solution:** Verified `Wi-Fi 3` is the dedicated 3Shape dongle (displays *"No Wi-Fi network found"* in Windows). Confirmed the clinic Wi-Fi module (`Wi-Fi 2`) operates on **2.4 GHz**, preventing radio interference with the scanner's **5 GHz** frequency.

### 3. Wireless Channel Interference
* **Problem:** Default 5 GHz channel (`40`) experienced local congestion/interference on this workstation.
* **Solution:** Changed the 3Shape dongle channel in **3Shape Unite > Settings > TRIOS > Scanner Management** to **Channel 44 (5220 MHz)**.

### 4. Windows Network, Permissions, Firewall & Power Checks
* **Device Manager (`devmgmt.msc`):** Checked network adapters and USB controllers; disabled **USB selective suspend** in Windows Power Options (`powercfg.cpl`) to prevent USB power drops.
* **Services (`services.msc`):** Confirmed **3Shape Wireless Service** is set to **Automatic** and **Running**.
* **Virtual Hotspot (`ScannerNet`):** Verified IPv4 properties are set to **Obtain an IP address automatically (DHCP)**.
* **Windows 11 Location Access:** Confirmed **Location services** and **Let desktop apps access your location** are enabled under **Settings > Privacy & security > Location**.
* **Windows Firewall:** Temporarily disabled Windows Defender Firewall during diagnostics to rule out traffic blocking on `ScannerNet` before re-enabling protection.

### 5. Battery Charge & Scanning Tip Seating
* **Battery Check:** Swapped in a **fully charged battery** after observing a low-battery warning in 3Shape Unite that caused premature shutdowns mid-handshake.
* **Tip Seating:** Once paired (solid blue LED), removed the closed black protection cap and clicked an active mirror scanning tip firmly onto the wand contacts over the sleeve, triggering mirror heating (**pulsing green**) and scan readiness (**solid green**).

## Final Verification & Range Benchmarks
* **Live Test Scan:** Completed a test capture in **3Shape Unite ("Scan only" workflow)** — scanner connects immediately and operates at **100% normal performance**.
* **Working Distance Test:** Tested both at close range and at a **3–4 meter distance** across the operatory with zero bandwidth drop:
  * **Signal Strength:** -38 dBm (close range) to -49 dBm (3–4m distance) *(Requirement: > -60 dBm)*
  * **Link Speed:** 866.7 MBit/s
  * **Average Latency (Ping):** 2.997 ms *(Requirement: < 10 ms)*
