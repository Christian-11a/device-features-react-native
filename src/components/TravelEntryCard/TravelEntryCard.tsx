// src/components/TravelEntryCard/TravelEntryCard.tsx

import React, { useState, useCallback } from 'react';
import {
  View,
  Text,
  Image,
  Pressable,
  Alert,
  ActivityIndicator,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradient } from 'expo-linear-gradient';
import useTheme from '../../hooks/useTheme';
import TravelEntryStyle from './TravelEntryStyle';
import { TravelEntry } from '../../types';
import { isValidId } from '../../utils/validation';
import { VALIDATION_MESSAGES } from '../../constants';

interface Props {
  entry: TravelEntry;
  onRemove: (id: string) => Promise<void>;
}

const TravelEntryCard: React.FC<Props> = ({ entry, onRemove }) => {
  const { colors } = useTheme();
  const [imageError, setImageError] = useState<boolean>(false);
  const [isRemoving, setIsRemoving] = useState<boolean>(false);

  if (!entry || !isValidId(entry.id)) return null;

  const formattedDate = (() => {
    try {
      return new Date(entry.createdAt).toLocaleDateString('en-US', {
        weekday: 'short',
        month: 'short',
        day: 'numeric',
        year: 'numeric',
      });
    } catch {
      return 'Unknown date';
    }
  })();

  const handleRemovePress = useCallback(() => {
    Alert.alert(
      'Remove Entry',
      'Are you sure you want to permanently remove this travel entry?',
      [
        { text: 'Cancel', style: 'cancel' },
        {
          text: 'Remove',
          style: 'destructive',
          onPress: async () => {
            setIsRemoving(true);
            try {
              await onRemove(entry.id);
            } catch {
              Alert.alert('Error', VALIDATION_MESSAGES.remove.failed);
            } finally {
              setIsRemoving(false);
            }
          },
        },
      ],
      { cancelable: true }
    );
  }, [entry.id, onRemove]);

  return (
    <View
      style={[
        TravelEntryStyle.card,
        { shadowColor: '#000000' },
      ]}
    >
      {/* ── Photo ── */}
      {!imageError && entry.imageUri ? (
        <Image
          source={{ uri: entry.imageUri }}
          style={TravelEntryStyle.image}
          resizeMode="cover"
          onError={() => setImageError(true)}
          accessibilityLabel={`Travel photo at ${entry.address}`}
        />
      ) : (
        <View
          style={[
            TravelEntryStyle.imagePlaceholder,
            { backgroundColor: colors.card },
          ]}
        >
          <Ionicons name="image-outline" size={44} color={colors.placeholder} />
          <Text style={[TravelEntryStyle.imagePlaceholderText, { color: colors.placeholder }]}>
            Image unavailable
          </Text>
        </View>
      )}

      {/* ── Gradient overlay with address + actions ── */}
      <LinearGradient
        colors={['transparent', 'rgba(0,0,0,0.35)', 'rgba(0,0,0,0.82)']}
        locations={[0, 0.4, 1]}
        style={TravelEntryStyle.overlay}
      >
        {/* Address */}
        <View style={TravelEntryStyle.addressRow}>
          <Ionicons name="location" size={14} color="rgba(255,255,255,0.85)" style={{ marginTop: 2 }} />
          <Text
            style={TravelEntryStyle.addressText}
            numberOfLines={2}
            selectable
          >
            {entry.address || 'Unknown location'}
          </Text>
        </View>

        {/* Footer */}
        <View style={TravelEntryStyle.footer}>
          <View style={TravelEntryStyle.dateRow}>
            <Ionicons name="calendar-outline" size={12} color="rgba(255,255,255,0.55)" />
            <Text style={TravelEntryStyle.dateText}>{formattedDate}</Text>
          </View>

          <Pressable
            onPress={handleRemovePress}
            disabled={isRemoving}
            style={({ pressed }) => [
              TravelEntryStyle.removeButton,
              {
                backgroundColor: pressed || isRemoving
                  ? 'rgba(242,85,90,0.9)'
                  : 'rgba(242,85,90,0.75)',
              },
            ]}
            accessibilityLabel={`Remove entry at ${entry.address}`}
            accessibilityRole="button"
          >
            {isRemoving ? (
              <ActivityIndicator size="small" color="#FFFFFF" />
            ) : (
              <>
                <Ionicons name="trash-outline" size={12} color="#FFFFFF" />
                <Text style={TravelEntryStyle.removeText}>Remove</Text>
              </>
            )}
          </Pressable>
        </View>
      </LinearGradient>
    </View>
  );
};

export default TravelEntryCard;