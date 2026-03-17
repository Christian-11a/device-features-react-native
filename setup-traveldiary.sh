#!/bin/bash
# ============================================================
#  Travel Diary — SDK 54 Setup Script
#  Run from INSIDE your existing project folder:
#    bash setup-traveldiary.sh
# ============================================================
set -e

echo "Creating folder structure..."
mkdir -p app/navigation
mkdir -p app/screens/HomeScreen
mkdir -p app/screens/AddEntryScreen
mkdir -p src/components/TravelEntryCard
mkdir -p src/components/EmptyState
mkdir -p src/components/ThemeToggleButton
mkdir -p src/components/PermissionDenied
mkdir -p src/components/LoadingOverlay
mkdir -p src/context
mkdir -p src/hooks
mkdir -p src/types
mkdir -p src/constants
mkdir -p src/styles
mkdir -p src/utils
echo "Folders created."

echo "  Writing package.json..."
cat > "package.json" << 'XEOF_MARKER'
{
  "name": "traveldiary",
  "license": "0BSD",
  "version": "1.0.0",
  "main": "index.ts",
  "scripts": {
    "start": "expo start",
    "android": "expo start --android",
    "ios": "expo start --ios",
    "web": "expo start --web"
  },
  "dependencies": {
    "expo": "~54.0.33",
    "expo-status-bar": "~3.0.9",
    "expo-camera": "~15.0.16",
    "expo-image-picker": "~15.0.7",
    "expo-location": "~17.0.1",
    "expo-notifications": "~0.29.13",
    "@react-native-async-storage/async-storage": "~2.1.2",
    "react": "19.1.0",
    "react-native": "0.81.5",
    "react-native-safe-area-context": "~5.6.0",
    "@react-navigation/native": "^7.1.28",
    "@react-navigation/native-stack": "^7.4.2",
    "@react-navigation/stack": "^7.7.1",
    "react-native-screens": "~4.16.0",
    "@expo/vector-icons": "^14.0.4",
    "react-native-gesture-handler": "~2.24.0"
  },
  "devDependencies": {
    "@types/react": "~19.1.0",
    "@types/react-native": "^0.73.0",
    "typescript": "~5.9.2"
  },
  "private": true
}

XEOF_MARKER

echo "  Writing app.json..."
cat > "app.json" << 'XEOF_MARKER'
{
  "expo": {
    "name": "Travel Diary",
    "slug": "traveldiary",
    "version": "1.0.0",
    "orientation": "portrait",
    "icon": "./assets/icon.png",
    "userInterfaceStyle": "automatic",
    "splash": {
      "image": "./assets/splash-icon.png",
      "resizeMode": "contain",
      "backgroundColor": "#ffffff"
    },
    "ios": {
      "supportsTablet": false,
      "bundleIdentifier": "com.traveldiary.app",
      "infoPlist": {
        "NSCameraUsageDescription": "Travel Diary uses your camera to capture travel photos for your diary entries.",
        "NSLocationWhenInUseUsageDescription": "Travel Diary uses your location to automatically tag your travel photos with the current address.",
        "NSLocationAlwaysUsageDescription": "Travel Diary uses your location to automatically tag your travel photos with the current address."
      }
    },
    "android": {
      "package": "com.traveldiary.app",
      "permissions": [
        "android.permission.CAMERA",
        "android.permission.ACCESS_FINE_LOCATION",
        "android.permission.ACCESS_COARSE_LOCATION",
        "android.permission.RECEIVE_BOOT_COMPLETED",
        "android.permission.VIBRATE"
      ]
    },
    "web": {
      "favicon": "./assets/favicon.png"
    },
    "plugins": [
      [
        "expo-camera",
        {
          "cameraPermission": "Travel Diary uses your camera to capture travel photos."
        }
      ],
      [
        "expo-location",
        {
          "locationAlwaysAndWhenInUsePermission": "Travel Diary uses your location to tag photos with an address."
        }
      ],
      [
        "expo-notifications",
        {
          "icon": "./assets/icon.png",
          "color": "#007AFF",
          "sounds": []
        }
      ]
    ]
  }
}

XEOF_MARKER

echo "  Writing tsconfig.json..."
cat > "tsconfig.json" << 'XEOF_MARKER'
{
  "extends": "expo/tsconfig.base",
  "compilerOptions": {
    "strict": true,
    "noImplicitAny": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "baseUrl": ".",
    "paths": {
      "@components/*": ["src/components/*"],
      "@context/*": ["src/context/*"],
      "@hooks/*": ["src/hooks/*"],
      "@mytypes/*": ["src/types/*"],
      "@utils/*": ["src/utils/*"],
      "@constants/*": ["src/constants/*"],
      "@styles/*": ["src/styles/*"],
      "@screens/*": ["app/screens/*"],
      "@navigation/*": ["app/navigation/*"]
    }
  },
  "include": ["**/*.ts", "**/*.tsx"]
}

XEOF_MARKER

echo "  Writing babel.config.js..."
cat > "babel.config.js" << 'XEOF_MARKER'
module.exports = function (api) {
  api.cache(true);
  return {
    presets: ['babel-preset-expo'],
    plugins: [
      [
        'module-resolver',
        {
          root: ['.'],
          alias: {
            '@components': './src/components',
            '@context': './src/context',
            '@hooks': './src/hooks',
            '@mytypes': './src/types',
            '@utils': './src/utils',
            '@constants': './src/constants',
            '@styles': './src/styles',
            '@screens': './app/screens',
            '@navigation': './app/navigation',
          },
        },
      ],
    ],
  };
};

XEOF_MARKER

echo "  Writing index.ts..."
cat > "index.ts" << 'XEOF_MARKER'
import { registerRootComponent } from 'expo';
import App from './App';

registerRootComponent(App);

XEOF_MARKER

echo "  Writing App.tsx..."
cat > "App.tsx" << 'XEOF_MARKER'
// App.tsx

import React, { useEffect } from 'react';
import { NavigationContainer } from '@react-navigation/native';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import { GestureHandlerRootView } from 'react-native-gesture-handler';
import { StyleSheet } from 'react-native';

import { ThemeProvider } from './src/context/ThemeContext';
import { EntriesProvider } from './src/context/EntriesContext';
import { setupNotificationChannel } from './src/utils/notifications';
import AppNavigator from './app/navigation/AppNavigator';

const App: React.FC = () => {
  // Set up Android notification channel on app start
  useEffect(() => {
    void setupNotificationChannel();
  }, []);

  return (
    <GestureHandlerRootView style={styles.root}>
      <SafeAreaProvider>
        <ThemeProvider>
          <EntriesProvider>
            <NavigationContainer>
              <AppNavigator />
            </NavigationContainer>
          </EntriesProvider>
        </ThemeProvider>
      </SafeAreaProvider>
    </GestureHandlerRootView>
  );
};

const styles = StyleSheet.create({
  root: {
    flex: 1,
  },
});

export default App;

XEOF_MARKER

echo "  Writing .gitignore..."
cat > ".gitignore" << 'XEOF_MARKER'
node_modules/
.expo/
dist/
web-build/
.DS_Store
*.jks
*.p8
*.p12
*.key
*.mobileprovision
*.orig.*
npm-debug.*
yarn-debug.log*
yarn-error.log*

