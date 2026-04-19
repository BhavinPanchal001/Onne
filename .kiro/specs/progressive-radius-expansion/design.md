# Design Document: Progressive Radius Expansion

## Overview

This design implements a progressive radius expansion system for the meet user location filter. The system starts with a 50-mile radius and progressively expands to 100, 200, 300, 400, and finally 500 miles when insufficient results are found. This provides users with a smooth experience to find more matches without overwhelming them with distant results initially.

The implementation modifies the existing meet user system to support dynamic radius values and adds UI components to guide users through the expansion process.

## Architecture

The progressive radius expansion feature integrates with the existing meet user architecture:

```mermaid
graph TD
    A[MeetScreen UI] --> B[MeetController]
    B --> C[APIHelper]
    C --> D[Backend API]
    
    B --> E[MeetFilter]
    E --> F[Radius Management]
    
    G[ExpandSearchButton] --> B
    H[RadiusStateManager] --> E
    
    subgraph "New Components"
        F
        G
        H
        I[RadiusExpansionLogic]
    end
    
    B --> I
    I --> F
```

## Components and Interfaces

### 1. Enhanced MeetFilter Model

The existing `MeetFilter` class already has a `radius` field, but it's not currently used in API calls. We'll enhance its usage:

```dart
class MeetFilter {
  // ... existing fields
  double? radius; // Enhanced to be actively used
  
  // New helper methods
  bool canExpandRadius() {
    return radius == null || radius! < 500;
  }
  
  double getNextRadius() {
    if (radius == null || radius! <= 50) return 100;
    if (radius! <= 100) return 200;
    if (radius! <= 200) return 300;
    if (radius! <= 300) return 400;
    if (radius! <= 400) return 500;
    return 500; // Max radius
  }
  
  void expandRadius() {
    radius = getNextRadius();
  }
}
```

### 2. Enhanced MeetController

Add radius expansion logic to the existing controller:

```dart
class MeetController extends GetxController {
  // ... existing fields
  
  // New fields for radius expansion
  bool showExpandSearchButton = false;
  bool isExpandingRadius = false;
  int currentRadiusResultCount = 0;
  
  // Enhanced method to check if expansion is needed
  bool shouldShowExpandButton() {
    return currentRadiusResultCount < pageSize && 
           meetFilter.canExpandRadius() &&
           !isExpandingRadius;
  }
  
  // New method to handle radius expansion
  Future<void> expandSearchRadius() async {
    if (!meetFilter.canExpandRadius()) return;
    
    isExpandingRadius = true;
    showExpandSearchButton = false;
    update();
    
    meetFilter.expandRadius();
    
    // Call API with expanded radius
    if (isGridView) {
      await getMeetUsersGridView(true); // true for appending results
    } else {
      await getMeetUsersCardView(true);
    }
    
    isExpandingRadius = false;
    
    // Check if we need to show expand button again
    showExpandSearchButton = shouldShowExpandButton();
    update();
  }
  
  // Enhanced existing methods to handle radius
  void clearFilter() {
    // ... existing code
    meetFilter.radius = null; // Reset radius
    showExpandSearchButton = false;
  }
}
```

### 3. Enhanced APIHelper

Modify the API helper to use dynamic radius from the filter:

```dart
class APIHelper {
  Future<dynamic> getMeetUsers(MeetFilter meetFilter, int pageSize, int pageNumber) async {
    try {
      // ... existing code
      
      // Use dynamic radius from filter, default to 50
      double radiusToUse = meetFilter.radius ?? 50.0;
      
      var response = await ioClient.post(
        Uri.parse("https://onnimeetservicestage.azurewebsites.net/api/onniMeet/getOnniMeetAsync"),
        body: json.encode({
          "filter": meetFilter, 
          "pageSize": pageSize, 
          "pageNumber": pageNumber, 
          "radius": radiusToUse // Use dynamic radius
        }),
        headers: headers,
      );
      
      // ... rest of existing code
    } catch (e) {
      print('Exception - getMeetUsers(): $e');
    }
  }
}
```

### 4. New UI Components

#### ExpandSearchButton Widget

```dart
class ExpandSearchButton extends StatelessWidget {
  final double currentRadius;
  final double nextRadius;
  final VoidCallback onTap;
  final bool isLoading;
  
  const ExpandSearchButton({
    Key? key,
    required this.currentRadius,
    required this.nextRadius,
    required this.onTap,
    this.isLoading = false,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: PrimaryButton(
        text: isLoading 
          ? "Expanding search..." 
          : "Expand search to ${nextRadius.toInt()} miles",
        voidCallback: isLoading ? null : onTap,
        width: double.infinity,
      ),
    );
  }
}
```

#### RadiusIndicator Widget

```dart
class RadiusIndicator extends StatelessWidget {
  final double? currentRadius;
  final int resultCount;
  
  const RadiusIndicator({
    Key? key,
    this.currentRadius,
    required this.resultCount,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    if (currentRadius == null) return SizedBox.shrink();
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "Searching within ${currentRadius!.toInt()} miles • $resultCount results",
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).primaryColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
```

## Data Models

### Enhanced MeetFilter

The existing `MeetFilter` model will be enhanced with radius management methods:

```dart
class MeetFilter {
  // ... existing fields
  double? radius;
  
  // Radius progression: 50 → 100 → 200 → 300 → 400 → 500
  static const List<double> RADIUS_PROGRESSION = [50, 100, 200, 300, 400, 500];
  
  bool canExpandRadius() => radius == null || radius! < 500;
  
  double getNextRadius() {
    double current = radius ?? 50;
    for (double nextRadius in RADIUS_PROGRESSION) {
      if (nextRadius > current) return nextRadius;
    }
    return 500; // Max radius
  }
  
  void expandRadius() => radius = getNextRadius();
  void resetRadius() => radius = null;
}
```

