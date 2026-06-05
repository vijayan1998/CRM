# Lead Project — Technical Documentation

## 1. Project Overview

**App Name:** Lead Project  
**Platform:** Flutter (iOS, Android, Web, macOS, Windows, Linux)  
**Flutter SDK:** ^3.11.5  
**Theme:** Material Design 3 — seed colour `Colors.deepPurple`

A lead management application that allows an admin to manage leads, assign them to users, track activity with time logging, and monitor progress through a Tracking screen.

---

## 2. Project Structure

```
lib/
├── main.dart                        # App entry point
├── data/
│   ├── leads_data.dart              # Models, sample data, helper functions
│   └── tracking_store.dart          # In-memory state store for tracking records
└── screens/
    ├── login_screen.dart            # Login form (entry screen)
    ├── main_screen.dart             # Bottom navigation container
    ├── home_screen.dart             # TabBar host (Admin + User List)
    ├── lead_detail_screen.dart      # Add / edit a lead
    ├── user_detail_screen.dart      # User detail form with time tracking
    ├── tracking_screen.dart         # List of saved tracking records
    ├── profile_screen.dart          # Profile placeholder
    └── tabs/
        ├── admin_tab.dart           # Leads list with search and filter
        └── user_list_tab.dart       # Assigned users list
```

---

## 3. Navigation Flow

```
LoginScreen
    └── (sign in) ──► MainScreen  [BottomNavigationBar]
                          ├── [0] Home ──► HomeScreen
                          │                  ├── AdminTab
                          │                  │     ├── (tap lead) ──► LeadDetailScreen
                          │                  │     └── (FAB)       ──► LeadDetailScreen (new)
                          │                  └── UserListTab
                          │                        └── (tap user card) ──► UserDetailsScreen
                          │                                                    └── (save) ──► TrackingStore
                          ├── [1] Tracking ──► TrackingScreen (reads TrackingStore)
                          └── [2] Profile  ──► ProfileScreen (placeholder)
```

---

## 4. Data Layer

### 4.1 `lib/data/leads_data.dart`

**Models**

| Class | Fields |
|---|---|
| `Lead` | `name`, `company`, `email`, `phone`, `status (LeadStatus)`, `assignedTo` |
| `AppUser` | `firstName`, `fullName`, `email`, `role`, `isActive` |

**Enum**

| `LeadStatus` | Label | Colour |
|---|---|---|
| `new_` | New | Blue |
| `contacted` | Contacted | Orange |
| `qualified` | Qualified | Purple |
| `closed` | Closed | Green |
| `lost` | Lost | Red |

**Sample Data**
- `sampleLeads` — 8 leads assigned across Alice, Bob, Carol, David
- `sampleUsers` — 5 users (Alice, Bob, Carol, David, Eva)

**Helper Functions**

| Function | Returns |
|---|---|
| `assignedUsers()` | Users who have ≥1 lead assigned |
| `leadsForUser(firstName)` | All leads assigned to a specific user |

---

### 4.2 `lib/data/tracking_store.dart`

**`TrackingRecord`** — immutable data object

| Field | Type |
|---|---|
| `date` | String (DD/MM/YYYY) |
| `leadName` | String |
| `name` | String |
| `description` | String |
| `priority` | String (High / Medium / Low) |
| `status` | String (Not Started / In Progress / On Hold / Completed) |
| `startTime` | String (HH:MM) |
| `endTime` | String (HH:MM) |
| `totalHours` | String (e.g. `2h 30m`) |
| `savedAt` | DateTime |

**`TrackingStore`** — singleton, reactive in-memory store

| Member | Description |
|---|---|
| `instance` | Singleton accessor |
| `records` | `ValueNotifier<List<TrackingRecord>>` — UI auto-updates via `ValueListenableBuilder` |
| `add(record)` | Prepends a new record |
| `remove(index)` | Removes a record by index |

---

## 5. Screens

### 5.1 `LoginScreen`
- Email + password form with validation
- Password show/hide toggle
- "Forgot password?" link (placeholder)
- Loading spinner on submit
- On success → `pushReplacement` to `MainScreen`

---

### 5.2 `MainScreen`
- Hosts a `BottomNavigationBar` with 3 tabs
- Uses `IndexedStack` to preserve tab state

| Index | Label | Screen |
|---|---|---|
| 0 | Home | `HomeScreen` |
| 1 | Tracking | `TrackingScreen` |
| 2 | Profile | `ProfileScreen` |

---

### 5.3 `HomeScreen`
- `DefaultTabController` with 2 tabs
- AppBar with `TabBar`