XEOF_MARKER

echo "  Writing app/navigation/AppNavigator.tsx..."
cat > "app/navigation/AppNavigator.tsx" << 'XEOF_MARKER'
// app/navigation/AppNavigator.tsx

import React from 'react';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { RootStackParamList } from '../../src/types';
import HomeScreen from '../screens/HomeScreen/HomeScreen';
import AddEntryScreen from '../screens/AddEntryScreen/AddEntryScreen';

const Stack = createNativeStackNavigator<RootStackParamList>();

const AppNavigator: React.FC = () => {
  return (
    <Stack.Navigator
      initialRouteName="Home"
      screenOptions={{
        headerShown: false,
        animation: 'slide_from_right',
      }}
    >
      <Stack.Screen name="Home" component={HomeScreen} />
      <Stack.Screen name="AddEntry" component={AddEntryScreen} />
    </Stack.Navigator>
  );
};

export default AppNavigator;

XEOF_MARKER

echo "  Writing app/screens/HomeScreen/HomeScreen.tsx..."
cat > "app/screens/HomeScreen/HomeScreen.tsx" << 'XEOF_MARKER'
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
  const { colors } = useTheme();
  const { entries, isLoading, removeEntry } = useEntries();
  const insets = useSafeAreaInsets();

  // ── Handlers ───────────────────────────────────────────────────────────────

  const handleAddPress = useCallback(() => {
    navigation.navigate('AddEntry');
  }, [navigation]);

  const handleRemove = useCallback(
    async (id: string): Promise<void> => {
      await removeEntry(id);
    },
    [removeEntry]
  );

  // ── FlatList renderer ──────────────────────────────────────────────────────

  const renderItem: ListRenderItem<TravelEntry> = useCallback(
    ({ item }) => <TravelEntryCard entry={item} onRemove={handleRemove} />,
    [handleRemove]
  );

  const keyExtractor = useCallback((item: TravelEntry) => item.id, []);

  // ── Loading state ──────────────────────────────────────────────────────────

  if (isLoading) {
    return (
      <View
        style={[
          HomeStyle.loadingContainer,
          { backgroundColor: colors.background },
        ]}
      >
        <StatusBar
          barStyle={colors.statusBar}
          backgroundColor={colors.headerBackground}
        />
        <ActivityIndicator size="large" color={colors.primary} />
        <Text style={[HomeStyle.loadingText, { color: colors.textSecondary }]}>
          Loading your diary…
        </Text>
      </View>
    );
  }

  // ── Main render ────────────────────────────────────────────────────────────

  return (
    <View style={[HomeStyle.container, { backgroundColor: colors.background }]}>
      <StatusBar
        barStyle={colors.statusBar}
        backgroundColor={colors.headerBackground}
      />

      {/* ── Header ── */}
      <View
        style={[
          HomeStyle.header,
          {
            backgroundColor: colors.headerBackground,
            borderBottomColor: colors.border,
            paddingTop: insets.top + 8,
          },
        ]}
      >
        <View style={HomeStyle.headerLeft}>
          <Text style={[HomeStyle.headerTitle, { color: colors.text }]}>
            ✈️ Travel Diary
          </Text>
          <Text style={[HomeStyle.headerSubtitle, { color: colors.textSecondary }]}>
            {entries.length === 0
              ? 'No entries yet'
              : `${entries.length} ${entries.length === 1 ? 'entry' : 'entries'}`}
          </Text>
        </View>

        <View style={HomeStyle.headerRight}>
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
            accessibilityHint="Opens the Add Travel Entry screen"
          >
            <Ionicons name="add" size={24} color="#FFFFFF" />
          </Pressable>
        </View>
      </View>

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
            { paddingBottom: insets.bottom + 20 },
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

XEOF_MARKER

echo "  Writing app/screens/HomeScreen/HomeStyle.ts..."
cat > "app/screens/HomeScreen/HomeStyle.ts" << 'XEOF_MARKER'
// app/screens/HomeScreen/HomeStyle.ts

import { StyleSheet } from 'react-native';

const HomeStyle = StyleSheet.create({
  container: {
    flex: 1,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16,
    paddingBottom: 12,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  headerLeft: {
    flex: 1,
    gap: 4,
  },
  headerTitle: {
    fontSize: 28,
    fontWeight: '800',
    letterSpacing: -0.5,
  },
  headerSubtitle: {
    fontSize: 13,
    fontWeight: '500',
  },
  headerRight: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  addButton: {
    width: 38,
    height: 38,
    borderRadius: 11,
    alignItems: 'center',
    justifyContent: 'center',
  },
  listContent: {
    paddingTop: 8,
  },
  loadingContainer: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 14,
  },
  loadingText: {
    fontSize: 15,
    fontWeight: '500',
  },
  errorContainer: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 32,
    gap: 12,
  },
  errorTitle: {
    fontSize: 18,
    fontWeight: '700',
    textAlign: 'center',
  },
  errorMessage: {
    fontSize: 14,
    textAlign: 'center',
    lineHeight: 20,
  },
});

export default HomeStyle;

XEOF_MARKER

echo "  Writing app/screens/AddEntryScreen/AddEntryScreen.tsx..."
cat > "app/screens/AddEntryScreen/AddEntryScreen.tsx" << 'XEOF_MARKER'
// app/screens/AddEntryScreen/AddEntryScreen.tsx

import React, { useState, useCallback, useEffect, useRef } from 'react';
import {
  View,
  Text,
  Image,
  Pressable,
  ScrollView,
  TextInput,
  ActivityIndicator,
  Alert,
  StatusBar,
  KeyboardAvoidingView,
  Platform,
} from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { Ionicons } from '@expo/vector-icons';
import { useNavigation, useIsFocused } from '@react-navigation/native';
import { NativeStackNavigationProp } from '@react-navigation/native-stack';

import useTheme from '../../../src/hooks/useTheme';
import useEntries from '../../../src/hooks/useEntries';
import { capturePhoto } from '../../../src/utils/camera';
import { getCurrentLocationWithAddress } from '../../../src/utils/location';
import { sendEntrySavedNotification } from '../../../src/utils/notifications';
import { validateAddEntryForm, validateAddress } from '../../../src/utils/validation';
import { generateId } from '../../../src/utils/generateId';
import ThemeToggleButton from '../../../src/components/ThemeToggleButton/ThemeToggleButton';
import PermissionDenied from '../../../src/components/PermissionDenied/PermissionDenied';
import LoadingOverlay from '../../../src/components/LoadingOverlay/LoadingOverlay';
import {
  AddEntryFormState,
  AddEntryFormErrors,
  AddEntryStatus,
  RootStackParamList,
} from '../../../src/types';
import AddEntryStyle from './AddEntryStyle';

type NavProp = NativeStackNavigationProp<RootStackParamList, 'AddEntry'>;

// ── Initial states ────────────────────────────────────────────────────────────

const INITIAL_FORM: AddEntryFormState = {
  imageUri: null,
  address: '',
  latitude: 0,
  longitude: 0,
};

const INITIAL_ERRORS: AddEntryFormErrors = {};