### RadiusExpansionState

New model to track expansion state:

```dart
class RadiusExpansionState {
  final double currentRadius;
  final int resultCount;
  final bool canExpand;
  final bool isExpanding;
  final double? nextRadius;
  
  const RadiusExpansionState({
    required this.currentRadius,
    required this.resultCount,
    required this.canExpand,
    required this.isExpanding,
    this.nextRadius,
  });
  
  bool get shouldShowExpandButton => 
    resultCount < 300 && canExpand && !isExpanding;
}
```

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Initial Radius Setting
*For any* location filter application, the system should set the initial search radius to 50 miles and evaluate if returned results are insufficient
**Validates: Requirements 1.1, 1.3**

### Property 2: Radius Progression Sequence
*For any* current radius value in the progression [50, 100, 200, 300, 400], expanding the search should increase the radius to the next value in the sequence, and when radius reaches 500, no further expansion should be offered
**Validates: Requirements 3.1, 3.2, 3.3, 3.4, 3.5, 3.6**

### Property 3: Insufficient Results Detection and UI Response
*For any* API response with result count less than page size, the system should detect insufficient results and display the expand search button with appropriate messaging
**Validates: Requirements 2.1, 2.2, 2.3**

### Property 4: API Parameter Consistency
*For any* radius value in the MeetFilter, API calls should include that radius value as a parameter, and when radius is expanded, the API should be called with the same filter parameters but updated radius
**Validates: Requirements 4.1, 4.2**

### Property 5: Result Merging Without Duplicates
*For any* API response after radius expansion, new results should be appended to existing results without creating duplicate entries
**Validates: Requirements 4.3**

### Property 6: UI Radius Information Display
*For any* radius expansion or button display, the UI should show the current radius value and the next radius value that will be applied
**Validates: Requirements 5.1, 5.2, 5.4**

### Property 7: Maximum Radius Boundary Behavior
*For any* system state where radius reaches 500 miles, the expand search button should be hidden and no further expansion options should be available
**Validates: Requirements 5.3**

### Property 8: Radius State Persistence
*For any* radius expansion, filter application, or view switching operation, the expanded radius value should be maintained in the MeetFilter until explicitly reset
**Validates: Requirements 6.1, 6.2, 6.4**

### Property 9: Filter Reset Behavior
*For any* clear filters operation, the radius should be reset to the default 50 miles
**Validates: Requirements 6.3**

### Property 10: Error Handling and Recovery
*For any* API failure during radius expansion, the system should display appropriate error messages, maintain previous radius and results, and allow retry with the same radius
**Validates: Requirements 7.1, 7.2, 7.3, 7.4**

## Error Handling

### API Failure Scenarios

1. **Network Timeout During Expansion**
   - Preserve current radius and results
   - Display retry option with same radius
   - Show appropriate error message

2. **Server Error Response**
   - Maintain previous state
   - Log error details for debugging
   - Allow user to retry expansion

3. **Invalid Radius Parameter**
   - Fallback to default radius (50 miles)
   - Log validation error
   - Continue with valid radius

### UI Error States

1. **Loading State Management**
   - Show loading indicator during expansion
   - Disable expand button during API calls
   - Provide clear feedback on operation status

2. **Error Message Display**
   - Non-intrusive error notifications
   - Clear action items for user
   - Automatic dismissal after timeout

### Recovery Mechanisms

1. **Automatic Retry Logic**
   - Exponential backoff for network errors
   - Maximum retry attempts (3)
   - Graceful degradation to previous state

2. **State Consistency**
   - Atomic radius updates
   - Rollback on failure
   - Maintain UI consistency

## Testing Strategy

### Dual Testing Approach

The testing strategy employs both unit tests and property-based tests to ensure comprehensive coverage:

**Unit Tests:**
- Test specific radius progression scenarios (50→100, 100→200, etc.)
- Test boundary conditions (maximum radius reached)
- Test error handling with specific error types
- Test UI component rendering with various states
- Test integration between MeetController and APIHelper

**Property-Based Tests:**
- Test radius progression logic across all valid input ranges
- Test API parameter consistency with randomly generated filters
- Test result merging with various response sizes and content
- Test state persistence across random sequences of operations
- Test error recovery with various failure scenarios

### Property Test Configuration

- **Minimum 100 iterations** per property test to ensure comprehensive coverage
- **Test data generators** for MeetFilter objects, API responses, and user interactions
- **Shrinking strategies** to find minimal failing cases
- **Custom generators** for radius values, result counts, and filter combinations

### Property Test Implementation

Each property test will be tagged with the format:
**Feature: progressive-radius-expansion, Property {number}: {property_text}**

Example test structure:
```dart
@Property(iterations: 100)
void testRadiusProgressionSequence(
  @ForAll(radiusGenerator) double currentRadius,
  @ForAll(booleanGenerator) bool hasInsufficientResults
) {
  // Test implementation
}
```

### Testing Framework

- **Primary Framework**: Flutter Test with property-based testing extensions
- **Property Testing Library**: Use Dart's built-in test framework with custom property generators
- **Mock Strategy**: Mock API responses and network conditions
- **Integration Testing**: Test complete user flows from filter application to radius expansion

### Test Coverage Goals

- **Unit Test Coverage**: 90%+ for new components
- **Property Test Coverage**: All 10 correctness properties implemented
- **Integration Test Coverage**: Complete user journey scenarios
- **Error Path Coverage**: All error handling scenarios tested

The testing strategy ensures that both specific examples work correctly (unit tests) and that the system behaves correctly across all possible inputs and states (property tests).