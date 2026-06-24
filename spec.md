# Terms & Conditions Screen

## Problem
Signup has stub callbacks for Terms. Profile has settings with empty tiles. Need a reusable legal screen.

## Decision: Keep it simple

**File:** `lib/features/settings/terms_screen.dart`

No new architecture. Single StatelessWidget. Follows ProfileScreen header pattern.

## Screen Structure

```
Scaffold (scaffoldBackgroundColor)
  SafeArea
    Column
      _buildHeader(context)  ← back + title + spacer
      Expanded
        SingleChildScrollView (horizontal: 24)
          Column (children: section widgets)
```

Header matches ProfileScreen:
- `Icons.arrow_back` → `context.pop()`
- Title: `headlineSmall` bold
- Right side: `SizedBox(width: 48)` for balance

## Content
Static legal text. Sections (Acceptance, Use, Account, IP, Termination, Liability, Governing Law, Changes, Contact). No API calls, no URL launcher.

## Wire existing callbacks

**SignupScreen** (~line 177):
```dart
onTermsOfServiceTap: () => context.navigateTo(const TermsScreen()),
```

**ProfileScreen settings** — add tile with `Icons.description`:
```dart
ListTile(
  leading: const Icon(Icons.description),
  title: const Text('Terms & Conditions'),
  onTap: () => context.navigateTo(const TermsScreen()),
)
```

## Out of scope
- Privacy Policy screen
- API/backend fetching
- i18n
- Acceptance tracking
