# Smart To-Do App - UI Documentation

## Overview
A modern, beautiful to-do application with integrated NLP capabilities for smart task categorization and prioritization. The app features a clean, intuitive interface with support for both light and dark themes.

## Color Palette

### Primary Colors
- **Primary Blue**: `#5B7FFF` - Main brand color used for primary actions and highlights
- **Primary Blue Dark**: `#4A6BE8` - Darker variant for hover states and accents

### Background Colors
- **Light Background**: `#F8F9FE` - Soft, easy-on-the-eyes background
- **Dark Background**: `#1A1D2E` - Deep, comfortable dark mode background
- **Light Surface**: `#FFFFFF` - Cards and elevated surfaces in light mode
- **Dark Surface**: `#252837` - Cards and elevated surfaces in dark mode

### Priority Colors
- **Low**: `#94A3B8` - Soft grey-blue for low priority tasks
- **Normal**: `#3B82F6` - Standard blue for normal priority
- **High**: `#F59E0B` - Warm orange for high priority tasks
- **Urgent**: `#EF4444` - Alert red for urgent tasks

### Category Colors
- **Work**: `#8B5CF6` - Purple
- **Personal**: `#10B981` - Green
- **Shopping**: `#EC4899` - Pink
- **Health**: `#06B6D4` - Cyan
- **School**: `#F59E0B` - Amber
- **Home**: `#6366F1` - Indigo
- **Other**: `#64748B` - Slate

## Screen Structure

### 1. Main Task List Screen (`TasksScreen`)

#### Features:
- **Clean Task List**: Each task displayed in a card with:
  - Checkbox for quick completion
  - Visual priority indicator (colored bar)
  - Task title and description
  - Category and priority chips with icons
  - Due date with smart formatting (Today, Overdue, specific date)
  
- **Filter & Sort System**:
  - Filter by: All Tasks, Today, This Week, By Category
  - Sort by: Due Date, Priority, Recently Added
  - Visual filter chip showing active filter
  - Task count display

- **Swipe Gestures**:
  - Swipe left: Edit or Delete
  - Swipe right: Complete task
  - Smooth animations with colored action backgrounds

- **Empty State**:
  - Large icon illustration
  - Friendly message: "No tasks yet"
  - Clear call-to-action

- **Floating Action Button**:
  - Extended FAB with "Add Task" label
  - Positioned for easy thumb access

### 2. Add/Edit Task Screen (`AddEditTaskScreen`)

#### Features:
- **Smart Input Fields**:
  - Task title (required)
  - Description (optional, multi-line)
  - Real-time NLP analysis as user types

- **Smart Suggestion Bar** (NLP Integration):
  - Appears automatically when text is entered
  - Shows AI-predicted category and priority
  - Beautiful gradient background with sparkle icon
  - Individual chips for each suggestion (tappable)
  - "Apply All" button to accept all suggestions at once
  - Color-coded based on predicted values

- **Category Selection**:
  - Wrap layout with icon-labeled chips
  - Each category has unique color and icon
  - Visual feedback on selection
  - Smooth animations

- **Priority Selection**:
  - 4-column grid layout
  - Icon and label for each priority level
  - Color-coded borders and backgrounds
  - Clear visual hierarchy

- **Date & Time Pickers**:
  - Side-by-side date and time cards
  - Material Design pickers
  - Clear button to remove date/time
  - Blue accent color matching theme

### 3. Completed Tasks Screen (`CompletedScreen`)

#### Features:
- **Completed Task Display**:
  - Strikethrough text styling
  - Muted colors (grey tones)
  - Check icon indicator
  - "Completed X days ago" timestamp
  - Reduced opacity for visual hierarchy

- **Actions**:
  - Swipe left: Delete permanently
  - Swipe right: Undo completion
  - "Clear All" button in app bar
  - Confirmation dialog for bulk delete

- **Empty State**:
  - Check circle outline icon
  - "No completed tasks" message

### 4. Settings Screen (`SettingsScreen`)

#### Features:
- **Theme Selection**:
  - Light Mode
  - Dark Mode
  - System Default
  - Visual icons for each option
  - Checkmark on selected theme
  - Persists across app restarts

- **Information Sections**:
  - App version
  - NLP technology info
  - Category reference guide
  - Priority level reference

- **Visual Design**:
  - Grouped settings in cards
  - Icons for each setting
  - Clear section headers
  - Consistent spacing

### 5. Bottom Navigation

#### Features:
- **Three Tabs**:
  - Tasks (main list)
  - Completed (finished tasks)
  - Settings (preferences)

- **Visual Design**:
  - Outline icons when inactive
  - Filled icons when active
  - Blue indicator background
  - Smooth transitions
  - Elevated with subtle shadow