// ── Status label map ──────────────────────────────────────────────────────────

const STATUS_LABELS: Record<AddEntryStatus, string> = {
  idle: '',
  requestingCameraPermission: 'Requesting camera permission…',
  capturingPhoto: 'Opening camera…',
  requestingLocationPermission: 'Requesting location permission…',
  fetchingLocation: 'Detecting your address…',
  saving: 'Saving entry…',
};

// ─────────────────────────────────────────────────────────────────────────────

const AddEntryScreen: React.FC = () => {
  const navigation = useNavigation<NavProp>();
  const { colors } = useTheme();
  const { addEntry } = useEntries();
  const insets = useSafeAreaInsets();
  const isFocused = useIsFocused();

  // ── State ──────────────────────────────────────────────────────────────────
  const [form, setForm] = useState<AddEntryFormState>(INITIAL_FORM);
  const [errors, setErrors] = useState<AddEntryFormErrors>(INITIAL_ERRORS);
  const [status, setStatus] = useState<AddEntryStatus>('idle');
  const [permissionError, setPermissionError] = useState<string | null>(null);
  const [permissionCanOpenSettings, setPermissionCanOpenSettings] =
    useState<boolean>(false);

  // Track whether the screen was previously focused — reset form on re-focus
  // after navigating away WITHOUT saving
  const hasSavedRef = useRef<boolean>(false);
  const wasFocusedRef = useRef<boolean>(false);

  useEffect(() => {
    if (isFocused) {
      if (wasFocusedRef.current && !hasSavedRef.current) {
        // Returned to screen without saving — reset
        resetForm();
      }
      wasFocusedRef.current = true;
    } else {
      // Screen lost focus
      if (!hasSavedRef.current) {
        // Will reset on next focus
      }
    }
  }, [isFocused]);

  // ── Helpers ────────────────────────────────────────────────────────────────

  const resetForm = useCallback(() => {
    setForm(INITIAL_FORM);
    setErrors(INITIAL_ERRORS);
    setStatus('idle');
    setPermissionError(null);
    setPermissionCanOpenSettings(false);
    hasSavedRef.current = false;
  }, []);

  const isLoading = status !== 'idle';

  // ── Take Photo ─────────────────────────────────────────────────────────────

  const handleTakePhoto = useCallback(async (): Promise<void> => {
    setErrors(INITIAL_ERRORS);
    setPermissionError(null);

    // Step 1: Capture photo
    setStatus('capturingPhoto');
    let uri: string | null = null;

    try {
      uri = await capturePhoto();
    } catch (err: unknown) {
      setStatus('idle');
      const message =
        err instanceof Error ? err.message : 'Failed to capture photo.';

      // Detect permanent permission denial
      const isPermanent =
        message.toLowerCase().includes('permanently') ||
        message.toLowerCase().includes('settings');

      if (isPermanent) {
        setPermissionError(message);
        setPermissionCanOpenSettings(true);
      } else if (message.toLowerCase().includes('permission')) {
        setPermissionError(message);
        setPermissionCanOpenSettings(false);
      } else {
        setErrors((prev) => ({ ...prev, image: message }));
      }
      return;
    }

    // Cancelled
    if (uri === null) {
      setStatus('idle');
      return;
    }

    // Step 2: Update image in form
    setForm((prev) => ({ ...prev, imageUri: uri }));

    // Step 3: Get location
    setStatus('fetchingLocation');
    try {
      const location = await getCurrentLocationWithAddress();
      setForm((prev) => ({
        ...prev,
        address: location.address,
        latitude: location.latitude,
        longitude: location.longitude,
      }));
      // Clear any previous location errors
      setErrors((prev) => {
        const next = { ...prev };
        delete next.location;
        delete next.address;
        return next;
      });
    } catch (err: unknown) {
      const message =
        err instanceof Error ? err.message : 'Failed to get location.';

      const isPermanent =
        message.toLowerCase().includes('permanently') ||
        message.toLowerCase().includes('settings');

      setErrors((prev) => ({ ...prev, location: message }));

      if (isPermanent) {
        setPermissionError(message);
        setPermissionCanOpenSettings(true);
      }
      // Non-fatal: user can still type address manually
    } finally {
      setStatus('idle');
    }
  }, []);

  // ── Validate ───────────────────────────────────────────────────────────────

  const runValidation = useCallback((): boolean => {
    const { isValid, errors: validationErrors } = validateAddEntryForm(form);
    setErrors(validationErrors);
    return isValid;
  }, [form]);

  // ── Save ───────────────────────────────────────────────────────────────────

  const handleSave = useCallback(async (): Promise<void> => {
    if (!runValidation()) return;

    setStatus('saving');

    try {
      const entry = {
        id: generateId(),
        imageUri: form.imageUri!,
        address: form.address.trim(),
        latitude: form.latitude,
        longitude: form.longitude,
        createdAt: new Date().toISOString(),
      };

      await addEntry(entry);

      // Notification is fire-and-forget — saving already succeeded
      await sendEntrySavedNotification(entry.address);

      hasSavedRef.current = true;
      navigation.goBack();
    } catch (err: unknown) {
      setStatus('idle');
      const message =
        err instanceof Error ? err.message : 'Could not save entry.';
      setErrors((prev) => ({ ...prev, general: message }));
      Alert.alert('Save Failed', message);
    }
  }, [form, runValidation, addEntry, navigation]);

  // ── Back / Discard ─────────────────────────────────────────────────────────

  const handleBack = useCallback((): void => {
    const hasUnsavedData =
      form.imageUri !== null || form.address.trim().length > 0;

    if (hasUnsavedData && !isLoading) {
      Alert.alert(
        'Discard Entry?',
        'Going back will discard your unsaved travel entry. Are you sure?',
        [
          { text: 'Stay Here', style: 'cancel' },
          {
            text: 'Discard',
            style: 'destructive',
            onPress: () => {
              resetForm();
              navigation.goBack();
            },
          },
        ],
        { cancelable: true }
      );
    } else {
      resetForm();
      navigation.goBack();
    }
  }, [form, isLoading, resetForm, navigation]);

  const canSave =
    form.imageUri !== null &&
    form.address.trim().length > 0 &&
    !isLoading;

  // ─────────────────────────────────────────────────────────────────────────
  // Render
  // ─────────────────────────────────────────────────────────────────────────

  return (
    <KeyboardAvoidingView
      style={{ flex: 1 }}
      behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
    >
      <View style={[AddEntryStyle.container, { backgroundColor: colors.background }]}>
        <StatusBar
          barStyle={colors.statusBar}
          backgroundColor={colors.headerBackground}
        />

        {/* ── Header ── */}
        <View
          style={[
            AddEntryStyle.header,
            {
              backgroundColor: colors.headerBackground,
              borderBottomColor: colors.border,
              paddingTop: insets.top + 8,
            },
          ]}
        >
          <Pressable
            onPress={handleBack}
            disabled={isLoading}
            style={({ pressed }) => [
              AddEntryStyle.backButton,
              { opacity: pressed || isLoading ? 0.5 : 1 },
            ]}
            accessibilityLabel="Go back to Home"
            accessibilityRole="button"
          >
            <Ionicons name="chevron-back" size={22} color={colors.primary} />
            <Text style={[AddEntryStyle.backText, { color: colors.primary }]}>
              Home
            </Text>
          </Pressable>

          <Text style={[AddEntryStyle.headerTitle, { color: colors.text }]}>
            New Entry
          </Text>

          <View style={AddEntryStyle.headerRight}>
            <ThemeToggleButton />
          </View>
        </View>

        {/* ── Status banner ── */}
        {isLoading && (
          <View
            style={[
              AddEntryStyle.statusBanner,
              { backgroundColor: colors.primaryLight },
            ]}
          >
            <ActivityIndicator size="small" color={colors.primary} />
            <Text style={[AddEntryStyle.statusText, { color: colors.primary }]}>
              {STATUS_LABELS[status]}
            </Text>
          </View>
        )}

        {/* ── Permission banner ── */}
        {permissionError && (
          <View style={{ marginHorizontal: 16, marginTop: 10 }}>
            <PermissionDenied
              message={permissionError}
              canOpenSettings={permissionCanOpenSettings}
            />
          </View>
        )}

        {/* ── Body ── */}
        <ScrollView
          contentContainerStyle={[
            AddEntryStyle.scrollContent,
            { paddingBottom: insets.bottom + 32 },
          ]}
          showsVerticalScrollIndicator={false}
          keyboardShouldPersistTaps="handled"
        >
          {/* ── Photo card ── */}
          <View
            style={[
              AddEntryStyle.card,
              { backgroundColor: colors.card, borderColor: colors.border },
            ]}
          >
            <View style={AddEntryStyle.cardHeader}>
              <Ionicons name="camera" size={15} color={colors.primary} />
              <Text style={[AddEntryStyle.cardLabel, { color: colors.textSecondary }]}>
                PHOTO
              </Text>
            </View>

            {form.imageUri ? (
              <View>
                <Image
                  source={{ uri: form.imageUri }}
                  style={AddEntryStyle.imagePreview}
                  resizeMode="cover"
                  accessibilityLabel="Captured travel photo preview"
                />
                <Pressable
                  onPress={handleTakePhoto}
                  disabled={isLoading}
                  style={({ pressed }) => [
                    AddEntryStyle.retakeButton,
                    {
                      backgroundColor: colors.surface,
                      borderColor: colors.border,
                      opacity: pressed || isLoading ? 0.6 : 1,
                    },
                  ]}
                  accessibilityLabel="Retake photo"
                  accessibilityRole="button"
                >
                  <Ionicons name="camera-reverse-outline" size={16} color={colors.primary} />
                  <Text style={[AddEntryStyle.retakeText, { color: colors.primary }]}>
                    Retake Photo
                  </Text>
                </Pressable>
              </View>
            ) : (
              <Pressable
                onPress={handleTakePhoto}
                disabled={isLoading}
                style={({ pressed }) => [
                  AddEntryStyle.photoPlaceholder,
                  {
                    backgroundColor: colors.surface,
                    borderColor: errors.image ? colors.danger : colors.border,
                    opacity: pressed || isLoading ? 0.7 : 1,
                  },
                ]}
                accessibilityLabel="Take a travel photo"
                accessibilityRole="button"
                accessibilityHint="Opens the camera to capture a photo"
              >
                {status === 'capturingPhoto' ? (
                  <ActivityIndicator size="large" color={colors.primary} />
                ) : (
                  <>
                    <View
                      style={[
                        AddEntryStyle.cameraIconWrapper,
                        { backgroundColor: colors.primaryLight },
                      ]}
                    >
                      <Ionicons name="camera" size={36} color={colors.primary} />
                    </View>
                    <Text
                      style={[AddEntryStyle.photoPlaceholderTitle, { color: colors.text }]}
                    >
                      Take a Photo
                    </Text>
                    <Text
                      style={[
                        AddEntryStyle.photoPlaceholderSub,
                        { color: colors.textSecondary },
                      ]}
                    >
                      Tap to open camera
                    </Text>
                  </>
                )}
              </Pressable>
            )}

            {/* Image error */}
            {errors.image ? (
              <View style={AddEntryStyle.feedbackRow}>
                <Ionicons name="alert-circle" size={14} color={colors.danger} style={{ marginTop: 1 }} />
                <Text style={[AddEntryStyle.feedbackText, { color: colors.danger }]}>
                  {errors.image}
                </Text>
              </View>
            ) : null}
          </View>

          {/* ── Location card ── */}
          <View
            style={[
              AddEntryStyle.card,
              { backgroundColor: colors.card, borderColor: colors.border },
            ]}
          >
            <View style={AddEntryStyle.cardHeader}>
              <Ionicons name="location" size={15} color={colors.primary} />
              <Text style={[AddEntryStyle.cardLabel, { color: colors.textSecondary }]}>
                LOCATION
              </Text>
            </View>

            {status === 'fetchingLocation' ? (
              <View style={AddEntryStyle.locatingRow}>
                <ActivityIndicator size="small" color={colors.primary} />
                <Text style={[AddEntryStyle.locatingText, { color: colors.textSecondary }]}>
                  Detecting current address…
                </Text>
              </View>
            ) : (
              <View
                style={[
                  AddEntryStyle.inputWrapper,
                  {
                    backgroundColor: colors.surface,
                    borderColor:
                      errors.address ? colors.danger : colors.border,
                  },
                ]}
              >
                <Ionicons
                  name="location-outline"
                  size={18}
                  color={form.address ? colors.primary : colors.placeholder}
                  style={AddEntryStyle.inputIcon}
                />
                <TextInput
                  value={form.address}
                  onChangeText={(text) => {
                    setForm((prev) => ({ ...prev, address: text }));
                    // Live validation
                    const err = validateAddress(text);
                    setErrors((prev) => ({ ...prev, address: err }));
                  }}
                  placeholder="Address auto-fills after photo is taken"
                  placeholderTextColor={colors.placeholder}
                  style={[AddEntryStyle.addressInput, { color: colors.text }]}
                  multiline
                  editable={!isLoading}
                  maxLength={300}
                  accessibilityLabel="Location address input"
                  accessibilityHint="Address is automatically filled after taking a photo. You may also edit it manually."
                />
              </View>
            )}

            {/* Location error */}
            {errors.location ? (
              <View style={AddEntryStyle.feedbackRow}>
                <Ionicons name="alert-circle" size={14} color={colors.warning} style={{ marginTop: 1 }} />
                <Text style={[AddEntryStyle.feedbackText, { color: colors.warning }]}>
                  {errors.location}
                </Text>
              </View>
            ) : null}

            {/* Address error */}
            {errors.address ? (
              <View style={AddEntryStyle.feedbackRow}>
                <Ionicons name="alert-circle" size={14} color={colors.danger} style={{ marginTop: 1 }} />
                <Text style={[AddEntryStyle.feedbackText, { color: colors.danger }]}>
                  {errors.address}
                </Text>
              </View>
            ) : form.address.trim().length > 0 && !isLoading ? (
              <View style={AddEntryStyle.feedbackRow}>
                <Ionicons name="checkmark-circle" size={14} color={colors.success} style={{ marginTop: 1 }} />
                <Text style={[AddEntryStyle.feedbackText, { color: colors.success }]}>
                  Location ready
                </Text>
              </View>
            ) : null}
          </View>

          {/* ── Hint ── */}
          {!form.imageUri && (
            <View
              style={[
                AddEntryStyle.hintCard,
                { backgroundColor: colors.primaryLight },
              ]}
            >
              <Ionicons
                name="information-circle-outline"
                size={18}
                color={colors.primary}
              />
              <Text style={[AddEntryStyle.hintText, { color: colors.primary }]}>
                Take a photo and your address will be automatically detected via
                reverse geocoding. You can also edit the address manually.
              </Text>
            </View>
          )}

          {/* ── General error ── */}
          {errors.general ? (
            <View
              style={[
                AddEntryStyle.hintCard,
                { backgroundColor: colors.dangerLight },
              ]}
            >
              <Ionicons name="alert-circle-outline" size={18} color={colors.danger} />
              <Text style={[AddEntryStyle.hintText, { color: colors.danger }]}>
                {errors.general}
              </Text>
            </View>
          ) : null}

          {/* ── Save button ── */}
          <Pressable
            onPress={handleSave}
            disabled={!canSave}
            style={({ pressed }) => [
              AddEntryStyle.saveButton,
              {
                backgroundColor: canSave ? colors.primary : colors.border,
                opacity: pressed ? 0.8 : 1,
              },
            ]}
            accessibilityLabel="Save travel entry"
            accessibilityRole="button"
            accessibilityState={{ disabled: !canSave }}
            accessibilityHint={
              canSave
                ? 'Saves the entry and sends a notification'
                : 'Take a photo and ensure address is filled to enable saving'
            }
          >
            {status === 'saving' ? (
              <ActivityIndicator size="small" color="#FFFFFF" />
            ) : (
              <>
                <Ionicons
                  name="checkmark-circle"
                  size={22}
                  color={canSave ? '#FFFFFF' : colors.placeholder}
                />
                <Text
                  style={[
                    AddEntryStyle.saveButtonText,
                    { color: canSave ? '#FFFFFF' : colors.placeholder },
                  ]}
                >
                  Save Entry
                </Text>
              </>
            )}
          </Pressable>
        </ScrollView>

        {/* ── Full-screen loading overlay for saving ── */}
        <LoadingOverlay visible={status === 'saving'} message="Saving your entry…" />
      </View>
    </KeyboardAvoidingView>
  );
};

