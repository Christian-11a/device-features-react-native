// src/components/EmptyState/EmptyState.tsx

import React from 'react';
import { View, Text } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import useTheme from '../../hooks/useTheme';
import EmptyStateStyle from './EmptyStateStyle';

const EmptyState: React.FC = () => {
  const { colors } = useTheme();

  return (
    <View style={EmptyStateStyle.container}>
      <View
        style={[
          EmptyStateStyle.iconRing,
          {
            backgroundColor: colors.primaryLight,
            borderColor: colors.primary + '40',
          },
        ]}
      >
        <Ionicons name="earth" size={52} color={colors.primary} />
      </View>

      <Text style={[EmptyStateStyle.title, { color: colors.text }]}>
        No memories yet
      </Text>

      <Text style={[EmptyStateStyle.subtitle, { color: colors.textSecondary }]}>
        Your travel diary is empty.{'\n'}Start capturing moments from your adventures.
      </Text>

      <View
        style={[
          EmptyStateStyle.arrowHint,
          {
            backgroundColor: colors.primaryLight,
            borderColor: colors.primary + '30',
          },
        ]}
      >
        <Ionicons name="arrow-up" size={14} color={colors.primary} />
        <Text style={[EmptyStateStyle.arrowHintText, { color: colors.primary }]}>
          Tap + to add your first entry
        </Text>
      </View>
    </View>
  );
};

export default EmptyState;