## UI Components

### Task Item Card
- **Layout**: Horizontal with checkbox, priority bar, and content
- **Border**: Subtle 1px border
- **Border Radius**: 16px for modern, friendly look
- **Shadow**: Soft shadow for depth
- **Padding**: 16px for comfortable spacing
- **Hover/Press**: Slight scale animation

### Smart Suggestion Bar
- **Background**: Gradient from primary blue to lighter blue
- **Border**: Blue accent border
- **Icon**: Sparkle/auto-awesome icon
- **Chips**: White background with colored accents
- **Animation**: Fade in when suggestions appear

### Filter Bottom Sheet
- **Handle Bar**: Grey bar at top for drag gesture
- **Sections**: Clear headers with uppercase labels
- **Options**: Full-width buttons with icons
- **Category Chips**: Horizontal wrap layout
- **Border Radius**: 24px top corners

### Chips
- **Category Chips**: Icon + label, colored background
- **Priority Chips**: Icon + label, colored border
- **Filter Chips**: Removable with X button
- **Border Radius**: 20px for pill shape
- **Padding**: 8-12px horizontal, 4-8px vertical

## Typography

### Headings
- **Display Large**: 32px, Bold - Screen titles
- **Display Medium**: 28px, Bold - Section headers
- **Display Small**: 24px, Bold - Card headers
- **Headline Medium**: 20px, Semi-bold - Subsections

### Body Text
- **Title Large**: 18px, Semi-bold - Task titles
- **Title Medium**: 16px, Medium - Card titles
- **Body Large**: 16px, Regular - Main content
- **Body Medium**: 14px, Regular - Secondary info
- **Body Small**: 12px, Regular - Metadata, labels

## Interactions & Animations

### Gestures
- **Tap**: Open task details, toggle selections
- **Long Press**: Show context menu (alternative to swipe)
- **Swipe**: Quick actions (complete, delete, edit)
- **Pull to Refresh**: Reload task list

### Animations
- **Page Transitions**: Slide from right
- **Card Appearance**: Fade in with slight scale
- **Checkbox**: Checkmark animation with bounce
- **Swipe Actions**: Reveal with spring animation
- **Bottom Sheet**: Slide up from bottom
- **Snackbar**: Slide up from bottom with fade

### Feedback
- **Haptic**: On task completion, deletion
- **Visual**: Color change on press
- **Snackbar**: Confirmation messages with undo option
- **Loading**: Circular progress indicator

## Accessibility Features

### Touch Targets
- Minimum 48x48dp for all interactive elements
- Adequate spacing between tappable items
- Large FAB for easy access

### Visual Hierarchy
- Clear contrast ratios (WCAG AA compliant)
- Color + icon + text for all information
- Not relying solely on color for meaning

### Dark Mode
- Reduced eye strain in low light
- Proper contrast maintained
- Smooth theme transitions

## Responsive Design

### Layout
- Adapts to different screen sizes
- Single column on mobile
- Proper padding and margins
- Scrollable content areas

### Typography
- Scales appropriately
- Readable at all sizes
- Proper line heights

## Best Practices Implemented

1. **Material Design 3**: Latest design system
2. **Consistent Spacing**: 8px grid system
3. **Color Consistency**: Semantic color usage
4. **Icon Usage**: Meaningful, recognizable icons
5. **Empty States**: Helpful guidance for users
6. **Error Prevention**: Confirmation dialogs
7. **Undo Actions**: Snackbars with undo option
8. **Loading States**: Progress indicators
9. **Smooth Animations**: 200-300ms transitions
10. **Thumb-Friendly**: Bottom navigation and FAB placement

## NLP Integration UI

### Smart Suggestions Display
- **Trigger**: Automatic on text input
- **Appearance**: Smooth fade-in animation
- **Position**: Between input and form fields
- **Dismissal**: Automatic when applied or cleared

### Confidence Visualization
- **High Confidence**: Solid colors, "Apply All" button
- **Medium Confidence**: Slightly muted colors
- **Low Confidence**: Not shown (threshold-based)

### User Control
- **Accept All**: Single button to apply all suggestions
- **Individual Edit**: Tap chip to modify specific suggestion
- **Ignore**: Continue with manual selection
- **Override**: User selection always takes precedence

## Future Enhancements

1. **Animations**: More micro-interactions
2. **Illustrations**: Custom empty state illustrations
3. **Haptic Feedback**: Enhanced tactile responses
4. **Widgets**: Home screen widgets
5. **Notifications**: Rich notification design
6. **Onboarding**: Tutorial screens for first-time users
7. **Search**: Visual search interface
8. **Statistics**: Charts and graphs for task analytics