export default AddEntryScreen;

XEOF_MARKER

echo "  Writing app/screens/AddEntryScreen/AddEntryStyle.ts..."
cat > "app/screens/AddEntryScreen/AddEntryStyle.ts" << 'XEOF_MARKER'
// app/screens/AddEntryScreen/AddEntryStyle.ts

import { StyleSheet } from 'react-native';

const AddEntryStyle = StyleSheet.create({
  container: {
    flex: 1,
  },

  // ── Header ────────────────────────────────────────────────────────────────
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 16,
    paddingBottom: 12,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  backButton: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 2,
    minWidth: 72,
  },
  backText: {
    fontSize: 16,
    fontWeight: '500',
  },
  headerTitle: {
    fontSize: 17,
    fontWeight: '700',
    flex: 1,
    textAlign: 'center',
  },
  headerRight: {
    minWidth: 72,
    alignItems: 'flex-end',
  },

  // ── Status banner ─────────────────────────────────────────────────────────
  statusBanner: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    paddingVertical: 9,
  },
  statusText: {
    fontSize: 13,
    fontWeight: '600',
  },

  // ── Scroll ────────────────────────────────────────────────────────────────
  scrollContent: {
    padding: 16,
    gap: 14,
  },

  // ── Card ──────────────────────────────────────────────────────────────────
  card: {
    borderRadius: 18,
    borderWidth: 1,
    padding: 16,
    gap: 12,
  },
  cardHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
  },
  cardLabel: {
    fontSize: 11,
    fontWeight: '700',
    letterSpacing: 0.8,
  },

  // ── Photo placeholder ─────────────────────────────────────────────────────
  photoPlaceholder: {
    height: 200,
    borderRadius: 14,
    borderWidth: 2,
    borderStyle: 'dashed',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 10,
  },
  cameraIconWrapper: {
    width: 72,
    height: 72,
    borderRadius: 22,
    alignItems: 'center',
    justifyContent: 'center',
  },
  photoPlaceholderTitle: {
    fontSize: 16,
    fontWeight: '700',
  },
  photoPlaceholderSub: {
    fontSize: 13,
  },

  // ── Image preview ─────────────────────────────────────────────────────────
  imagePreview: {
    width: '100%',
    height: 230,
    borderRadius: 14,
  },
  retakeButton: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 6,
    marginTop: 10,
    paddingVertical: 10,
    borderRadius: 12,
    borderWidth: 1,
  },
  retakeText: {
    fontSize: 14,
    fontWeight: '600',
  },

  // ── Location ──────────────────────────────────────────────────────────────
  locatingRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    paddingVertical: 12,
  },
  locatingText: {
    fontSize: 14,
    fontWeight: '500',
  },
  inputWrapper: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    borderWidth: 1.5,
    borderRadius: 12,
    padding: 12,
    gap: 8,
  },
  inputIcon: {
    marginTop: 3,
  },
  addressInput: {
    flex: 1,
    fontSize: 15,
    lineHeight: 22,
    minHeight: 50,
    textAlignVertical: 'top',
  },

  // ── Feedback rows ─────────────────────────────────────────────────────────
  feedbackRow: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: 5,
  },
  feedbackText: {
    fontSize: 13,
    fontWeight: '500',
    flex: 1,
    lineHeight: 18,
  },

  // ── Hint ─────────────────────────────────────────────────────────────────
  hintCard: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: 10,
    padding: 14,
    borderRadius: 14,
  },
  hintText: {
    flex: 1,
    fontSize: 13,
    lineHeight: 19,
    fontWeight: '500',
  },

  // ── Save button ───────────────────────────────────────────────────────────
  saveButton: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    height: 54,
    borderRadius: 16,
    marginTop: 4,
  },
  saveButtonText: {
    fontSize: 17,
    fontWeight: '700',
  },
});

