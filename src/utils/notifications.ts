// src/utils/notifications.ts

import * as Notifications from 'expo-notifications';
import { Platform } from 'react-native';
import { PermissionCheckResult } from '../types';
import { VALIDATION_MESSAGES } from '../constants';

// Configure foreground behaviour once (call at app startup)
Notifications.setNotificationHandler({
  handleNotification: async () => ({
    shouldShowAlert: true,
    shouldPlaySound: true,
    shouldSetBadge: false,
    shouldShowBanner: true,
    shouldShowList: true,
  }),
});

// ─── Setup Android channel ────────────────────────────────────────────────────

export const setupNotificationChannel = async (): Promise<void> => {
  if (Platform.OS === 'android') {
    await Notifications.setNotificationChannelAsync('travel-diary', {
      name: 'Travel Diary',
      description: 'Notifications for saved travel diary entries',
      importance: Notifications.AndroidImportance.HIGH,
      vibrationPattern: [0, 250, 250, 250],
      lightColor: '#007AFF',
      enableVibrate: true,
    });
  }
};

// ─── Permission helpers ───────────────────────────────────────────────────────

export const requestNotificationPermission =
  async (): Promise<PermissionCheckResult> => {
    const { status: existing } = await Notifications.getPermissionsAsync();
    if (existing === 'granted') {
      return { granted: true, canAskAgain: true, message: '' };
    }

    const { status, canAskAgain } =
      await Notifications.requestPermissionsAsync({
        ios: {
          allowAlert: true,
          allowBadge: false,
          allowSound: true,
        },
      });

    if (status === 'granted') {
      return { granted: true, canAskAgain: true, message: '' };
    }

    return {
      granted: false,
      canAskAgain: canAskAgain ?? false,
      message: VALIDATION_MESSAGES.notification.permissionDenied,
    };
  };

// ─── Send notification ────────────────────────────────────────────────────────

/**
 * Fires an immediate local push notification confirming entry save.
 * Soft-fails (logs warning) if permission is not available.
 */
export const sendEntrySavedNotification = async (
  address: string
): Promise<void> => {
  if (!address || address.trim().length === 0) {
    console.warn(
      'sendEntrySavedNotification: empty address, skipping notification.'
    );
    return;
  }

  const permission = await requestNotificationPermission();
  if (!permission.granted) {
    console.warn('sendEntrySavedNotification:', permission.message);
    return; // Soft fail — saving still succeeded
  }

  try {
    await Notifications.scheduleNotificationAsync({
      content: {
        title: '✈️ Travel Entry Saved!',
        body: `Your diary entry at "${address}" has been saved.`,
        sound: true,
        data: { address },
      },
      trigger: null, // Deliver immediately
    });
  } catch (error) {
    // Notification failure must not block the save flow
    console.warn('sendEntrySavedNotification: failed to send:', error);
  }
};

