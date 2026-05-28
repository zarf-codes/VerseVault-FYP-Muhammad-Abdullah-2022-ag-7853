import { NavigationContainer } from '@react-navigation/native';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import { View, ActivityIndicator } from 'react-native';
import { C } from './src/config';
import useAppFonts from './src/hooks/useFonts';

import HomeScreen     from './src/screens/HomeScreen';
import PoemsScreen    from './src/screens/PoemsScreen';
import QuotesScreen   from './src/screens/QuotesScreen';
import DiscoverScreen from './src/screens/DiscoverScreen';
import FavsScreen     from './src/screens/FavsScreen';

const Stack = createNativeStackNavigator();

export default function App() {
  const fontsLoaded = useAppFonts();

  if (!fontsLoaded) {
    return (
      <View style={{ flex:1, backgroundColor:C.bg,
        alignItems:'center', justifyContent:'center' }}>
        <ActivityIndicator color={C.p3} size="large" />
      </View>
    );
  }

  return (
    <SafeAreaProvider>
      <NavigationContainer>
        <Stack.Navigator 
          screenOptions={{ 
            headerShown: false,
            animation: 'slide_from_right',
            animationDuration: 280,
            gestureEnabled: true,
            gestureDirection: 'horizontal',
          }}
        >
          <Stack.Screen name="Home"       component={HomeScreen} />
          <Stack.Screen name="Poems"      component={PoemsScreen} />
          <Stack.Screen name="Quotes"     component={QuotesScreen} />
          <Stack.Screen name="Discover"   component={DiscoverScreen} />
          <Stack.Screen name="Favourites" component={FavsScreen} />
        </Stack.Navigator>
      </NavigationContainer>
    </SafeAreaProvider>
  );
}