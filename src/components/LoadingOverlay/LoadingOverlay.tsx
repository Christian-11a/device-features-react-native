// src/components/LoadingOverlay/LoadingOverlay.tsx

import React from 'react';
import { View, Text, ActivityIndicator } from 'react-native';
import useTheme from '../../hooks/useTheme';
import LoadingOverlayStyle from './LoadingOverlayStyle';

interface Props {
  message?: string;
  visible: boolean;
}

const LoadingOverlay: React.FC<Props> = ({ message = 'Loading...', visible }) => {
  const { colors } = useTheme();
  if (!visible) return null;

  return (
    <View style={LoadingOverlayStyle.overlay}>
      <View
        style={[
          LoadingOverlayStyle.box,
          {
            backgroundColor: colors.card,
            borderColor: colors.border,
            shadowColor: '#000',
          },
        ]}
      >
        <ActivityIndicator size="large" color={colors.primary} />
        <Text style={[LoadingOverlayStyle.message, { color: colors.text }]}>
          {message}
        </Text>
      </View>
    </View>
  );
};

export default LoadingOverlay;