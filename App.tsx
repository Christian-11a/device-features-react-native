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