export default AddEntryStyle;

XEOF_MARKER

echo "  Writing src/components/TravelEntryCard/TravelEntryCard.tsx..."
cat > "src/components/TravelEntryCard/TravelEntryCard.tsx" << 'XEOF_MARKER'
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

  // ── Validate entry prop ────────────────────────────────────────────────────
  if (!entry || !isValidId(entry.id)) {
    return null; // Guard against malformed data
  }

  // ── Format date ────────────────────────────────────────────────────────────
  const formattedDate = (() => {
    try {
      return new Date(entry.createdAt).toLocaleDateString('en-US', {
        weekday: 'short',
        month: 'short',
        day: 'numeric',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit',
      });
    } catch {
      return 'Unknown date';
    }
  })();

  // ── Remove handler ─────────────────────────────────────────────────────────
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
        {
          backgroundColor: colors.card,
          borderColor: colors.border,
          shadowColor: colors.text,
        },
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
            { backgroundColor: colors.surface },
          ]}
        >
          <Ionicons name="image-outline" size={40} color={colors.placeholder} />
          <Text
            style={[
              TravelEntryStyle.imagePlaceholderText,
              { color: colors.placeholder },
            ]}
          >
            Image unavailable
          </Text>
        </View>
      )}

      {/* ── Body ── */}
      <View style={TravelEntryStyle.body}>
        {/* Address */}
        <View style={TravelEntryStyle.addressRow}>
          <Ionicons
            name="location"
            size={16}
            color={colors.primary}
            style={TravelEntryStyle.locationIcon}
          />
          <Text
            style={[TravelEntryStyle.addressText, { color: colors.text }]}
            numberOfLines={2}
            selectable
          >
            {entry.address || 'Unknown location'}
          </Text>
        </View>

        {/* Footer: date + remove */}
        <View style={TravelEntryStyle.footer}>
          <View style={TravelEntryStyle.dateRow}>
            <Ionicons name="time-outline" size={13} color={colors.textSecondary} />
            <Text style={[TravelEntryStyle.dateText, { color: colors.textSecondary }]}>
              {formattedDate}
            </Text>
          </View>

          <Pressable
            onPress={handleRemovePress}
            disabled={isRemoving}
            style={({ pressed }) => [
              TravelEntryStyle.removeButton,
              {
                backgroundColor: colors.dangerLight,
                opacity: pressed || isRemoving ? 0.65 : 1,
              },
            ]}
            accessibilityLabel={`Remove entry at ${entry.address}`}
            accessibilityRole="button"
            accessibilityHint="Double tap to remove this travel entry"
          >
            {isRemoving ? (
              <ActivityIndicator size="small" color={colors.danger} />
            ) : (
              <>
                <Ionicons name="trash-outline" size={14} color={colors.danger} />
                <Text style={[TravelEntryStyle.removeText, { color: colors.danger }]}>
                  Remove
                </Text>
              </>
            )}
          </Pressable>
        </View>
      </View>
    </View>
  );
};

