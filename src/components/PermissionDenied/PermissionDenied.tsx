// src/components/PermissionDenied/PermissionDenied.tsx

import React from 'react';
import { View, Text, Pressable, Linking } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import useTheme from '../../hooks/useTheme';
import PermissionDeniedStyle from './PermissionDeniedStyle';

interface Props {
  message: string;
  canOpenSettings?: boolean;
}

const PermissionDenied: React.FC<Props> = ({
  message,
  canOpenSettings = false,
}) => {
  const { colors } = useTheme();

  const handleOpenSettings = async (): Promise<void> => {
    try {
      await Linking.openSettings();
    } catch {
      // If we can't open settings, fail silently
    }
  };

  return (
    <View
      style={[
        PermissionDeniedStyle.container,
        { backgroundColor: colors.warningLight, borderColor: colors.warning },
      ]}
    >
      <Ionicons name="warning-outline" size={20} color={colors.warning} style={{ marginTop: 1 }} />

      <View style={PermissionDeniedStyle.textBlock}>
        <Text style={[PermissionDeniedStyle.title, { color: colors.warning }]}>
          Permission Required
        </Text>
        <Text style={[PermissionDeniedStyle.message, { color: colors.text }]}>
          {message}
        </Text>

        {canOpenSettings && (
          <Pressable
            onPress={handleOpenSettings}
            style={({ pressed }) => [
              PermissionDeniedStyle.settingsButton,
              {
                backgroundColor: colors.warning,
                opacity: pressed ? 0.75 : 1,
              },
            ]}
            accessibilityLabel="Open app settings"
            accessibilityRole="button"
          >
            <Text style={[PermissionDeniedStyle.settingsButtonText, { color: '#fff' }]}>
              Open Settings
            </Text>
          </Pressable>
        )}
      </View>
    </View>
  );
};

export default PermissionDenied;

