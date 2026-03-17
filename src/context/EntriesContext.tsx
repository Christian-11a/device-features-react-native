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

