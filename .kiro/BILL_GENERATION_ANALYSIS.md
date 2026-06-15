# Bill Generation Analysis - All Visit Modes

## Executive Summary

This document analyzes how bills (reimbursements) are generated for field officers across all three visit modes: **Private**, **Public**, and **Mixed**. This analysis will inform the design of the Bill Management feature for officers.

---

## 1. Private Mode Bill Generation

### Data Captured
- **Starting Odometer**: Officer enters at visit start (e.g., 4523.12 km)
- **Ending Odometer**: Officer enters at visit end (e.g., 4524.81 km)
- **Odometer Distance**: `endOdometer - startOdometer` (e.g., 1.69 km)
- **GPS Distance**: Calculated from GPS trail (e.g., 1.71 km)
- **Variance**: `|odometerDistance - gpsDistance| / odometerDistance × 100%`
- **Duration**: Time from start to end
- **Photos**: Ending odometer photo required

### Reimbursement Calculation
```
Reimbursement = Odometer Distance × ₹50.0/km
Example: 1.69 km × ₹50.0 = ₹84.50
```

### Validation Rules
- Variance must be ≤ 15% for auto-approval
- If variance > 15%, creates exception for BI review
- Minimum visit duration: 30 seconds

### Bill Data Structure
```json
{
  "visitId": "uuid",
  "visitType": "private",
  "startOdometer": 4523.12,
  "endOdometer": 4524.81,
  "odometerDistance": 1.69,
  "gpsDistance": 1.71,
  "variance": 1.18,
  "isVarianceAcceptable": true,
  "reimbursementAmount": 84.50,
  "duration": 900,
  "status": "submitted",
  "hasExceptions": false
}
```

### What Officers Need to See
1. **Odometer Distance**: 1.69 km (basis for payment)
2. **GPS Distance**: 1.71 km (verification)
3. **Variance**: 1.18% (within tolerance)
4. **Reimbursement Amount**: ₹84.50
5. **Status**: Submitted / Pending / Approved / Paid
6. **Duration**: 15m
7. **Submission Date**: 2026-05-13

---

## 2. Public Mode Bill Generation

### Data Captured
- **GPS Distance**: Calculated from GPS trail (e.g., 3.45 km)
- **Travel Cost**: Officer enters actual cost paid (e.g., ₹150.00)
- **Receipt Photo**: Required proof of payment
- **Duration**: Time from start to end
- **No Odometer**: Not tracked in public mode

### Reimbursement Calculation
```
Reimbursement = Actual Travel Cost (100% reimbursement)
Example: ₹150.00 (as per receipt)
```

### Validation Rules
- Receipt photo is mandatory
- Travel cost must be reasonable (BI review if excessive)
- GPS distance tracked for verification only (not used for payment)

### Bill Data Structure
```json
{
  "visitId": "uuid",
  "visitType": "public",
  "gpsDistance": 3.45,
  "travelCost": 150.00,
  "reimbursementAmount": 150.00,
  "duration": 1200,
  "receiptPath": "/path/to/receipt.jpg",
  "status": "submitted",
  "hasExceptions": false
}
```

### What Officers Need to See
1. **GPS Distance**: 3.45 km (for reference)
2. **Travel Cost**: ₹150.00 (basis for payment)
3. **Reimbursement Amount**: ₹150.00 (100% of cost)
4. **Status**: Submitted / Pending / Approved / Paid
5. **Duration**: 20m
6. **Receipt**: View receipt photo
7. **Submission Date**: 2026-05-13

---

## 3. Mixed Mode Bill Generation

### Data Captured
- **Starting Odometer**: Officer enters at visit start (e.g., 4523.12 km)
- **Ending Odometer**: Officer enters at visit end (e.g., 4524.62 km)
- **Total Odometer Distance**: `endOdometer - startOdometer` (e.g., 1.50 km)
- **Total GPS Distance**: Sum of all segments (e.g., 1.99 km)
- **Private GPS Distance**: GPS distance for private segments only (e.g., 1.33 km)
- **Public GPS Distance**: GPS distance for public segments only (e.g., 0.66 km)
- **Variance**: Calculated against **private segments only**
- **Odometer History**: All mode switches with timestamps
- **Segment Breakdown**: Number of private and public segments