| Tab | Screen |
|---|---|
| Admin | `AdminTab` |
| User List | `UserListTab` |

---

### 5.4 `AdminTab`
- Searchable + filterable leads list (search by name, company, email)
- Status filter chips: All / New / Contacted / Qualified / Closed / Lost
- Each lead shown as a `Card` with shadow, status badge, assigned-to label
- **Selected state**: row highlights with status colour, avatar swaps to click icon (`ads_click`)
- **FAB** (`FloatingActionButton.extended`) — "Add Lead" → navigates to `LeadDetailScreen` with empty fields
- Tap a lead → navigates to `LeadDetailScreen` pre-filled with lead data

---

### 5.5 `LeadDetailScreen`
Accepts: `leadName (String)`, `initialAssignedTo (String?)`

**Form fields:**

| Field | Type |
|---|---|
| Lead Name | `TextFormField` |
| Assign Users | Multi-select `FilterChip` grid (Alice, Bob, Carol, David, Eva) |
| Start Date | Tap-to-pick `_DateField` |
| End Date | Tap-to-pick `_DateField` (must be after start) |

- Duration badge auto-calculates days between start and end date
- Save validates all fields

---

### 5.6 `UserListTab`
- Shows only users returned by `assignedUsers()` (users with ≥1 lead)
- Searchable by name, email, role
- Each user shown as a `Card` with:
  - Avatar, full name, email, role, active/inactive badge
  - Lead count + lead chips (colour-coded by status)
- Tap card → navigates to `UserDetailsScreen` passing `leadsForUser(user.firstName)`

---

### 5.7 `UserDetailsScreen`
Accepts: `leads (List<Lead>)`

**Form fields (all validated on Save):**

| # | Field | Type | Notes |
|---|---|---|---|
| 1 | Date | Read-only `TextFormField` | Opens `showDatePicker` |
| 2 | Lead | `DropdownButtonFormField<Lead>` | Items from `widget.leads` |
| 3 | Description | `TextFormField` (4 lines) | Required |
| 4 | Priority | `DropdownButtonFormField<String>` | High / Medium / Low |
| 5 | Status | `DropdownButtonFormField<String>` | Not Started / In Progress / On Hold / Completed |
| 6 | Start Time | Read-only `TextFormField` | Opens `showTimePicker` |
| 7 | End Time | Read-only `TextFormField` | Opens `showTimePicker`, must be after start |
| 8 | Total Hours | Read-only `TextFormField` | Auto-calculated (`end − start`) |

- Save → creates `TrackingRecord` → pushes to `TrackingStore.instance` → pops back

---

### 5.8 `TrackingScreen`
- Listens to `TrackingStore.instance.records` via `ValueListenableBuilder`
- Empty state shown when no records exist
- Each record displayed as a `Card` showing:
  - Name, priority badge, status badge with icon
  - Lead name, date
  - Description (max 2 lines)
  - Time range (`startTime → endTime`) and total hours
  - Delete icon (removes record from store)

---

### 5.9 `ProfileScreen`
Placeholder screen — "Coming soon".

---

## 6. Key Widgets & Patterns

| Pattern | Where used |
|---|---|
| `IndexedStack` | `MainScreen` — preserves tab state |
| `ValueNotifier` + `ValueListenableBuilder` | `TrackingStore` → `TrackingScreen` reactive updates |
| `AnimatedContainer` | `_LeadTile` selection highlight |
| `AnimatedSize` | `UserDetailsScreen` lead detail card expand/collapse |
| `DefaultTabController` | `HomeScreen` tab management |
| `pushReplacement` | Login → MainScreen (no back navigation to login) |
| Singleton store | `TrackingStore.instance` |

---

## 7. Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter` | SDK | UI framework |
| `cupertino_icons` | ^1.0.8 | iOS-style icons |
| `flutter_lints` | ^6.0.0 | Lint rules |

> No third-party state management or persistence packages. State is managed via `ValueNotifier` and `setState`. Data is in-memory (resets on app restart).

---

## 8. Known Limitations & Next Steps

| Item | Note |
|---|---|
| Authentication | Login is mocked (`Future.delayed`). Needs real auth (Firebase / REST API). |
| Persistence | `TrackingStore` is in-memory. Add `shared_preferences` or `hive` for persistence. |
| Lead CRUD | `LeadDetailScreen` saves are not wired to `sampleLeads`. Needs a mutable data source. |
| Profile screen | Placeholder only. |
| Real user data | `sampleLeads` / `sampleUsers` are static constants. Replace with API calls. |
