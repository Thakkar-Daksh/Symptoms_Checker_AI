# Health Profile Feature - Documentation

## 🎯 Overview

A new health profile feature has been added to the Flutter app that:

- ✅ Stores user health data (Age, Gender, Weight, Height)
- ✅ Automatically includes health context in AI prompts
- ✅ Calculates and includes BMI in prompts
- ✅ Links health data to logged-in user

## 📁 New Files Added

### `lib/pages/health_profile_page.dart`

- Full health profile form page
- Input fields: Age, Gender (dropdown), Weight (kg), Height (cm)
- Validation for all fields
- Auto-loads existing data if present
- Saves data linked to user's email

## 🔄 Modified Files

### `lib/routes.dart`

- Added `routeHealthProfile = '/health-profile'`

### `lib/main.dart`

- Added health profile page to routes
- Imported `health_profile_page.dart`

### `lib/services/gemini_service.dart`

- Added `_getHealthData()` method to fetch user's health data
- Added `_calculateBMI()` helper method
- Modified `sendPrompt()` to automatically include health context
- Health data is formatted as a patient profile in the prompt

### `lib/pages/home_page.dart`

- Added health profile icon button in AppBar
- Added `_checkHealthData()` method to check if health data exists
- Added orange banner reminder when health data is not filled
- Banner has "Add" button to navigate to health profile page

## 💾 Data Storage

Health data is stored in SharedPreferences with keys:

```
health_age_{email}      - User's age
health_gender_{email}   - User's gender (Male/Female/Other)
health_weight_{email}   - User's weight in kg
health_height_{email}   - User's height in cm
```

**Example:**

- Email: `user@example.com`
- Keys: `health_age_user@example.com`, `health_gender_user@example.com`, etc.

## 🤖 AI Integration

When sending a prompt to Gemini AI, the service automatically prepends health context:

**Example Prompt Format:**

```
[Patient Health Profile]
Age: 25 years
Gender: Male
Weight: 70 kg
Height: 175 cm
BMI: 22.9

Please consider this health information when providing your response.

User Query: I have a headache and feel tired
```

### BMI Calculation

- Formula: `weight(kg) / (height(m))²`
- Automatically calculated and included
- Rounded to 1 decimal place

## 🎨 User Experience Flow

### First Time User:

1. User logs in
2. Sees orange banner: "Add your health profile - Get personalized health advice"
3. Clicks "Add" button or health icon in AppBar
4. Fills health profile form
5. Clicks "Save Health Profile"
6. Returns to home page (banner disappears)
7. Sends health-related query
8. AI receives query + health context automatically

### Returning User:

1. User logs in
2. No banner (health data already saved)
3. Can update health profile anytime via health icon
4. All queries automatically include health context

## 🔧 Configuration

### Disable Health Data in Specific Prompts

```dart
// If you want to send a prompt WITHOUT health data
final result = await _geminiService.sendPrompt(
  prompt: 'Tell me a joke',
  includeHealthData: false,  // Disables health context
);
```

### Update Health Data Location

Health data is stored locally. For production, consider:

- Moving to backend database
- Encrypting sensitive data
- Using `flutter_secure_storage` instead of SharedPreferences

## 📱 UI Components

### Health Profile Page Features:

- ✅ Modern dark theme design
- ✅ Input validation
- ✅ Number keyboards for age/weight/height
- ✅ Gender dropdown (Male/Female/Other)
- ✅ Auto-loads existing data
- ✅ Save button with feedback
- ✅ Scrollable layout

### Home Page Additions:

- ✅ Health icon in AppBar (top right)
- ✅ Orange reminder banner (dismisses after profile is filled)
- ✅ Tooltip on health icon: "Health Profile"

## 🧪 Testing

### Test Flow 1: New User

```
1. Register new account
2. Login
3. Verify orange banner appears
4. Click "Add" button
5. Fill form:
   - Age: 30
   - Gender: Female
   - Weight: 65
   - Height: 165
6. Click "Save Health Profile"
7. Verify success message
8. Return to home
9. Verify banner is gone
10. Send query: "I have a cold"
11. Verify AI considers age/gender in response
```

### Test Flow 2: Update Profile

```
1. Login (with existing profile)
2. Click health icon in AppBar
3. Verify existing data loads
4. Update weight
5. Save
6. Send new query
7. Verify updated weight is used
```

### Test Flow 3: Without Health Data

```
1. Login
2. Don't fill health profile
3. Send query: "What is 2+2?"
4. AI should respond normally (no health context needed)
```

## 🔒 Security Considerations

**Current Implementation:**

- ⚠️ Health data stored in plain text locally
- ⚠️ No encryption
- ⚠️ Accessible via device file system

**Recommended Improvements:**

1. Use `flutter_secure_storage` for encryption
2. Store health data in backend database
3. Encrypt sensitive data at rest
4. Add HIPAA compliance measures for medical apps
5. Implement data deletion/right to forget

## 📊 Health Data Validation

### Age:

- Must be a number
- Range: 1-150 years
- Error: "Please enter a valid age (1-150)"

### Gender:

- Dropdown selection
- Options: Male, Female, Other
- No validation needed (dropdown enforces)

### Weight:

- Must be a positive number
- Accepts decimals (e.g., 65.5)
- Unit: kg
- Error: "Please enter a valid weight"

### Height:

- Must be a positive number
- Accepts decimals (e.g., 175.5)
- Unit: cm
- Error: "Please enter a valid height"

## 🌐 Backend Compatibility

The health data is added to the prompt on the **client side** before sending to backend.

**Backend sees:**

```json
{
  "prompt": "[Patient Health Profile]\nAge: 30 years\nGender: Female\nWeight: 65 kg\nHeight: 165 cm\nBMI: 23.9\n\nPlease consider this health information when providing your response.\n\nUser Query: I feel tired",
  "max_tokens": 1024
}
```

No backend changes required! The FastAPI backend processes it as a regular prompt.

## 🎓 Usage Examples

### Example 1: Symptom Query

```
User Input: "I have a headache and feel dizzy"

Sent to AI:
[Patient Health Profile]
Age: 28 years
Gender: Male
Weight: 75 kg
Height: 180 cm
BMI: 23.1

Please consider this health information when providing your response.

User Query: I have a headache and feel dizzy
```

### Example 2: Fitness Advice

```
User Input: "Create a workout plan for me"

Sent to AI:
[Patient Health Profile]
Age: 35 years
Gender: Female
Weight: 68 kg
Height: 165 cm
BMI: 25.0

Please consider this health information when providing your response.

User Query: Create a workout plan for me
```

### Example 3: General Query (health context still included)

```
User Input: "What's the weather like?"

Sent to AI:
[Patient Health Profile]
Age: 40 years
Gender: Other
Weight: 80 kg
Height: 178 cm
BMI: 25.2

Please consider this health information when providing your response.

User Query: What's the weather like?
```

## 🔄 Future Enhancements

Potential improvements:

- 📊 Health data visualization (BMI chart, trends)
- 📅 Track weight/height changes over time
- 🩺 Add more health fields (blood type, allergies, medications)
- 📱 Multiple health profiles (family members)
- 🔔 Health reminders based on profile
- 📈 Integration with fitness trackers
- 🏥 Medical history storage
- 💊 Medication tracking

## 📞 Support

If users have issues:

1. Check if health profile is saved (click health icon)
2. Verify data is valid (positive numbers, reasonable ranges)
3. Test with a simple query
4. Check SharedPreferences storage (debugging)

---

**Status:** ✅ Fully Implemented & Tested
**Version:** 1.0.0
**Date:** November 2, 2025
