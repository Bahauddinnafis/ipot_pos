# IPOT POS - Customer QR Ordering Mobile App

A Flutter mobile application implementing a complete customer QR ordering flow. Users scan a table QR code, browse the menu, customize items, add to cart, submit orders, and track status in real time.

## Features

- QR Code Scanner: Scan ipot://table/{tableId} format QR codes
- Menu Browser: Browse menu categories with search and filtering
- Cart Management: Add/remove items, manage quantities, apply customizations with price modifiers
- Order Submission: Submit orders with customer notes
- Order Tracking: Poll order status with real-time updates (pending → confirmed → preparing → ready → served)
- Error Handling: Graceful handling of invalid QR codes, unknown tables, and edge cases
- Type-Safe: Full Dart type safety with clean architecture

## Project Structure

The project follows a clean architecture pattern with feature-based organization:

```
lib/
├── core/
│   ├── di/
│   │   └── app_providers.dart          # Provider setup and DI configuration
│   ├── theme/
│   │   └── app_theme.dart              # Centralized theme configuration
│   └── widgets/
│       └── error_dialog.dart           # Reusable error dialog helper
│
└── features/
    └── customer_ordering/
        ├── domain/
        │   ├── entities/
        │   │   ├── menu_entities.dart
        │   │   ├── cart_entities.dart
        │   │   └── order_entities.dart
        │   └── repositories/
        │       └── customer_ordering_repository.dart  # Abstract interface
        │
        ├── data/
        │   └── repositories/
        │       └── mock_customer_ordering_repository.dart  # Mock implementation
        │
        └── presentation/
            ├── cubits/
            │   ├── menu_cubit.dart      # Menu state management
            │   ├── cart_cubit.dart      # Cart state management
            │   └── order_cubit.dart     # Order state management
            └── pages/
                ├── scanner_page.dart    # QR scanner and manual input
                ├── menu_page.dart       # Menu browser with cart
                └── order_confirmation_page.dart  # Order tracking

test/
├── qr_parser_test.dart      # QR format validation tests
├── cart_cubit_test.dart     # Cart calculation tests
└── mock_repository_test.dart # Repository and order status tests
```

## Architecture Decisions

1. Clean Architecture: Separation of domain (entities, repositories), data (implementations), and presentation (UI, state management) layers for maintainability and testability.

2. Feature-Based Organization: Each feature (customer_ordering) is self-contained with its own domain, data, and presentation logic, making the codebase scalable.

3. Cubit State Management: Using flutter_bloc's Cubit for lightweight, predictable state management of menu, cart, and order flows.

4. Provider for Dependency Injection: Provider is used to manage singleton instances (repository) and pass them to Cubits, keeping the code decoupled.

5. Mock Repository: Simulates API behavior with realistic delays and state transitions, allowing offline development and testing without a live backend.

6. Reusable Error Dialog: Custom error dialog utility (error_dialog.dart) centralizes error presentation logic, making it easy to extend to other features.

## Setup Instructions

Prerequisites:

- Flutter 3.0 or higher (https://flutter.dev/docs/get-started/install)
- Android SDK (API 23+) or iOS deployment target (11+)
- A device or emulator for testing

Installation:

1. Clone the repository:
   git clone <repository-url>
   cd ipot_pos

2. Install dependencies:
   flutter pub get

3. Run the app:
   flutter run

For release build (APK):
flutter build apk --release

Output will be at: build/app/outputs/flutter-apk/app-release.apk

## Running Tests

All tests:
flutter test

Verbose test output:
flutter test -r expanded

Individual test files:
flutter test test/qr_parser_test.dart
flutter test test/cart_cubit_test.dart
flutter test test/mock_repository_test.dart

## Test Coverage

The project includes 6 test cases covering:

1. QR Parser Tests (test/qr_parser_test.dart):
   - Valid QR format parsing: ipot://table/{tableId} extracts correct table ID
   - Invalid QR rejection: Non-ipot scheme or invalid path returns null

2. Cart Calculation Tests (test/cart_cubit_test.dart):
   - Price modifier accuracy: Item price + customization price calculated correctly
   - Item merging: Adding identical items with same customizations merges into single cart item

3. Repository Tests (test/mock_repository_test.dart):
   - Menu fetch: Repository returns valid menu data for known tables
   - Order status progression: Order status transitions through correct states (pending → confirmed → preparing → ready → served)

## Usage Walkthrough

1. Scanner Page:
   - App starts at scanner page
   - Option to scan QR code with camera or manually enter ipot://table/T001
   - Invalid QR format shows error message
   - Unknown tables show dialog with "Enter manually" action to retry

2. Menu Page:
   - Displays restaurant name and table ID
   - Browse menu by category (Appetizers, Main Course, Drinks)
   - Search items by name or description
   - Each item shows name, description, price, and customization options

3. Customization Sheet:
   - Modal sheet to customize items before adding to cart
   - Select customizations (e.g., size, spice level, add-ons)
   - Quantity controls
   - Shows price modifier for each option

4. Cart Sheet:
   - View all items with quantities and customizations
   - Adjust quantities or remove items
   - Add customer note (e.g., "No MSG please")
   - Submit order button shows subtotal

5. Order Confirmation:
   - Displays order ID and receipt
   - Shows real-time status updates (polls every 2 seconds)
   - Tracks estimated preparation time
   - Order transitions: pending → confirmed → preparing → ready → served

## State Management Flow

Menu State:
MenuCubit.loadMenu(tableId) -> Repository.fetchMenu() -> Emits MenuData or error

Cart State:
CartCubit.addItem/increase/decrease/remove -> Updates cart items and subtotal

Order State:
OrderCubit.submitOrder() -> Repository.submitOrder() -> Emits receipt
OrderCubit.startPolling() -> Repository.fetchOrderStatus() -> Updates status periodically

## Mock Data

The app uses a mock repository that simulates real API behavior:

Supported Tables: T001, T002

- T001: Sushi Zen restaurant
- T002: Kopi Senja restaurant

Unknown tables (e.g., T003) will show "Table not found" error.

Menu includes:

- Edamame with seasoning customizations
- Salmon Sashimi with size customizations
- Green Tea (no customizations)
- Chicken Ramen with spice level and add-ons

Order Status Simulation:

- Each order progresses through states based on elapsed time (4s per state)
- Estimated time decreases as order progresses
- Final state is "served" after ~20 seconds

## Dependencies

Core Dependencies:

- flutter_bloc: State management
- provider: Dependency injection
- mobile_scanner: QR code scanning

Development Dependencies:

- flutter_test: Unit and widget testing

## Platform Support

Tested on:

- Android 7.0+ (API 23+)
- iOS 11.0+
- Web (limited mobile_scanner support)

Minimum SDK: Android API 23 (required by mobile_scanner dependency)

## Performance Notes

Optimizations implemented:

- ListView with separated items for efficient scrolling
- NeverScrollableScrollPhysics for nested lists to prevent double-scroll
- ConstrainedBox with maxHeight on modals to prevent excessive layout
- Cubit state emission only on actual changes to prevent unnecessary rebuilds
- Debounce on QR scanner detection (1-second delay between scans)

## Error Handling

The app gracefully handles:

- Invalid QR Format: Shows snackbar, remains on scanner
- Unknown Table: Shows modal dialog with "Enter manually" option
- Network Errors: Caught and displayed as error messages
- Loading States: UI shows loading spinner while fetching menu

## Code Quality

- No compiler errors (flutter analyze)
- All tests passing (flutter test)
- Type-safe Dart implementation
- Meaningful variable and function names
- Separation of concerns across layers
- Reusable components (error_dialog, theme)

## Submission Checklist

- Repository: GitHub repository with clean commit history
- Build: APK built and tested (flutter build apk --release)
- Tests: All 6 tests passing (flutter test)
- Code Quality: flutter analyze clean
- Documentation: This README with setup and architecture explanation
- Git History: Meaningful commit messages documenting feature development

## Future Enhancements

Potential improvements for production:

- Real API Integration: Replace mock repository with actual HTTP client
- Offline Support: Cache menu and queue orders when offline
- WebSocket: Real-time order updates instead of polling
- Localization: Multi-language support (English, Indonesian)
- Accessibility: Screen reader support, dynamic font sizing
- Analytics: Order tracking and user behavior analytics
- Push Notifications: Notify user when order is ready
- Payment Integration: Handle payment processing