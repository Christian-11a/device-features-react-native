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
  Linking,
} from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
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

const INITIAL_FORM: AddEntryFormState = {
  imageUri: null,
  address: '',
  latitude: 0,
  longitude: 0,
};

const INITIAL_ERRORS: AddEntryFormErrors = {};

const STATUS_LABELS: Record<AddEntryStatus, string> = {
  idle: '',
  requestingCameraPermission: 'Requesting camera permission…',
  capturingPhoto: 'Opening camera…',
  requestingLocationPermission: 'Requesting location permission…',
  fetchingLocation: 'Detecting your address…',
  saving: 'Saving your memory…',
};

const AddEntryScreen: React.FC = () => {
  const navigation = useNavigation<NavProp>();
  const { colors } = useTheme();
  const { addEntry } = useEntries();
  const insets = useSafeAreaInsets();
  const isFocused = useIsFocused();

  const [form, setForm] = useState<AddEntryFormState>(INITIAL_FORM);
  const [errors, setErrors] = useState<AddEntryFormErrors>(INITIAL_ERRORS);
  const [status, setStatus] = useState<AddEntryStatus>('idle');
  const [permissionError, setPermissionError] = useState<string | null>(null);
  const [permissionCanOpenSettings, setPermissionCanOpenSettings] = useState<boolean>(false);

  const hasSavedRef = useRef<boolean>(false);
  const wasFocusedRef = useRef<boolean>(false);
  const scrollRef = useRef<ScrollView>(null);

  useEffect(() => {
    if (isFocused) {
      if (wasFocusedRef.current && !hasSavedRef.current) {
        resetForm();
      }
      wasFocusedRef.current = true;
    }
  }, [isFocused]);

  const resetForm = useCallback(() => {
    setForm(INITIAL_FORM);
    setErrors(INITIAL_ERRORS);
    setStatus('idle');
    setPermissionError(null);
    setPermissionCanOpenSettings(false);
    hasSavedRef.current = false;
  }, []);

  const isLoading = status !== 'idle';

  // ── Re-request location permission or open Settings if permanently denied ──
  const handleRequestLocationAgain = useCallback(async (): Promise<void> => {
    setErrors((prev: AddEntryFormErrors) => {
      const next = { ...prev };
      delete next.location;
      return next;
    });
    setStatus('fetchingLocation');

    try {
      const location = await getCurrentLocationWithAddress();
      setForm((prev: AddEntryFormState) => ({
        ...prev,
        address: location.address,
        latitude: location.latitude,
        longitude: location.longitude,
      }));
      setErrors((prev: AddEntryFormErrors) => {
        const next = { ...prev };
        delete next.location;
        delete next.address;
        return next;
      });
    } catch (err: unknown) {
      const message = err instanceof Error ? err.message : '';
      const isPermanent =
        message.toLowerCase().includes('permanently') ||
        message.toLowerCase().includes('settings');

      if (isPermanent) {
        // iOS won't show popup again — send them to Settings
        Alert.alert(
          'Location Permanently Denied',
          'Please go to Settings → Privacy & Security → Location Services → Expo Go and set it to "While Using".',
          [
            { text: 'Cancel', style: 'cancel' },
            { text: 'Open Settings', onPress: () => Linking.openSettings() },
          ]
        );
        setErrors((prev: AddEntryFormErrors) => ({
          ...prev,
          location: 'Location permanently denied. Open Settings or type manually.',
        }));
      } else {
        // Still denied but can ask again — show the fallback again
        setErrors((prev: AddEntryFormErrors) => ({
          ...prev,
          location: 'Location is off. You have two options:',
        }));
      }
    } finally {
      setStatus('idle');
    }
  }, []);

  const handleTakePhoto = useCallback(async (): Promise<void> => {
    setErrors(INITIAL_ERRORS);
    setPermissionError(null);
    setStatus('capturingPhoto');
    let uri: string | null = null;

    try {
      uri = await capturePhoto();
    } catch (err: unknown) {
      setStatus('idle');
      const message = err instanceof Error ? err.message : 'Failed to capture photo.';
      const isPermanent = message.toLowerCase().includes('permanently') || message.toLowerCase().includes('settings');
      if (isPermanent) {
        setPermissionError(message);
        setPermissionCanOpenSettings(true);
      } else if (message.toLowerCase().includes('permission')) {
        setPermissionError(message);
        setPermissionCanOpenSettings(false);
      } else {
        setErrors((prev: AddEntryFormErrors) => ({ ...prev, image: message }));
      }
      return;
    }

    if (uri === null) { setStatus('idle'); return; }

    setForm((prev: AddEntryFormState) => ({ ...prev, imageUri: uri }));
    setStatus('fetchingLocation');

    try {
      const location = await getCurrentLocationWithAddress();
      setForm((prev: AddEntryFormState) => ({
        ...prev,
        address: location.address,
        latitude: location.latitude,
        longitude: location.longitude,
      }));
      setErrors((prev: AddEntryFormErrors) => {
        const next = { ...prev };
        delete next.location;
        delete next.address;
        return next;
      });
    } catch (err: unknown) {
      const message = err instanceof Error ? err.message : 'Failed to get location.';
      const isPermissionIssue =
        message.toLowerCase().includes('denied') ||
        message.toLowerCase().includes('permission') ||
        message.toLowerCase().includes('disabled');

      setErrors((prev: AddEntryFormErrors) => ({
        ...prev,
        location: isPermissionIssue
          ? 'Location is off — type your address manually below.'
          : 'Could not detect location — type your address manually below.',
      }));
    } finally {
      setStatus('idle');
    }
  }, []);

  const runValidation = useCallback((): boolean => {
    const { isValid, errors: validationErrors } = validateAddEntryForm(form);
    setErrors(validationErrors);
    return isValid;
  }, [form]);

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
      await sendEntrySavedNotification(entry.address);
      hasSavedRef.current = true;
      navigation.goBack();
    } catch (err: unknown) {
      setStatus('idle');
      const message = err instanceof Error ? err.message : 'Could not save entry.';
      setErrors((prev: AddEntryFormErrors) => ({ ...prev, general: message }));
      Alert.alert('Save Failed', message);
    }
  }, [form, runValidation, addEntry, navigation]);

  const handleBack = useCallback((): void => {
    const hasUnsavedData = form.imageUri !== null || form.address.trim().length > 0;
    if (hasUnsavedData && !isLoading) {
      Alert.alert(
        'Discard entry?',
        'Your photo and location will be lost.',
        [
          { text: 'Keep editing', style: 'cancel' },
          { text: 'Discard', style: 'destructive', onPress: () => { resetForm(); navigation.goBack(); } },
        ],
        { cancelable: true }
      );
    } else {
      resetForm();
      navigation.goBack();
    }
  }, [form, isLoading, resetForm, navigation]);

  const canSave = !!form.imageUri && !!form.address.trim() && !isLoading;

  return (
    <View style={[AddEntryStyle.container, { backgroundColor: colors.background }]}>
        <StatusBar barStyle={colors.statusBar} backgroundColor={colors.background} />

        {/* ── Header ── */}
        <View
          style={[
            AddEntryStyle.header,
            {
              backgroundColor: colors.background,
              borderBottomColor: colors.border,
              paddingTop: insets.top + 10,
            },
          ]}
        >
          <Pressable
            onPress={handleBack}
            disabled={isLoading}
            style={({ pressed }) => [AddEntryStyle.backButton, { opacity: pressed || isLoading ? 0.5 : 1 }]}
            accessibilityLabel="Go back"
            accessibilityRole="button"
          >
            <Ionicons name="chevron-back" size={22} color={colors.primary} />
            <Text style={[AddEntryStyle.backText, { color: colors.primary }]}>Home</Text>
          </Pressable>

          <Text style={[AddEntryStyle.headerTitle, { color: colors.text }]}>New Memory</Text>

          <View style={AddEntryStyle.headerRight}>
            <ThemeToggleButton />
          </View>
        </View>

        {/* ── Status banner ── */}
        {isLoading && status !== 'saving' && (
          <View style={[AddEntryStyle.statusBanner, { backgroundColor: colors.primaryLight }]}>
            <ActivityIndicator size="small" color={colors.primary} />
            <Text style={[AddEntryStyle.statusText, { color: colors.primary }]}>
              {STATUS_LABELS[status]}
            </Text>
          </View>
        )}

        {/* ── Permission banner ── */}
        {permissionError && (
          <View style={{ marginHorizontal: 16, marginTop: 10 }}>
            <PermissionDenied message={permissionError} canOpenSettings={permissionCanOpenSettings} />
          </View>
        )}

        {/* ── Body ── */}
        <ScrollView
          ref={scrollRef}
          contentContainerStyle={[AddEntryStyle.scrollContent, { paddingBottom: insets.bottom + 24 }]}
          showsVerticalScrollIndicator={false}
          keyboardShouldPersistTaps="handled"
          automaticallyAdjustKeyboardInsets={true}
          keyboardDismissMode="interactive"
          scrollEventThrottle={16}
        >

          {/* ── Photo section ── */}
          {form.imageUri ? (
            <View style={[AddEntryStyle.imagePreviewContainer, { shadowColor: '#000' }]}>
              <Image
                source={{ uri: form.imageUri }}
                style={AddEntryStyle.imagePreview}
                resizeMode="cover"
                accessibilityLabel="Captured travel photo preview"
              />
              <LinearGradient
                colors={['transparent', 'rgba(0,0,0,0.65)']}
                style={AddEntryStyle.imagePreviewOverlay}
              >
                <Pressable
                  onPress={handleTakePhoto}
                  disabled={isLoading}
                  style={({ pressed }) => [
                    AddEntryStyle.retakeButton,
                    {
                      backgroundColor: 'rgba(255,255,255,0.15)',
                      borderColor: 'rgba(255,255,255,0.4)',
                      opacity: pressed || isLoading ? 0.6 : 1,
                    },
                  ]}
                  accessibilityLabel="Retake photo"
                  accessibilityRole="button"
                >
                  <Ionicons name="camera-reverse-outline" size={16} color="#FFFFFF" />
                  <Text style={AddEntryStyle.retakeText}>Retake</Text>
                </Pressable>
              </LinearGradient>
            </View>
          ) : (
            <Pressable
              onPress={handleTakePhoto}
              disabled={isLoading}
              style={({ pressed }) => [
                AddEntryStyle.photoPlaceholder,
                {
                  backgroundColor: colors.surface,
                  borderColor: errors.image ? colors.danger : colors.primary + '40',
                  opacity: pressed || isLoading ? 0.7 : 1,
                },
              ]}
              accessibilityLabel="Take a travel photo"
              accessibilityRole="button"
            >
              {status === 'capturingPhoto' ? (
                <ActivityIndicator size="large" color={colors.primary} />
              ) : (
                <>
                  <View style={[AddEntryStyle.cameraIconWrapper, { backgroundColor: colors.primaryLight }]}>
                    <Ionicons name="camera" size={38} color={colors.primary} />
                  </View>
                  <Text style={[AddEntryStyle.photoPlaceholderTitle, { color: colors.text }]}>
                    Take a Photo
                  </Text>
                  <Text style={[AddEntryStyle.photoPlaceholderSub, { color: colors.textSecondary }]}>
                    Tap to open camera
                  </Text>
                </>
              )}
            </Pressable>
          )}

          {errors.image && (
            <View style={AddEntryStyle.feedbackRow}>
              <Ionicons name="alert-circle" size={14} color={colors.danger} style={{ marginTop: 1 }} />
              <Text style={[AddEntryStyle.feedbackText, { color: colors.danger }]}>{errors.image}</Text>
            </View>
          )}

          {/* ── Location card ── */}
          <View
            style={[
              AddEntryStyle.card,
              {
                backgroundColor: colors.card,
                borderColor: errors.location ? colors.warning : colors.border,
              },
            ]}
          >
            <View style={AddEntryStyle.cardHeader}>
              <Ionicons
                name="location"
                size={15}
                color={errors.location ? colors.warning : colors.primary}
              />
              <Text style={[AddEntryStyle.cardLabel, { color: errors.location ? colors.warning : colors.textSecondary }]}>
                LOCATION
              </Text>
              {errors.location && (
                <View style={{ flex: 1, alignItems: 'flex-end' }}>
                  <Text style={{ fontSize: 11, fontWeight: '600', color: colors.warning }}>
                    Manual entry
                  </Text>
                </View>
              )}
            </View>

            {/* Location unavailable notice */}
            {errors.location && (
              <View
                style={[
                  AddEntryStyle.locationFallbackBanner,
                  { backgroundColor: colors.warningLight },
                ]}
              >
                <Ionicons name="location-outline" size={16} color={colors.warning} style={{ marginTop: 2 }} />
                <View style={{ flex: 1, gap: 8 }}>
                  <Text style={[AddEntryStyle.locationFallbackText, { color: colors.warning }]}>
                    Location is off. You have two options:
                  </Text>
                  {/* Option 1: type manually */}
                  <View style={AddEntryStyle.fallbackOptionRow}>
                    <View style={[AddEntryStyle.fallbackOptionBadge, { backgroundColor: colors.warning + '25' }]}>
                      <Text style={[AddEntryStyle.fallbackOptionNumber, { color: colors.warning }]}>1</Text>
                    </View>
                    <Text style={[AddEntryStyle.fallbackOptionText, { color: colors.text }]}>
                      Type your address manually in the field below.
                    </Text>
                  </View>
                  {/* Option 2: re-request permission or open settings */}
                  <View style={AddEntryStyle.fallbackOptionRow}>
                    <View style={[AddEntryStyle.fallbackOptionBadge, { backgroundColor: colors.warning + '25' }]}>
                      <Text style={[AddEntryStyle.fallbackOptionNumber, { color: colors.warning }]}>2</Text>
                    </View>
                    <Text style={[AddEntryStyle.fallbackOptionText, { color: colors.text }]}>
                      Or{' '}
                      <Text
                        style={[AddEntryStyle.fallbackOptionLink, { color: colors.primary }]}
                        onPress={handleRequestLocationAgain}
                      >
                        tap here to enable location
                      </Text>
                      {' '}and we'll detect your address automatically.
                    </Text>
                  </View>
                </View>
              </View>
            )}

            {status === 'fetchingLocation' ? (
              <View style={AddEntryStyle.locatingRow}>
                <ActivityIndicator size="small" color={colors.primary} />
                <Text style={[AddEntryStyle.locatingText, { color: colors.textSecondary }]}>
                  Detecting your address…
                </Text>
              </View>
            ) : (
              <View
                style={[
                  AddEntryStyle.inputWrapper,
                  {
                    backgroundColor: colors.surface,
                    borderColor: errors.address
                      ? colors.danger
                      : errors.location
                      ? colors.warning + '80'
                      : colors.border,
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
                    setForm((prev: AddEntryFormState) => ({ ...prev, address: text }));
                    const err = validateAddress(text);
                    setErrors((prev: AddEntryFormErrors) => ({ ...prev, address: err }));
                  }}
                  placeholder={
                    errors.location
                      ? 'Type your location here…'
                      : 'Auto-fills after taking a photo'
                  }
                  placeholderTextColor={
                    errors.location ? colors.warning + 'AA' : colors.placeholder
                  }
                  style={[AddEntryStyle.addressInput, { color: colors.text }]}
                  multiline
                  editable={!isLoading}
                  maxLength={300}
                  autoFocus={!!errors.location && !form.address}
                  onFocus={() => {
                    setTimeout(() => {
                      scrollRef.current?.scrollToEnd({ animated: true });
                    }, 300);
                  }}
                  accessibilityLabel="Location address input"
                />
              </View>
            )}

            {errors.address && (
              <View style={AddEntryStyle.feedbackRow}>
                <Ionicons name="alert-circle" size={14} color={colors.danger} style={{ marginTop: 1 }} />
                <Text style={[AddEntryStyle.feedbackText, { color: colors.danger }]}>{errors.address}</Text>
              </View>
            )}

            {form.address.trim().length > 0 && !errors.address && !isLoading && (
              <View style={AddEntryStyle.feedbackRow}>
                <Ionicons name="checkmark-circle" size={14} color={colors.success} style={{ marginTop: 1 }} />
                <Text style={[AddEntryStyle.feedbackText, { color: colors.success }]}>
                  {errors.location ? 'Address entered manually' : 'Location ready'}
                </Text>
              </View>
            )}
          </View>

          {/* ── Hint ── */}
          {!form.imageUri && (
            <View style={[AddEntryStyle.hintCard, { backgroundColor: colors.primaryLight }]}>
              <Ionicons name="information-circle-outline" size={18} color={colors.primary} />
              <Text style={[AddEntryStyle.hintText, { color: colors.primary }]}>
                Take a photo and your address will be auto-detected using reverse geocoding. You can edit it manually too.
              </Text>
            </View>
          )}

          {errors.general && (
            <View style={[AddEntryStyle.hintCard, { backgroundColor: colors.dangerLight }]}>
              <Ionicons name="alert-circle-outline" size={18} color={colors.danger} />
              <Text style={[AddEntryStyle.hintText, { color: colors.danger }]}>{errors.general}</Text>
            </View>
          )}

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
          >
            {status === 'saving' ? (
              <ActivityIndicator size="small" color="#FFFFFF" />
            ) : (
              <>
                <Ionicons name="checkmark-circle" size={22} color={canSave ? '#FFFFFF' : colors.placeholder} />
                <Text style={[AddEntryStyle.saveButtonText, { color: canSave ? '#FFFFFF' : colors.placeholder }]}>
                  Save Memory
                </Text>
              </>
            )}
          </Pressable>

        </ScrollView>

        <LoadingOverlay visible={status === 'saving'} message="Saving your memory…" />
    </View>
  );
};

export default AddEntryScreen;