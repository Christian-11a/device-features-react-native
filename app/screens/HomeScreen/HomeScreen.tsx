// app/screens/HomeScreen/HomeScreen.tsx

import React, { useCallback } from 'react';
import {
  View,
  Text,
  FlatList,
  Pressable,
  StatusBar,
  ActivityIndicator,
  ListRenderItem,
} from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { Ionicons } from '@expo/vector-icons';
import { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useNavigation } from '@react-navigation/native';

import useTheme from '../../../src/hooks/useTheme';
import useEntries from '../../../src/hooks/useEntries';
import TravelEntryCard from '../../../src/components/TravelEntryCard/TravelEntryCard';
import EmptyState from '../../../src/components/EmptyState/EmptyState';
import ThemeToggleButton from '../../../src/components/ThemeToggleButton/ThemeToggleButton';
import { TravelEntry, RootStackParamList } from '../../../src/types';
import HomeStyle from './HomeStyle';

type NavProp = NativeStackNavigationProp<RootStackParamList, 'Home'>;

const HomeScreen: React.FC = () => {
  const navigation = useNavigation<NavProp>();
  const { colors, isDark } = useTheme();
  const { entries, isLoading, removeEntry } = useEntries();
  const insets = useSafeAreaInsets();

  const handleAddPress = useCallback(() => {
    navigation.navigate('AddEntry');
  }, [navigation]);

  const handleRemove = useCallback(
    async (id: string): Promise<void> => {
      await removeEntry(id);
    },
    [removeEntry]
  );

  const renderItem: ListRenderItem<TravelEntry> = useCallback(
    ({ item }) => <TravelEntryCard entry={item} onRemove={handleRemove} />,
    [handleRemove]
  );

  const keyExtractor = useCallback((item: TravelEntry) => item.id, []);

  if (isLoading) {
    return (
      <View style={[HomeStyle.loadingContainer, { backgroundColor: colors.background }]}>
        <StatusBar barStyle={colors.statusBar} backgroundColor={colors.background} />
        <ActivityIndicator size="large" color={colors.primary} />
        <Text style={[HomeStyle.loadingText, { color: colors.textSecondary }]}>
          Loading your diary…
        </Text>
      </View>
    );
  }

  return (
    <View style={[HomeStyle.container, { backgroundColor: colors.background }]}>
      <StatusBar barStyle={colors.statusBar} backgroundColor={colors.background} />

      {/* ── Header ── */}
      <View style={[HomeStyle.header, { paddingTop: insets.top + 12, backgroundColor: colors.background }]}>
        <View style={HomeStyle.headerTop}>
          <View style={HomeStyle.headerTitleRow}>
            <View style={[HomeStyle.headerIconBox, { backgroundColor: colors.primaryLight }]}>
              <Ionicons name="earth" size={20} color={colors.primary} />
            </View>
            <Text style={[HomeStyle.headerTitle, { color: colors.text }]}>
              My Travels
            </Text>
          </View>

          <View style={HomeStyle.headerActions}>
            <ThemeToggleButton />
            <Pressable
              onPress={handleAddPress}
              style={({ pressed }) => [
                HomeStyle.addButton,
                {
                  backgroundColor: colors.primary,
                  opacity: pressed ? 0.75 : 1,
                },
              ]}
              accessibilityLabel="Add new travel entry"
              accessibilityRole="button"
            >
              <Ionicons name="add" size={22} color="#FFFFFF" />
            </Pressable>
          </View>
        </View>

        <Text style={[HomeStyle.headerSubtitle, { color: colors.textSecondary }]}>
          {entries.length === 0
            ? 'No memories yet'
            : `${entries.length} ${entries.length === 1 ? 'memory' : 'memories'} captured`}
        </Text>
      </View>

      {/* ── Divider ── */}
      {entries.length > 0 && (
        <View style={[HomeStyle.divider, { backgroundColor: colors.border }]} />
      )}

      {/* ── Content ── */}
      {entries.length === 0 ? (
        <EmptyState />
      ) : (
        <FlatList
          data={entries}
          renderItem={renderItem}
          keyExtractor={keyExtractor}
          contentContainerStyle={[
            HomeStyle.listContent,
            { paddingBottom: insets.bottom + 24 },
          ]}
          showsVerticalScrollIndicator={false}
          removeClippedSubviews
          maxToRenderPerBatch={8}
          windowSize={10}
        />
      )}
    </View>
  );
};

export default HomeScreen;