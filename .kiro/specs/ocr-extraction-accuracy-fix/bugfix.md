# Bugfix Requirements Document

## Introduction

The OCR validation service (`lib/services/backend/ocr_validation_service.dart`) is extracting incorrect odometer readings from images. The bug manifests in two primary ways: (1) missing leading digits when OCR splits text into separate blocks, and (2) extracting speedometer scale numbers instead of odometer readings on analog gauges. This impacts the accuracy of odometer validation, which is critical for visit tracking and reimbursement calculations.

## Bug Analysis

### Current Behavior (Defect)

1.1 WHEN an odometer image contains separated digit blocks (e.g., "4" "524" "82" for 4524.82) THEN the system extracts only the consecutive digit portion (524.82) and misses the leading digit(s)

1.2 WHEN an analog gauge image contains both speedometer scale (0-200) and odometer reading (24982) THEN the system extracts the speedometer scale number (80100.25) instead of the actual odometer reading

1.3 WHEN OCR text blocks are spatially distributed across the image THEN the system does not consider text position to prefer center/top areas where odometers typically appear

1.4 WHEN multiple valid number patterns exist in the recognized text THEN the system may select the wrong number without spatial or contextual filtering

### Expected Behavior (Correct)

2.1 WHEN an odometer image contains separated digit blocks (e.g., "4" "524" "82") THEN the system SHALL combine spatially adjacent digit blocks to reconstruct the complete reading (4524.82)

2.2 WHEN an analog gauge image contains both speedometer scale and odometer reading THEN the system SHALL filter out speedometer-range numbers and extract only the odometer reading in the typical range (1000-999999 km)

2.3 WHEN OCR text blocks are spatially distributed across the image THEN the system SHALL prefer text blocks located in the center or top portion of the image where odometers are typically positioned

2.4 WHEN multiple valid number patterns exist in the recognized text THEN the system SHALL use spatial positioning, digit grouping, and range validation to select the most likely odometer reading

2.5 WHEN no valid odometer reading can be confidently extracted THEN the system SHALL return null and provide a clear error message

### Unchanged Behavior (Regression Prevention)

3.1 WHEN an odometer image contains a single consecutive digit sequence in valid range (e.g., 45235) THEN the system SHALL CONTINUE TO extract the reading correctly

3.2 WHEN an odometer image contains a number with decimal places (e.g., 4524.91) THEN the system SHALL CONTINUE TO extract the reading with full precision

3.3 WHEN the extracted reading is outside the valid odometer range (1000-999999 km) THEN the system SHALL CONTINUE TO reject it

3.4 WHEN image processing fails or no text is recognized THEN the system SHALL CONTINUE TO throw an appropriate exception

3.5 WHEN a valid reading is extracted THEN the system SHALL CONTINUE TO return an OdometerReading object with reading, confidence, and timestamp
