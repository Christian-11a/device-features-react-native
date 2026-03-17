// src/utils/validation.ts

import {
  AddEntryFormState,
  AddEntryFormErrors,
  TravelEntry,
} from '../types';
import {
  VALIDATION_MESSAGES,
  ADDRESS_MIN_LENGTH,
  ADDRESS_MAX_LENGTH,
} from '../constants';

// ─── Individual Field Validators ──────────────────────────────────────────────

export const validateImage = (imageUri: string | null): string | undefined => {
  if (!imageUri || imageUri.trim() === '') {
    return VALIDATION_MESSAGES.image.required;
  }
  // Must be a URI string
  if (
    !imageUri.startsWith('file://') &&
    !imageUri.startsWith('content://') &&
    !imageUri.startsWith('ph://') &&
    !imageUri.startsWith('assets-library://') &&
    !imageUri.startsWith('http')
  ) {
    return VALIDATION_MESSAGES.image.invalid;
  }
  return undefined;
};

export const validateAddress = (address: string): string | undefined => {
  const trimmed = address.trim();
  if (!trimmed) {
    return VALIDATION_MESSAGES.address.required;
  }
  if (trimmed.length < ADDRESS_MIN_LENGTH) {
    return VALIDATION_MESSAGES.address.tooShort;
  }
  if (trimmed.length > ADDRESS_MAX_LENGTH) {
    return VALIDATION_MESSAGES.address.tooLong;
  }
  return undefined;
};

// ─── Full Form Validator ──────────────────────────────────────────────────────

export const validateAddEntryForm = (
  form: AddEntryFormState
): { isValid: boolean; errors: AddEntryFormErrors } => {
  const errors: AddEntryFormErrors = {};

  const imageError = validateImage(form.imageUri);
  if (imageError) errors.image = imageError;

  const addressError = validateAddress(form.address);
  if (addressError) errors.address = addressError;

  // Validate coordinates are plausible
  if (form.latitude !== 0 || form.longitude !== 0) {
    if (form.latitude < -90 || form.latitude > 90) {
      errors.location = 'Invalid latitude. Please try again.';
    }
    if (form.longitude < -180 || form.longitude > 180) {
      errors.location = 'Invalid longitude. Please try again.';
    }
  }

  return {
    isValid: Object.keys(errors).length === 0,
    errors,
  };
};

// ─── Entry Data Validator (runtime guard on load) ─────────────────────────────

export const isValidTravelEntry = (item: unknown): item is TravelEntry => {
  if (typeof item !== 'object' || item === null) return false;

  const entry = item as Record<string, unknown>;

  return (
    typeof entry.id === 'string' &&
    entry.id.trim().length > 0 &&
    typeof entry.imageUri === 'string' &&
    entry.imageUri.trim().length > 0 &&
    typeof entry.address === 'string' &&
    entry.address.trim().length > 0 &&
    typeof entry.latitude === 'number' &&
    isFinite(entry.latitude) &&
    entry.latitude >= -90 &&
    entry.latitude <= 90 &&
    typeof entry.longitude === 'number' &&
    isFinite(entry.longitude) &&
    entry.longitude >= -180 &&
    entry.longitude <= 180 &&
    typeof entry.createdAt === 'string' &&
    !isNaN(Date.parse(entry.createdAt))
  );
};

// ─── ID Validator ─────────────────────────────────────────────────────────────

export const isValidId = (id: unknown): id is string => {
  return typeof id === 'string' && id.trim().length > 0;
};

// ─── Network / URI helpers ────────────────────────────────────────────────────

export const isNonEmptyString = (value: unknown): value is string => {
  return typeof value === 'string' && value.trim().length > 0;
};

