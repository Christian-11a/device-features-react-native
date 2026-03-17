// src/constants/index.ts

export const STORAGE_KEY = '@traveldiary_entries_v1';

export const MAX_IMAGE_SIZE_MB = 10;

export const VALIDATION_MESSAGES = {
  image: {
    required: 'Please take a photo before saving your entry.',
    tooLarge: `Image must be under ${MAX_IMAGE_SIZE_MB}MB.`,
    invalid: 'The selected image is invalid. Please take another photo.',
  },
  address: {
    required: 'Address is required. Please take a photo to auto-detect it, or type it manually.',
    tooShort: 'Address is too short. Please enter a more descriptive location.',
    tooLong: 'Address is too long. Please shorten it to under 300 characters.',
  },
  location: {
    permissionDenied:
      'Location permission was denied. Please enable it in Settings to auto-detect your address.',
    permissionPermanentlyDenied:
      'Location access is permanently denied. Go to your device Settings > Travel Diary > Location and enable it.',
    unavailable:
      'Unable to get your current location. Please check that location services are enabled.',
    timeout: 'Location request timed out. Please try again or enter the address manually.',
  },
  camera: {
    permissionDenied:
      'Camera permission was denied. Please enable it in Settings to take photos.',
    permissionPermanentlyDenied:
      'Camera access is permanently denied. Go to your device Settings > Travel Diary > Camera and enable it.',
    unavailable: 'Camera is unavailable on this device.',
    cancelled: 'Photo was not taken. Please try again.',
  },
  notification: {
    permissionDenied:
      'Notification permission was denied. You will not receive save confirmations.',
  },
  save: {
    failed: 'Failed to save your entry. Please try again.',
    storageFull: 'Storage is full. Please remove some entries and try again.',
  },
  remove: {
    failed: 'Failed to remove entry. Please try again.',
  },
  load: {
    failed: 'Failed to load your diary entries. Please restart the app.',
  },
} as const;

export const ADDRESS_MIN_LENGTH = 3;
export const ADDRESS_MAX_LENGTH = 300;