### Critical Logic
**IMPORTANT**: Odometer only tracks PRIVATE segments (motorbike usage). Public segments (bus/taxi) do NOT affect odometer readings.

**Example Flow**:
```
1. Start: 4523.12 km (PRIVATE)
2. Travel 1.33 km in private → Odometer: 4524.45 km
3. Switch to PUBLIC (odometer stays 4524.45 km)
4. Travel 0.66 km in public (odometer unchanged)
5. Switch back to PRIVATE (odometer still 4524.45 km)
6. Travel 0.17 km in private → End: 4524.62 km

Final:
- Total Odometer Distance: 1.50 km (4524.62 - 4523.12)
- Private GPS Distance: 1.33 km + 0.17 km = 1.50 km
- Public GPS Distance: 0.66 km
- Total GPS Distance: 1.50 km + 0.66 km = 2.16 km
- Variance: |1.50 - 1.50| / 1.50 × 100% = 0% ✓
```

### Reimbursement Calculation
```
Private Reimbursement = Private GPS Distance × ₹50.0/km
Public Reimbursement = Public GPS Distance × ₹1.0/km (or actual cost if entered)
Total Reimbursement = Private Reimbursement + Public Reimbursement

Example:
Private: 1.50 km × ₹50.0 = ₹75.00
Public: 0.66 km × ₹1.0 = ₹0.66
Total: ₹75.00 + ₹0.66 = ₹75.66
```

### Validation Rules
- Variance calculated against **private segments only**
- Variance must be ≤ 15% for auto-approval
- Odometer history must have minimum 2 entries (start and end)
- All mode switches must be recorded with GPS coordinates

### Bill Data Structure
```json
{
  "visitId": "uuid",
  "visitType": "mixed",
  "startOdometer": 4523.12,
  "endOdometer": 4524.62,
  "odometerDistance": 1.50,
  "totalGpsDistance": 2.16,
  "privateGpsDistance": 1.50,
  "publicGpsDistance": 0.66,
  "variance": 0.0,
  "isVarianceAcceptable": true,
  "privateReimbursement": 75.00,
  "publicReimbursement": 0.66,
  "reimbursementAmount": 75.66,
  "duration": 1800,
  "privateSegments": 2,
  "publicSegments": 1,
  "odometerHistory": [
    {
      "odometer": 4523.12,
      "timestamp": "2026-05-13T10:00:00Z",
      "mode": "PRIVATE",
      "eventType": "START"
    },
    {
      "odometer": 4524.45,
      "timestamp": "2026-05-13T10:15:00Z",
      "mode": "PRIVATE",
      "eventType": "SWITCH_TO_PUBLIC"
    },
    {
      "odometer": 4524.45,
      "timestamp": "2026-05-13T10:25:00Z",
      "mode": "PRIVATE",
      "eventType": "SWITCH_TO_PRIVATE"
    },
    {
      "odometer": 4524.62,
      "timestamp": "2026-05-13T10:30:00Z",
      "mode": "PRIVATE",
      "eventType": "END"
    }
  ],
  "status": "submitted",
  "hasExceptions": false
}
```

### What Officers Need to See
1. **Total Odometer Distance**: 1.50 km
2. **Total GPS Distance**: 2.16 km
3. **Private Distance**: 1.50 km (basis for private payment)
4. **Public Distance**: 0.66 km (basis for public payment)
5. **Variance**: 0% (within tolerance)
6. **Private Reimbursement**: ₹75.00
7. **Public Reimbursement**: ₹0.66
8. **Total Reimbursement**: ₹75.66
9. **Status**: Submitted / Pending / Approved / Paid
10. **Duration**: 30m
11. **Segment Breakdown**: 2 private, 1 public
12. **Odometer History**: Expandable list of all mode switches
13. **Submission Date**: 2026-05-13

---

## 4. Bill Status Lifecycle