export default TravelEntryCard;

XEOF_MARKER

echo "  Writing src/components/TravelEntryCard/TravelEntryStyle.ts..."
cat > "src/components/TravelEntryCard/TravelEntryStyle.ts" << 'XEOF_MARKER'
// src/components/TravelEntryCard/TravelEntryStyle.ts

import { StyleSheet } from 'react-native';

const TravelEntryStyle = StyleSheet.create({
  card: {
    borderRadius: 18,
    borderWidth: 1,
    marginHorizontal: 16,
    marginVertical: 7,
    overflow: 'hidden',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.08,
    shadowRadius: 8,
    elevation: 3,
  },
  image: {
    width: '100%',
    height: 210,
  },
  imagePlaceholder: {
    width: '100%',
    height: 210,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
  },
  imagePlaceholderText: {
    fontSize: 13,
    fontWeight: '500',
  },
  body: {
    padding: 14,
    gap: 10,
  },
  addressRow: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: 6,
  },
  locationIcon: {
    marginTop: 2,
  },
  addressText: {
    flex: 1,
    fontSize: 15,
    fontWeight: '600',
    lineHeight: 21,
  },
  footer: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  dateRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
  },
  dateText: {
    fontSize: 12,
  },
  removeButton: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 5,
    paddingHorizontal: 12,
    paddingVertical: 7,
    borderRadius: 9,
  },
  removeText: {
    fontSize: 13,
    fontWeight: '700',
  },
});

export default TravelEntryStyle;

XEOF_MARKER

echo "  Writing src/components/EmptyState/EmptyState.tsx..."
cat > "src/components/EmptyState/EmptyState.tsx" << 'XEOF_MARKER'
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
          EmptyStateStyle.iconContainer,
          { backgroundColor: colors.primaryLight },
        ]}
      >
        <Ionicons name="earth-outline" size={54} color={colors.primary} />
      </View>

      <Text style={[EmptyStateStyle.title, { color: colors.text }]}>
        No Entries Yet
      </Text>

      <Text style={[EmptyStateStyle.subtitle, { color: colors.textSecondary }]}>
        Start documenting your travels! Tap the{' '}
        <Text style={{ color: colors.primary, fontWeight: '700' }}>+</Text>{' '}
        button to add your first travel entry.
      </Text>

      <Text style={[EmptyStateStyle.hint, { color: colors.placeholder }]}>
        Each entry captures a photo and your current address.
      </Text>
    </View>
  );
};

export default EmptyState;

XEOF_MARKER

echo "  Writing src/components/EmptyState/EmptyStateStyle.ts..."
cat > "src/components/EmptyState/EmptyStateStyle.ts" << 'XEOF_MARKER'
// src/components/EmptyState/EmptyStateStyle.ts

import { StyleSheet } from 'react-native';

const EmptyStateStyle = StyleSheet.create({
  container: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 40,
    gap: 16,
  },
  iconContainer: {
    width: 104,
    height: 104,
    borderRadius: 32,
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 4,
  },
  title: {
    fontSize: 22,
    fontWeight: '700',
    textAlign: 'center',
    letterSpacing: -0.3,
  },
  subtitle: {
    fontSize: 15,
    textAlign: 'center',
    lineHeight: 22,
  },
  hint: {
    fontSize: 13,
    textAlign: 'center',
    marginTop: 4,
  },
});

export default EmptyStateStyle;

XEOF_MARKER

echo "  Writing src/components/ThemeToggleButton/ThemeToggleButton.tsx..."
cat > "src/components/ThemeToggleButton/ThemeToggleButton.tsx" << 'XEOF_MARKER'
// src/components/ThemeToggleButton/ThemeToggleButton.tsx

import React from 'react';
import { Pressable } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import useTheme from '../../hooks/useTheme';
import ThemeToggleStyle from './ThemeToggleStyle';

const ThemeToggleButton: React.FC = () => {
  const { isDark, toggleTheme, colors } = useTheme();

  return (
    <Pressable
      onPress={toggleTheme}
      style={({ pressed }) => [
        ThemeToggleStyle.button,
        {
          backgroundColor: colors.surface,
          borderColor: colors.border,
          opacity: pressed ? 0.6 : 1,
        },
      ]}
      accessibilityLabel={isDark ? 'Switch to light mode' : 'Switch to dark mode'}
      accessibilityRole="button"
      accessibilityHint="Toggles between dark and light colour theme"
    >
      <Ionicons
        name={isDark ? 'sunny' : 'moon'}
        size={20}
        color={isDark ? '#FFD60A' : '#5E5CE6'}
      />
    </Pressable>
  );
};

export default ThemeToggleButton;

XEOF_MARKER

echo "  Writing src/components/ThemeToggleButton/ThemeToggleStyle.ts..."
cat > "src/components/ThemeToggleButton/ThemeToggleStyle.ts" << 'XEOF_MARKER'
// src/components/ThemeToggleButton/ThemeToggleStyle.ts

import { StyleSheet } from 'react-native';

const ThemeToggleStyle = StyleSheet.create({
  button: {
    width: 38,
    height: 38,
    borderRadius: 11,
    borderWidth: 1,
    alignItems: 'center',
    justifyContent: 'center',
  },
});

