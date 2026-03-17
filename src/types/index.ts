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