### Status Flow
```
1. SUBMITTED → Visit submitted to BI system
2. PENDING_REVIEW → BI team reviewing (if exceptions exist)
3. APPROVED → BI team approved the bill
4. PAID → Payment processed by ERP system
5. REJECTED → BI team rejected (rare, requires resubmission)
```

**IMPORTANT**: Bill status updates (APPROVED → PAID) are managed by the **ERP system**, not the mobile app. The app fetches the current status from the backend API, which syncs with the ERP system.

### Status Update Flow
```
Mobile App → Backend API → BI System → ERP System
                ↓                           ↓
         Status: SUBMITTED          Status: APPROVED/PAID
                ↓                           ↓
         Mobile App ← Backend API ← ERP System
         (Fetches updated status)
```

### Exception Handling
- **High Variance**: Variance > 15%
- **Short Visit**: Duration < 30 seconds
- **Missing Data**: Required fields missing
- **Unusual Cost**: Public transport cost seems excessive

---

## 5. Officer Bill Management Requirements

### 5.1 Pending Bills
Officers need to see:
- All submitted visits awaiting approval
- Current status (Submitted / Pending Review)
- Expected reimbursement amount
- Submission date
- Visit type (Private / Public / Mixed)
- Quick view of key metrics (distance, cost, variance)

### 5.2 Completed Bills
Officers need to see:
- All approved and paid bills
- Payment date
- Actual reimbursement received
- Visit details
- Approval status

### 5.3 Bill History
Officers need to:
- View all bills (pending + completed)
- Filter by:
  - Date range (Last 7 days, Last 30 days, Last 90 days, Custom)
  - Status (All, Pending, Approved, Paid, Rejected)
  - Visit type (All, Private, Public, Mixed)
- Sort by:
  - Date (newest/oldest)
  - Amount (highest/lowest)
- Search by visit ID
- Export bills (PDF, CSV)

### 5.4 Bill Details View
For each bill, officers need to see:
- **Visit Information**:
  - Visit ID
  - Visit type
  - Date and time
  - Duration
- **Distance Information** (mode-specific):
  - Private: Odometer distance, GPS distance, variance
  - Public: GPS distance, travel cost
  - Mixed: All of the above + segment breakdown
- **Reimbursement Breakdown**:
  - Base amount calculation
  - Any adjustments or deductions
  - Final reimbursement amount
- **Status Information**:
  - Current status
  - Submission date
  - Approval date (if approved)
  - Payment date (if paid)
  - Reviewer notes (if any)
- **Supporting Documents**:
  - Odometer photos (private/mixed)
  - Receipt photos (public)
  - GPS trail map
- **Exception Information** (if applicable):
  - Exception type
  - Exception reason
  - BI review notes

---

## 6. Data Sources

### Current Implementation
- **Visit Model**: Contains all visit data including reimbursement amount
- **ReimbursementService**: Calculates reimbursement based on mode
- **RateConfigService**: Provides rates (₹5.0/km private, 100% public)
- **BISubmissionService**: Submits visits to BI system
- **VisitPayloadBuilder**: Constructs submission payloads

### Missing Components
1. **Bill Status Tracking**: No backend API to track bill status changes (needs ERP integration)
2. **Bill History API**: No endpoint to fetch historical bills
3. **Payment Status**: No payment tracking system (managed by ERP)
4. **BI Review Notes**: No way to view BI team comments
5. **Bill Notifications**: No alerts for status changes
6. **ERP Sync Service**: No service to sync bill status from ERP system

---

## 7. Backend API Requirements

### Required Endpoints
```
GET /api/bills/pending?officer_id={id}
  - Returns all pending bills for officer
  - Status: SUBMITTED, PENDING_REVIEW

GET /api/bills/completed?officer_id={id}&from={date}&to={date}
  - Returns completed bills with filters
  - Status: APPROVED, PAID

GET /api/bills/{bill_id}
  - Returns detailed bill information
  - Includes ERP sync status

GET /api/bills/history?officer_id={id}&status={status}&type={type}
  - Returns bill history with filters
  - Fetches latest status from ERP system

GET /api/bills/{bill_id}/status
  - Returns current status and status history
  - Syncs with ERP system for latest updates

POST /api/bills/{bill_id}/export
  - Generates PDF/CSV export of bill
```

