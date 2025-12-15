# 🛡️ Travel Assist (Admin Panel) - Internal Tool

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Security](https://img.shields.io/badge/Access-Restricted-red?style=for-the-badge)

### *The Control Center for the Travel Assist Ecosystem*
**Developer:** Paul Zion D | *DMI College of Engineering (2025 Batch)*

---

## 🧐 Overview
This is the **Internal Management Dashboard** used by the platform administrators. Unlike the User and Partner apps, this application has **Strict Access Control**.

**Security Logic:**
* 🚫 **No Sign-Up:** There is no "Register" button. Random users cannot create an Admin account.
* 🔐 **Pre-Seeded Access:** Admin credentials (Email/Password) are manually provisioned directly in the Firebase Authentication Console.
* 🛡️ **Role-Based Access:** The app checks if the logged-in UID exists in a special `admins` collection before granting dashboard access.

---

## ⚙️ Key Functions

### 1. 🆔 Partner Verification System
* **Queue:** Displays a list of new Partners with status `Pending`.
* **Review:** Admin views uploaded ID proofs (Aadhar/Voter ID).
* **Action:** Buttons to `Approve` (unlocks the Partner App) or `Reject`.

### 2. 💰 Financial & Debt Management
* **Wallet Oversight:** View the current "Wallet Balance" of any Partner.
* **Debt Forgiveness:** A tool to manually reset a Partner's debt to zero.
    * *Usage:* Used when a Partner settles their platform fees via Cash/Offline Transfer.

### 3. 🎫 Subscription Approvals
* **Request Handling:** If a Partner requests a "Weekly Pass" (Offline Payment mode), the request appears here.
* **Activation:** Admin clicks to activate the pass manually.

---

## 🛠️ Tech Stack
* **Framework:** Flutter (Mobile/Web).
* **Backend:** Firebase Firestore (Admin SDK level access logic).

---
### 👨‍💻 Developer
**Paul Zion D**
*Computer Science Engineering*
*DMI College of Engineering, Chennai (2025 Batch)*

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Connect_on_LinkedIn-blue?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/paulzion/)
