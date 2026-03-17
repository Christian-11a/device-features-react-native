// src/utils/camera.ts

import * as ImagePicker from 'expo-image-picker';
import { Platform } from 'react-native';
import { PermissionCheckResult } from '../types';
import { VALIDATION_MESSAGES } from '../constants';

export const checkCameraPermission = async (): Promise<PermissionCheckResult> => {
  const { status, canAskAgain } =
    await ImagePicker.getCameraPermissionsAsync();

  if (status === 'granted') {
    return { granted: true, canAskAgain: true, message: '' };
  }
  if (!canAskAgain) {
    return {
      granted: false,
      canAskAgain: false,
      message: VALIDATION_MESSAGES.camera.permissionPermanentlyDenied,
    };
  }
  return {
    granted: false,
    canAskAgain: true,
    message: VALIDATION_MESSAGES.camera.permissionDenied,
  };
};

export const requestCameraPermission = async (): Promise<PermissionCheckResult> => {
  const { status, canAskAgain } =
    await ImagePicker.requestCameraPermissionsAsync();

  if (status === 'granted') {
    return { granted: true, canAskAgain: true, message: '' };
  }
  if (!canAskAgain) {
    return {
      granted: false,
      canAskAgain: false,
      message: VALIDATION_MESSAGES.camera.permissionPermanentlyDenied,
    };
  }
  return {
    granted: false,
    canAskAgain: true,
    message: VALIDATION_MESSAGES.camera.permissionDenied,
  };
};

/**
 * Uses expo-image-picker (NOT expo-camera) to launch the native
 * iOS camera. This is the correct approach for Expo Go on iOS.
 */
export const capturePhoto = async (): Promise<string | null> => {
  // 1. Request permission
  const permission = await requestCameraPermission();
  if (!permission.granted) {
    throw new Error(permission.message);
  }

  // 2. Launch native camera via image picker
  let result: ImagePicker.ImagePickerResult;

  try {
    result = await ImagePicker.launchCameraAsync({
      mediaTypes: ['images', 'livePhotos'] as unknown as ImagePicker.MediaTypeOptions,
      allowsEditing: false,
      quality: 0.85,
      exif: false,
      // iOS: FULL_SCREEN avoids the sheet-dismiss flicker bug in Expo Go
      ...(Platform.OS === 'ios' && {
        presentationStyle:
          ImagePicker.UIImagePickerPresentationStyle.FULL_SCREEN,
      }),
    });
  } catch (error: unknown) {
    const msg = error instanceof Error ? error.message.toLowerCase() : '';
    if (msg.includes('simulator')) {
      throw new Error(
        'Camera is not supported on the iOS Simulator. Please use a real device.'
      );
    }
    // Re-throw with original message so we can see what iOS actually says
    throw new Error(
      `Camera failed to open: ${error instanceof Error ? error.message : 'Unknown error'}`
    );
  }

  // 3. Handle result
  if (result.canceled) {
    return null;
  }

  if (!result.assets || result.assets.length === 0) {
    throw new Error(VALIDATION_MESSAGES.camera.cancelled);
  }

  const uri = result.assets[0].uri;
  if (!uri || uri.trim() === '') {
    throw new Error(VALIDATION_MESSAGES.image.invalid);
  }

  return uri;
};