**ERP Integration Notes**:
- Backend API must sync with ERP system to fetch latest bill status
- Status updates (APPROVED, PAID) originate from ERP
- Mobile app is read-only for bill status (cannot update status directly)

### Response Structure Example
```json
{
  "billId": "uuid",
  "visitId": "uuid",
  "officerId": "12",
  "visitType": "mixed",
  "submissionDate": "2026-05-13T10:30:00Z",
  "status": "approved",
  "statusHistory": [
    {
      "status": "submitted",
      "timestamp": "2026-05-13T10:30:00Z",
      "source": "mobile_app"
    },
    {
      "status": "approved",
      "timestamp": "2026-05-14T09:15:00Z",
      "reviewedBy": "BI Officer 1",
      "notes": "All verifications passed",
      "source": "bi_system"
    },
    {
      "status": "paid",
      "timestamp": "2026-05-15T14:30:00Z",
      "paymentReference": "PAY-2026-05-001234",
      "source": "erp_system"
    }
  ],
  "visitDetails": {
    "startTime": "2026-05-13T10:00:00Z",
    "endTime": "2026-05-13T10:30:00Z",
    "duration": 1800,
    "startOdometer": 4523.12,
    "endOdometer": 4524.62,
    "odometerDistance": 1.50,
    "totalGpsDistance": 2.16,
    "privateGpsDistance": 1.50,
    "publicGpsDistance": 0.66,
    "variance": 0.0
  },
  "reimbursement": {
    "privateAmount": 75.00,
    "publicAmount": 0.66,
    "totalAmount": 75.66,
    "adjustments": [],
    "finalAmount": 75.66
  },
  "hasExceptions": false,
  "exceptions": []
}
```

---

## 8. UI/UX Considerations

### Dashboard Integration
- Add "Bills" section to dashboard
- Show summary cards:
  - Pending Bills: Count + Total Amount
  - This Month: Total Reimbursement
  - Last Payment: Date + Amount

### Bill List View
- Card-based layout (similar to Submission History)
- Color-coded by status:
  - Yellow: Pending
  - Green: Approved
  - Blue: Paid
  - Red: Rejected
- Show key info at a glance:
  - Visit type icon
  - Date
  - Amount
  - Status badge

### Bill Detail View
- Expandable sections:
  - Visit Summary
  - Distance Breakdown (mode-specific)
  - Reimbursement Calculation
  - Status Timeline
  - Supporting Documents
  - Exception Details (if any)

### Filters and Search
- Bottom sheet modal for filters (matching Attendance History design)
- Date range presets + custom range
- Status filter chips
- Visit type filter chips

---

## 9. Next Steps

1. **Create Feature Spec**: Bill Management for Officers
2. **Design Screens**:
   - Pending Bills Screen
   - Completed Bills Screen
   - Bill History Screen
   - Bill Detail Screen
3. **Implement Backend APIs**: 
   - Bill status tracking and history
   - **ERP integration for status sync**
4. **Build UI Components**: Bill cards, filters, detail views
5. **Add Notifications**: Status change alerts (when ERP updates status)
6. **Export Functionality**: PDF generation for bills
7. **ERP Sync Service**: Background service to poll ERP for status updates

---

## Conclusion

The bill generation system is already well-structured with clear calculations for each mode. The main gap is the **officer-facing bill management interface** that allows them to:
- Track pending bills
- View completed bills
- Access bill history
- See detailed breakdowns
- Monitor payment status **(synced from ERP system)**

**Critical Integration Point**: The mobile app will be **read-only** for bill status. All status updates (APPROVED, PAID) originate from the ERP system and are fetched via the backend API. The app needs to:
1. Poll or receive push notifications for status changes
2. Display the latest status from ERP
3. Show payment reference numbers from ERP
4. Handle ERP sync delays gracefully

This analysis provides the foundation for designing and implementing the Bill Management feature with proper ERP integration.