export default ThemeToggleStyle;

XEOF_MARKER

echo "  Writing src/components/PermissionDenied/PermissionDenied.tsx..."
cat > "src/components/PermissionDenied/PermissionDenied.tsx" << 'XEOF_MARKER'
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

XEOF_MARKER

echo "  Writing src/components/PermissionDenied/PermissionDeniedStyle.ts..."
cat > "src/components/PermissionDenied/PermissionDeniedStyle.ts" << 'XEOF_MARKER'
// src/components/PermissionDenied/PermissionDeniedStyle.ts

import { StyleSheet } from 'react-native';

const PermissionDeniedStyle = StyleSheet.create({
  container: {
    borderRadius: 14,
    padding: 16,
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: 12,
    borderWidth: 1,
  },
  textBlock: {
    flex: 1,
    gap: 4,
  },
  title: {
    fontSize: 14,
    fontWeight: '700',
  },
  message: {
    fontSize: 13,
    lineHeight: 18,
  },
  settingsButton: {
    marginTop: 8,
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: 8,
    alignSelf: 'flex-start',
  },
  settingsButtonText: {
    fontSize: 13,
    fontWeight: '600',
  },
});

export default PermissionDeniedStyle;

XEOF_MARKER

echo "  Writing src/components/LoadingOverlay/LoadingOverlay.tsx..."
cat > "src/components/LoadingOverlay/LoadingOverlay.tsx" << 'XEOF_MARKER'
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
    <View style={[LoadingOverlayStyle.overlay, { backgroundColor: 'rgba(0,0,0,0.35)' }]}>
      <View
        style={[
          LoadingOverlayStyle.box,
          { backgroundColor: colors.card, shadowColor: colors.text },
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

XEOF_MARKER

echo "  Writing src/components/LoadingOverlay/LoadingOverlayStyle.ts..."
cat > "src/components/LoadingOverlay/LoadingOverlayStyle.ts" << 'XEOF_MARKER'
// src/components/LoadingOverlay/LoadingOverlayStyle.ts

import { StyleSheet } from 'react-native';

const LoadingOverlayStyle = StyleSheet.create({
  overlay: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    alignItems: 'center',
    justifyContent: 'center',
    zIndex: 999,
  },
  box: {
    paddingHorizontal: 28,
    paddingVertical: 22,
    borderRadius: 18,
    alignItems: 'center',
    gap: 12,
    minWidth: 160,
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.18,
    shadowRadius: 12,
    elevation: 8,
  },
  message: {
    fontSize: 14,
    fontWeight: '600',
    textAlign: 'center',
  },
});

export default LoadingOverlayStyle;

XEOF_MARKER

echo "  Writing src/context/ThemeContext.tsx..."
cat > "src/context/ThemeContext.tsx" << 'XEOF_MARKER'
// src/context/ThemeContext.tsx

import React, {
  createContext,
  useState,
  useCallback,
  ReactNode,
  useMemo,
} from 'react';
import { ThemeContextType } from '../types';
import { lightColors, darkColors } from '../styles/theme';

export const ThemeContext = createContext<ThemeContextType>({
  isDark: false,
  toggleTheme: () => {},
  colors: lightColors,
});

interface Props {
  children: ReactNode;
}

export const ThemeProvider: React.FC<Props> = ({ children }) => {
  const [isDark, setIsDark] = useState<boolean>(false);

  const toggleTheme = useCallback(() => {
    setIsDark((prev) => !prev);
  }, []);

  const value = useMemo<ThemeContextType>(
    () => ({
      isDark,
      toggleTheme,
      colors: isDark ? darkColors : lightColors,
    }),
    [isDark, toggleTheme]
  );

  return (
    <ThemeContext.Provider value={value}>
      {children}
    </ThemeContext.Provider>
  );
};

XEOF_MARKER

echo "  Writing src/context/EntriesContext.tsx..."
cat > "src/context/EntriesContext.tsx" << 'XEOF_MARKER'
// src/context/EntriesContext.tsx

import React, {
  createContext,
  useState,
  useEffect,
  useCallback,
  ReactNode,
  useMemo,
} from 'react';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { TravelEntry, EntriesContextType } from '../types';
import { STORAGE_KEY, VALIDATION_MESSAGES } from '../constants';

export const EntriesContext = createContext<EntriesContextType>({
  entries: [],
  isLoading: true,
  addEntry: async () => {},
  removeEntry: async () => {},
});

interface Props {
  children: ReactNode;
}

export const EntriesProvider: React.FC<Props> = ({ children }) => {
  const [entries, setEntries] = useState<TravelEntry[]>([]);
  const [isLoading, setIsLoading] = useState<boolean>(true);

  // ── Load on mount ──────────────────────────────────────────────────────────
  useEffect(() => {
    const loadEntries = async (): Promise<void> => {
      try {
        const raw = await AsyncStorage.getItem(STORAGE_KEY);
        if (raw !== null) {
          const parsed: unknown = JSON.parse(raw);
          // Runtime type-guard: ensure it's an array
          if (Array.isArray(parsed)) {
            // Filter out any malformed entries
            const valid = parsed.filter(
              (item): item is TravelEntry =>
                typeof item === 'object' &&
                item !== null &&
                typeof item.id === 'string' &&
                typeof item.imageUri === 'string' &&
                typeof item.address === 'string' &&
                typeof item.latitude === 'number' &&
                typeof item.longitude === 'number' &&
                typeof item.createdAt === 'string'
            );
            setEntries(valid);
          }
        }
      } catch (error) {
        console.error('EntriesContext: Failed to load entries:', error);
        // Non-fatal — app still works with empty list
      } finally {
        setIsLoading(false);
      }
    };

    void loadEntries();
  }, []);

  // ── Persist helper ─────────────────────────────────────────────────────────
  const persist = async (updated: TravelEntry[]): Promise<void> => {
    try {
      await AsyncStorage.setItem(STORAGE_KEY, JSON.stringify(updated));
    } catch (error) {
      console.error('EntriesContext: Failed to persist entries:', error);
      throw new Error(VALIDATION_MESSAGES.save.failed);
    }
  };

  // ── Add ────────────────────────────────────────────────────────────────────
  const addEntry = useCallback(
    async (entry: TravelEntry): Promise<void> => {
      // Validate required fields before persisting
      if (!entry.id || !entry.imageUri || !entry.address || !entry.createdAt) {
        throw new Error('Entry is missing required fields.');
      }
      const updated = [entry, ...entries];
      await persist(updated);
      setEntries(updated);
    },
    [entries]
  );

  // ── Remove ─────────────────────────────────────────────────────────────────
  const removeEntry = useCallback(
    async (id: string): Promise<void> => {
      if (!id || typeof id !== 'string') {
        throw new Error('Invalid entry ID.');
      }
      const updated = entries.filter((e) => e.id !== id);
      await persist(updated);
      setEntries(updated);
    },
    [entries]
  );

  const value = useMemo<EntriesContextType>(
    () => ({ entries, isLoading, addEntry, removeEntry }),
    [entries, isLoading, addEntry, removeEntry]
  );

  return (
    <EntriesContext.Provider value={value}>
      {children}
    </EntriesContext.Provider>
  );
};

XEOF_MARKER

echo "  Writing src/hooks/useTheme.ts..."
cat > "src/hooks/useTheme.ts" << 'XEOF_MARKER'
// src/hooks/useTheme.ts

import { useContext } from 'react';
import { ThemeContext } from '../context/ThemeContext';
import { ThemeContextType } from '../types';

const useTheme = (): ThemeContextType => {
  const context = useContext(ThemeContext);
  if (!context) {
    throw new Error('useTheme must be used within a ThemeProvider');
  }
  return context;
};

export default useTheme;

XEOF_MARKER

echo "  Writing src/hooks/useEntries.ts..."
cat > "src/hooks/useEntries.ts" << 'XEOF_MARKER'
// src/hooks/useEntries.ts

import { useContext } from 'react';
import { EntriesContext } from '../context/EntriesContext';
import { EntriesContextType } from '../types';

const useEntries = (): EntriesContextType => {
  const context = useContext(EntriesContext);
  if (!context) {
    throw new Error('useEntries must be used within an EntriesProvider');
  }
  return context;
};

export default useEntries;

XEOF_MARKER

echo "  Writing src/types/index.ts..."
cat > "src/types/index.ts" << 'XEOF_MARKER'
// src/types/index.ts

// ─── Travel Entry ─────────────────────────────────────────────────────────────

export interface TravelEntry {
  id: string;
  imageUri: string;
  address: string;
  latitude: number;
  longitude: number;
  createdAt: string; // ISO 8601
}

// ─── Navigation ───────────────────────────────────────────────────────────────

export type RootStackParamList = {
  Home: undefined;
  AddEntry: undefined;
};

// ─── Theme ────────────────────────────────────────────────────────────────────

export type ThemeMode = 'light' | 'dark';

export interface ThemeColors {
  background: string;
  surface: string;
  card: string;
  text: string;
  textSecondary: string;
  border: string;
  primary: string;
  primaryLight: string;
  danger: string;
  dangerLight: string;
  success: string;
  successLight: string;
  warning: string;
  warningLight: string;
  placeholder: string;
  headerBackground: string;
  statusBar: 'light-content' | 'dark-content';
}

// ─── Context ──────────────────────────────────────────────────────────────────

export interface ThemeContextType {
  isDark: boolean;
  toggleTheme: () => void;
  colors: ThemeColors;
}

export interface EntriesContextType {
  entries: TravelEntry[];
  isLoading: boolean;
  addEntry: (entry: TravelEntry) => Promise<void>;
  removeEntry: (id: string) => Promise<void>;
}

// ─── Form / Validation ────────────────────────────────────────────────────────

export interface AddEntryFormState {
  imageUri: string | null;
  address: string;
  latitude: number;
  longitude: number;
}

export interface AddEntryFormErrors {
  image?: string;
  address?: string;
  location?: string;
  general?: string;
}

export type AddEntryStatus =
  | 'idle'
  | 'requestingCameraPermission'
  | 'capturingPhoto'
  | 'requestingLocationPermission'
  | 'fetchingLocation'
  | 'saving';

// ─── Utility ──────────────────────────────────────────────────────────────────

export interface LocationResult {
  latitude: number;
  longitude: number;
  address: string;
}

export interface PermissionCheckResult {
  granted: boolean;
  canAskAgain: boolean;
  message: string;
}

XEOF_MARKER

echo "  Writing src/constants/index.ts..."
cat > "src/constants/index.ts" << 'XEOF_MARKER'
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

XEOF_MARKER

echo "  Writing src/styles/theme.ts..."
cat > "src/styles/theme.ts" << 'XEOF_MARKER'
// src/styles/theme.ts

import { ThemeColors } from '../types';

export const lightColors: ThemeColors = {
  background: '#F2F2F7',
  surface: '#FFFFFF',
  card: '#FFFFFF',
  text: '#1C1C1E',
  textSecondary: '#6C6C70',
  border: '#C6C6C8',
  primary: '#007AFF',
  primaryLight: '#EAF3FF',
  danger: '#FF3B30',
  dangerLight: '#FFF2F1',
  success: '#34C759',
  successLight: '#EDFAF1',
  warning: '#FF9500',
  warningLight: '#FFF6E9',
  placeholder: '#AEAEB2',
  headerBackground: '#F2F2F7',
  statusBar: 'dark-content',
};

export const darkColors: ThemeColors = {
  background: '#000000',
  surface: '#1C1C1E',
  card: '#2C2C2E',
  text: '#FFFFFF',
  textSecondary: '#AEAEB2',
  border: '#38383A',
  primary: '#0A84FF',
  primaryLight: '#001F40',
  danger: '#FF453A',
  dangerLight: '#2C1010',
  success: '#30D158',
  successLight: '#0A2018',
  warning: '#FF9F0A',
  warningLight: '#2C1F00',
  placeholder: '#636366',
  headerBackground: '#1C1C1E',
  statusBar: 'light-content',
};

XEOF_MARKER

echo "  Writing src/utils/camera.ts..."
cat > "src/utils/camera.ts" << 'XEOF_MARKER'
// src/utils/camera.ts

import * as ImagePicker from 'expo-image-picker';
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
 * Launches the camera and returns the captured image URI,
 * or null if cancelled. Throws if permission is denied.
 */
export const capturePhoto = async (): Promise<string | null> => {
  // Request permission first
  const permission = await requestCameraPermission();
  if (!permission.granted) {
    throw new Error(permission.message);
  }

  let result: ImagePicker.ImagePickerResult;

  try {
    result = await ImagePicker.launchCameraAsync({
      mediaTypes: ImagePicker.MediaTypeOptions.Images,
      allowsEditing: false,
      quality: 0.85,
      exif: false,
    });
  } catch (error) {
    throw new Error(VALIDATION_MESSAGES.camera.unavailable);
  }

  if (result.canceled) {
    return null; // User pressed cancel — not an error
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

XEOF_MARKER

echo "  Writing src/utils/location.ts..."
cat > "src/utils/location.ts" << 'XEOF_MARKER'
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

XEOF_MARKER

echo "  Writing src/utils/notifications.ts..."
cat > "src/utils/notifications.ts" << 'XEOF_MARKER'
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

XEOF_MARKER

echo "  Writing src/utils/validation.ts..."
cat > "src/utils/validation.ts" << 'XEOF_MARKER'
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

XEOF_MARKER

echo "  Writing src/utils/generateId.ts..."
cat > "src/utils/generateId.ts" << 'XEOF_MARKER'
// src/utils/generateId.ts

/**
 * Generates a unique ID using timestamp + random suffix.
 * Avoids external uuid dependency.
 */
export const generateId = (): string => {
  const timestamp = Date.now().toString(36);
  const random = Math.random().toString(36).substring(2, 9);
  return `${timestamp}-${random}`;
};

XEOF_MARKER

echo ""
echo "======================================================"
echo " All 35 files created! (SDK 54 compatible)"
echo "======================================================"
echo ""
echo " Now run:"
echo "   npm install"
echo "   npx expo start"
echo "======================================================"
