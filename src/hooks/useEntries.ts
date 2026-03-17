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

