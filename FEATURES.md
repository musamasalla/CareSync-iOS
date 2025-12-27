# CareSync iOS App - Feature Documentation

## Table of Contents
1. [Onboarding](#onboarding)
2. [Shift Scheduling](#shift-scheduling)
3. [Medication Management](#medication-management)
4. [Handoff Reports](#handoff-reports)
5. [Health Vitals](#health-vitals)
6. [Appointments](#appointments)
7. [Emergency Features](#emergency-features)
8. [Communication](#communication)
9. [Reports & Analytics](#reports--analytics)
10. [Premium Features](#premium-features)

---

## Onboarding

### Screen 1: Care Recipient Setup
- Name (e.g., "Mom", "Dad")
- Age
- Relationship to user
- Photo (optional)
- Primary care location (their home, your home, facility)

### Screen 2: Care Level
- Light support (check-ins, errands)
- Moderate care (meals, medication reminders)
- Heavy care (daily ADLs)
- 24/7 care
- Specific conditions (Dementia, Parkinson's, etc.)

### Screen 3: Care Circle
- Add family members with:
  - Name, relationship, phone, email
  - Roles: Primary, Backup, Medical decisions, Financial
- Invite via SMS/email

### Screen 4: Notifications
- Shift reminders
- Medication alerts
- Emergency notifications
- Daily summary

---

## Shift Scheduling

### Weekly View
- 7-day calendar grid
- 4 shift slots: Morning (6am-12pm), Afternoon (12pm-6pm), Evening (6pm-12pm), Overnight (12am-6am)
- Color-coded by caregiver
- Tap to view/edit details

### Monthly View
- Bird's-eye overview
- Coverage gaps highlighted
- Balance checker showing hours per person

### Quick Actions
- Copy week to next week
- Need backup (alerts all caregivers)
- Create recurring shifts

### Shift Details
- Start/end times
- Assigned caregiver
- Special instructions
- Location
- Status: Confirmed, Pending, Needs coverage

---

## Medication Management

### Medication List
- Name, dosage, form (pill, liquid, patch)
- Frequency & scheduled times
- Purpose
- Prescribing doctor & pharmacy
- Photo of medication
- Refill date tracking

### Medication Schedule
- Visual timeline of day
- Push notifications for due medications
- "Given" checkbox with timestamp

### Medication Log
- Automatic logging when marked given
- Caregiver name recorded
- Missed dose alerts
- PRN tracking with pain before/after

### Refill Tracking
- Days remaining calculation
- 7-day advance alerts
- Assign refill task to family member

---

## Handoff Reports

### Data Collected
- Mood rating (😊 😐 ☹️)
- Pain level (0-10 scale)
- Meals eaten (% of each meal)
- Fluid intake (glasses of water)
- Bathroom visits
- Sleep quality (overnight shifts)
- Activities completed
- Concerns or incidents
- Notes for next caregiver

### History
- Timeline of all handoff reports
- Search by date, caregiver, keyword
- Pattern detection ("Pain worse on Mondays")

---

## Health Vitals

### Tracked Metrics
- Blood Pressure (systolic/diastolic)
- Heart Rate (BPM)
- Blood Glucose (mg/dL)
- Weight (lbs)
- Temperature (°F)
- Oxygen Saturation (%)

### Features
- Line charts over time (week/month/3 months)
- Color-coded ranges (normal/concern/danger)
- Abnormal reading alerts
- Export for doctor appointments

---

## Appointments

### Appointment Details
- Date, time, duration
- Doctor name & specialty
- Location/clinic
- Appointment type (Check-up, Specialist, Lab work)
- Assigned caregiver for transport

### Preparation
- Questions to ask doctor
- Auto-add to device calendar (EventKit)
- Reminder notifications (1 week, 1 day, 1 hour before)

### Post-Visit
- Log what doctor said
- New prescriptions or changes
- Follow-up scheduling
- Share notes with care circle

### Medical Contacts
- Directory of doctors, specialists, pharmacy
- Emergency contacts
- Insurance info
- One-tap calling

---

## Emergency Features

### Emergency SOS
- Large red button
- 5-second countdown (can cancel)
- Alerts ALL care circle members
- Includes GPS location
- Message: "🚨 EMERGENCY - [Name] needs help NOW"

### Quick Calls
- One-tap 911
- One-tap primary caregiver

### Incident Reporting
- Types: Fall, Confusion, Refused meds, Behavioral issue, Pain episode
- Description (text)
- Action taken
- Photo documentation
- Follow-up needed flag

---

## Communication

### Group Chat (Premium)
- Real-time family messaging
- Reduces individual text chains
- Updates visible to all caregivers

### Announcement Board
- Pin important updates
- Visible to all members
- "Mom has PT starting Monday"
- "New door code: 1234"

---

## Reports & Analytics

### Weekly Summary
- Total care hours provided
- Hours per caregiver
- Medication compliance %
- Mood trends
- Incidents logged
- Upcoming appointments

### Monthly Report
- Comprehensive PDF export
- Vital signs charts
- Medication logs
- Appointment summaries
- Share with doctors or insurance

### Care Burden Analysis
- Visual breakdown of who's doing what
- Percentage by caregiver
- Helps with family conversations

---

## Premium Features

| Feature | Free | Premium |
|---------|------|---------|
| Care recipients | 1 | Unlimited |
| Care circle members | 3 | Unlimited |
| Calendar view | 7 days | 365 days |
| History | 30 days | Unlimited |
| Medication list | ✅ | ✅ |
| Medication alerts | ❌ | ✅ |
| Vital signs tracking | ❌ | ✅ |
| Group chat | ❌ | ✅ |
| Photo documentation | ❌ | ✅ |
| PDF reports | ❌ | ✅ |
| CloudKit sync | ❌ | ✅ |

**Pricing**: $9.99/month or $99.99/year
**Trial**: 14 days free

---

## Widget

### Small (2x2)
- Next medication with countdown

### Medium (4x2)
- Current shift + next medications

### Large (4x4)
- Full day overview with schedule

---

## Watch App

### Pages (Swipe Vertically)
1. **Medications** - List with overdue alerts, mark complete
2. **Current Shift** - Time remaining, progress bar
3. **Quick Actions** - Mark medication, send SOS
