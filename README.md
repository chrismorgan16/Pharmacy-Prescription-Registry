# 💊 Pharmacy Prescription Registry

A blockchain-based prescription management system built on Stacks that ensures secure, verified, and tamper-proof medical prescriptions.

## 🌟 Features

- 👩‍⚕️ **Doctor Verification**: Only verified doctors can issue prescriptions
- 👤 **Patient Registration**: Secure patient identity management
- 📋 **Prescription Issuance**: Doctors issue tamper-proof prescriptions on-chain
- 🏥 **Pharmacy Fulfillment**: Pharmacies can fill valid prescriptions
- ⏰ **Expiration Tracking**: Automatic prescription expiration management
- 🔒 **Security**: Blockchain-based immutable prescription records

## 🚀 Quick Start

### Prerequisites
- Clarinet installed
- Stacks CLI

### Installation
```bash
git clone <repository-url>
cd Pharmacy-Prescription-Registry
clarinet check
```

## 📖 Contract Functions

### 🔐 Owner Functions
```clarity
(register-doctor "Dr. John Smith" "MD123456")
(verify-doctor-by-owner 'SP1234...DOCTOR "Dr. Jane Doe" "MD789012")
```

### 👩‍⚕️ Doctor Functions
```clarity
(issue-prescription 'SP1234...PATIENT "Amoxicillin 500mg" "1 tablet" u30 u2 u7)
```

### 👤 Patient Functions  
```clarity
(register-patient "John Doe" u19900115)
(get-patient-prescriptions 'SP1234...PATIENT)
```

### 🏥 Pharmacy Functions
```clarity
(fill-prescription u1)
```

### 📊 Read-Only Functions
```clarity
(get-doctor 'SP1234...DOCTOR)
(get-patient 'SP1234...PATIENT) 
(get-prescription u1)
(is-doctor-verified 'SP1234...DOCTOR)
(is-prescription-valid u1)
(get-prescription-count)
(get-contract-info)
```

## 🔄 Workflow

1. **👑 Contract Owner** verifies doctors by calling `register-doctor` or `verify-doctor-by-owner`
2. **👤 Patients** register themselves using `register-patient`
3. **👩‍⚕️ Verified doctors** issue prescriptions with `issue-prescription`
4. **🏥 Pharmacies** fill valid prescriptions using `fill-prescription`
5. **📱 Anyone** can verify prescription validity with read-only functions

## 💡 Example Usage

### Register a Doctor
```clarity
(contract-call? .Pharmacy-Prescription-Registry register-doctor 
  "Dr. Sarah Johnson" 
  "MD456789")
```

### Issue a Prescription
```clarity
(contract-call? .Pharmacy-Prescription-Registry issue-prescription
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; patient
  "Lisinopril 10mg"                                ;; medication  
  "Once daily"                                     ;; dosage
  u30                                              ;; quantity
  u5                                               ;; refills
  u30)                                             ;; days valid
```

### Fill a Prescription
```clarity
(contract-call? .Pharmacy-Prescription-Registry fill-prescription u1)
```

## 🛡️ Security Features

- **Access Control**: Only verified doctors can issue prescriptions
- **Expiration Management**: Prescriptions automatically expire
- **Immutable Records**: All transactions recorded on blockchain
- **Duplicate Prevention**: Prevents double-filling prescriptions

## 🧪 Testing

Run the test suite:
```bash
clarinet test
```

## 📝 Error Codes

- `u100` - Not authorized
- `u101` - Doctor not verified  
- `u102` - Prescription not found
- `u103` - Prescription already filled
- `u104` - Prescription expired
- `u105` - Already registered

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📜 License

MIT License - see LICENSE file for details

---

Built with ❤️ on Stacks blockchain
