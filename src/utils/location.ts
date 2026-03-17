// src/utils/location.ts

import * as Location from 'expo-location';
import { LocationResult, PermissionCheckResult } from '../types';
import { VALIDATION_MESSAGES } from '../constants';

export const checkLocationPermission = async (): Promise<PermissionCheckResult> => {
  const { status, canAskAgain } =
    await Location.getForegroundPermissionsAsync();

  if (status === 'granted') {
    return { granted: true, canAskAgain: true, message: '' };
  }
  if (!canAskAgain) {
    return {
      granted: false,
      canAskAgain: false,
      message: VALIDATION_MESSAGES.location.permissionPermanentlyDenied,
    };
  }
  return {
    granted: false,
    canAskAgain: true,
    message: VALIDATION_MESSAGES.location.permissionDenied,
  };
};

export const requestLocationPermission = async (): Promise<PermissionCheckResult> => {
  const { status, canAskAgain } =
    await Location.requestForegroundPermissionsAsync();

  if (status === 'granted') {
    return { granted: true, canAskAgain: true, message: '' };
  }
  if (!canAskAgain) {
    return {
      granted: false,
      canAskAgain: false,
      message: VALIDATION_MESSAGES.location.permissionPermanentlyDenied,
    };
  }
  return {
    granted: false,
    canAskAgain: true,
    message: VALIDATION_MESSAGES.location.permissionDenied,
  };
};

/**
 * Gets the device's current coordinates + reverse-geocoded address.
 * Throws with a user-friendly message on any failure.
 */
export const getCurrentLocationWithAddress = async (): Promise<LocationResult> => {
  // 1. Ensure permission
  const permission = await requestLocationPermission();
  if (!permission.granted) {
    throw new Error(permission.message);
  }

  // 2. Check services are enabled
  const servicesEnabled = await Location.hasServicesEnabledAsync();
  if (!servicesEnabled) {
    throw new Error(VALIDATION_MESSAGES.location.unavailable);
  }

  // 3. Get coordinates with timeout guard
  let coords: Location.LocationObject;
  try {
    coords = await Promise.race([
      Location.getCurrentPositionAsync({
        accuracy: Location.Accuracy.Balanced,
      }),
      new Promise<never>((_, reject) =>
        setTimeout(
          () => reject(new Error(VALIDATION_MESSAGES.location.timeout)),
          15000
        )
      ),
    ]);
  } catch (error) {
    if (error instanceof Error) throw error;
    throw new Error(VALIDATION_MESSAGES.location.unavailable);
  }

  const { latitude, longitude } = coords.coords;

  // 4. Validate coordinate range
  if (
    !isFinite(latitude) ||
    !isFinite(longitude) ||
    latitude < -90 ||
    latitude > 90 ||
    longitude < -180 ||
    longitude > 180
  ) {
    throw new Error(VALIDATION_MESSAGES.location.unavailable);
  }

  // 5. Reverse geocode — fall back to coordinates if it fails
  let address = `${latitude.toFixed(5)}, ${longitude.toFixed(5)}`;

  try {
    const results = await Location.reverseGeocodeAsync({ latitude, longitude });
    if (results && results.length > 0) {
      const place = results[0];
      const parts = [
        place.name,
        place.street,
        place.district,
        place.city || place.subregion,
        place.region,
        place.country,
      ].filter(
        (p): p is string => typeof p === 'string' && p.trim().length > 0
      );

      if (parts.length > 0) {
        address = parts.join(', ');
      }
    }
  } catch {
    // Non-fatal: coordinates are a valid fallback
    console.warn('Reverse geocoding failed; using coordinates as address.');
  }

  return { latitude, longitude, address };
};

