// src/components/LoadingOverlay/LoadingOverlayStyle.ts

import { StyleSheet } from 'react-native';

const LoadingOverlayStyle = StyleSheet.create({
  overlay: {
    position: 'absolute',
    top: 0, left: 0, right: 0, bottom: 0,
    alignItems: 'center',
    justifyContent: 'center',
    zIndex: 999,
    backgroundColor: 'rgba(0,0,0,0.55)',
  },
  box: {
    paddingHorizontal: 32,
    paddingVertical: 26,
    borderRadius: 24,
    alignItems: 'center',
    gap: 14,
    minWidth: 170,
    borderWidth: 1,
    shadowOffset: { width: 0, height: 12 },
    shadowOpacity: 0.25,
    shadowRadius: 24,
    elevation: 12,
  },
  message: {
    fontSize: 14,
    fontWeight: '600',
    textAlign: 'center',
  },
});

export default LoadingOverlayStyle;