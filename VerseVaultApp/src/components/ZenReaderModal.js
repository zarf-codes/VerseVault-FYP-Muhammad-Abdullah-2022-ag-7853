import { useEffect, useState, useRef, useCallback } from 'react';
import {
  View, Text, StyleSheet, Modal, ScrollView,
  TouchableOpacity, Dimensions, Share, Animated,
  Image, ActivityIndicator, TextInput
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradient } from 'expo-linear-gradient';
import * as Clipboard from 'expo-clipboard';
import * as Haptics from 'expo-haptics';
import { Audio } from 'expo-av';
import * as Speech from 'expo-speech';
import { C, F, LANG_COLORS, API } from '../config';
import AsyncStorage from '@react-native-async-storage/async-storage';

const { width, height } = Dimensions.get('window');

export default function ZenReaderModal({ visible, onClose, item, type = 'poem' }) {
  const [copied, setCopied] = useState(false);
  const [zenMode, setZenMode] = useState(false);
  const [scrollActive, setScrollActive] = useState(false);
  const [scrollSpeed, setScrollSpeed] = useState('slow'); // 'slow' | 'medium' | 'fast'
  const [fontSize, setFontSize] = useState(16);

  // Audio state
  const [sound, setSound] = useState(null);
  const [isPlaying, setIsPlaying] = useState(false);
  const [audioLoading, setAudioLoading] = useState(false);
  const [localSpeaking, setLocalSpeaking] = useState(false);

  // Art generation state
  const [artImage, setArtImage] = useState(null);
  const [artLoading, setArtLoading] = useState(false);

  // Memories state
  const [memories, setMemories] = useState([]);
  const [memoryText, setMemoryText] = useState('');
  const [showMemoryInput, setShowMemoryInput] = useState(false);

  // Track Reading Streak
  const trackReading = async () => {
    if (!item) return;
    try {
      const today = new Date().toISOString().slice(0, 10);
      const stored = await AsyncStorage.getItem('vv_read_dates');
      const history = stored ? JSON.parse(stored) : [];
      if (!history.includes(today)) {
        history.push(today);
        await AsyncStorage.setItem('vv_read_dates', JSON.stringify(history));
      }
    } catch (e) {
      console.log('Error tracking reading', e);
    }
  };

  // Load Memories
  const loadMemories = async () => {
    if (!item) return;
    try {
      const key = type === 'poem' ? `vv_memories_${item.poem_id}` : `vv_qmemories_${item.quote_id}`;
      const stored = await AsyncStorage.getItem(key);
      setMemories(stored ? JSON.parse(stored) : []);
    } catch (e) {
      console.log('Error loading memories', e);
    }
  };

  // Save Memory
  const saveMemory = async () => {
    if (!memoryText.trim() || !item) return;
    try {
      const key = type === 'poem' ? `vv_memories_${item.poem_id}` : `vv_qmemories_${item.quote_id}`;
      const newMemory = {
        text: memoryText.trim(),
        date: new Date().toLocaleDateString(),
      };
      const updated = [newMemory, ...memories];
      await AsyncStorage.setItem(key, JSON.stringify(updated));
      setMemories(updated);
      setMemoryText('');
      Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success);
    } catch (e) {
      console.log('Error saving memory', e);
    }
  };

  // Auto-scroll animation refs
  const scrollRef = useRef(null);
  const scrollOffset = useRef(0);
  const animationFrameId = useRef(null);
  
  // Ambient pulse animation
  const pulseAnim = useRef(new Animated.Value(0)).current;

  // Sync scroll position when user manually drags
  const handleScroll = (event) => {
    scrollOffset.current = event.nativeEvent.contentOffset.y;
  };

  // Pulse animation inside Zen mode
  useEffect(() => {
    if (zenMode) {
      Animated.loop(
        Animated.sequence([
          Animated.timing(pulseAnim, {
            toValue: 1,
            duration: 6000,
            useNativeDriver: true,
          }),
          Animated.timing(pulseAnim, {
            toValue: 0,
            duration: 6000,
            useNativeDriver: true,
          })
        ])
      ).start();
    } else {
      pulseAnim.setValue(0);
    }
  }, [zenMode]);

  // Meditative Auto-scroll Loop
  useEffect(() => {
    if (zenMode && scrollActive) {
      const increment = scrollSpeed === 'slow' ? 0.35 : scrollSpeed === 'medium' ? 0.7 : 1.3;
      
      const tick = () => {
        scrollOffset.current += increment;
        scrollRef.current?.scrollTo({ y: scrollOffset.current, animated: false });
        animationFrameId.current = requestAnimationFrame(tick);
      };
      
      animationFrameId.current = requestAnimationFrame(tick);
    } else {
      if (animationFrameId.current) {
        cancelAnimationFrame(animationFrameId.current);
      }
    }
    
    return () => {
      if (animationFrameId.current) {
        cancelAnimationFrame(animationFrameId.current);
      }
    };
  }, [zenMode, scrollActive, scrollSpeed]);

  // Reset audio & art when the selected item changes
  useEffect(() => {
    stopSound();
    setArtImage(null);
    setArtLoading(false);
    setMemoryText('');
    setShowMemoryInput(false);
    if (visible && item) {
      trackReading();
      loadMemories();
    }
  }, [item, visible]);

  // Clean up sound on unmount
  useEffect(() => {
    return () => {
      stopSound();
    };
  }, []);

  const stopSound = async () => {
    if (localSpeaking) {
      try {
        await Speech.stop();
      } catch (e) {}
      setLocalSpeaking(false);
      setIsPlaying(false);
    }

    if (sound) {
      try {
        await sound.stopAsync();
        await sound.unloadAsync();
      } catch (e) {
        console.log('Error unloading sound:', e);
      }
      setSound(null);
      setIsPlaying(false);
    }
  };

  const playPauseSound = async () => {
    if (localSpeaking) {
      try {
        await Speech.stop();
        setLocalSpeaking(false);
        setIsPlaying(false);
      } catch (e) {
        console.log('Error stopping local speech:', e);
      }
      return;
    }

    if (audioLoading) return;

    if (sound) {
      try {
        if (isPlaying) {
          await sound.pauseAsync();
          setIsPlaying(false);
        } else {
          await sound.playAsync();
          setIsPlaying(true);
        }
      } catch (err) {
        console.log('Audio playback control error:', err);
      }
      return;
    }

    // Load and play new sound
    setAudioLoading(true);
    Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
    try {
      const cleanContent = (item.original_text && item.direction === 'RTL' ? item.original_text : item.content || '');
      const textToSpeak = type === 'poem'
        ? `${item.title} by ${item.author_name}.\n\n${cleanContent}`
        : `"${cleanContent}" by ${item.author_name}`;

      const ttsUrl = `${API}/api/ai/tts?text=${encodeURIComponent(textToSpeak)}`;
      console.log('Synthesizing speech from URL:', ttsUrl);

      // Check if backend returns an error or fails
      const checkRes = await fetch(ttsUrl, { method: 'HEAD' });
      if (!checkRes.ok) {
        throw new Error(`Server TTS returned status ${checkRes.status}`);
      }

      const { sound: newSound } = await Audio.Sound.createAsync(
        { uri: ttsUrl },
        { shouldPlay: true },
        (status) => {
          if (status.didJustFinish) {
            setIsPlaying(false);
          }
        }
      );

      setSound(newSound);
      setIsPlaying(true);
    } catch (err) {
      console.log('Server TTS failed, falling back to local speech engine:', err);
      
      try {
        const cleanContent = (item.original_text && item.direction === 'RTL' ? item.original_text : item.content || '');
        const textToSpeak = type === 'poem'
          ? `${item.title} by ${item.author_name}.\n\n${cleanContent}`
          : `"${cleanContent}" by ${item.author_name}`;

        setLocalSpeaking(true);
        setIsPlaying(true);

        const langLocale = {
          'English': 'en',
          'Urdu': 'ur',
          'Persian': 'fa',
          'Punjabi': 'pa'
        }[item.language_name] || 'en';

        // ── Smart Voice Scanner Options ──
        let options = {
          language: langLocale,
          pitch: 0.93, // deep, warm pitch
          rate: 0.78,  // slow, reflective pacing
          onDone: () => {
            setLocalSpeaking(false);
            setIsPlaying(false);
          },
          onError: (e) => {
            console.log('Local speech error:', e);
            setLocalSpeaking(false);
            setIsPlaying(false);
          }
        };

        // Query the voices on the device
        try {
          const voices = await Speech.getVoicesAsync();
          if (voices && voices.length > 0) {
            // Priority 1: Search for specific premium deep/male English voices
            let selectedVoice = voices.find(v => 
              v.language.toLowerCase().startsWith(langLocale.toLowerCase()) && 
              (v.name.toLowerCase().includes('male') || 
               v.name.toLowerCase().includes('rjs') || // Google deep British male
               v.name.toLowerCase().includes('sfg') || // Google deep US male
               v.name.toLowerCase().includes('guy') || 
               v.name.toLowerCase().includes('premium') || 
               v.name.toLowerCase().includes('enhanced'))
            );

            // Priority 2: Fall back to any male voice in the correct language
            if (!selectedVoice) {
              selectedVoice = voices.find(v => 
                v.language.toLowerCase().startsWith(langLocale.toLowerCase()) && 
                v.name.toLowerCase().includes('male')
              );
            }

            // Priority 3: Fall back to any voice in the correct language
            if (!selectedVoice) {
              selectedVoice = voices.find(v => v.language.toLowerCase().startsWith(langLocale.toLowerCase()));
            }

            if (selectedVoice) {
              console.log('Selected premium system voice:', selectedVoice.name);
              options.voice = selectedVoice.name;
            }
          }
        } catch (scanErr) {
          console.log('Voice scanner error:', scanErr);
        }

        Speech.speak(textToSpeak, options);

      } catch (localErr) {
        console.log('Local speech engine completely failed:', localErr);
        setIsPlaying(false);
      }
    } finally {
      setAudioLoading(false);
    }
  };

  const generateArt = async () => {
    if (artLoading || artImage) return;

    setArtLoading(true);
    Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Medium);
    try {
      const cleanContent = (item.original_text && item.direction === 'RTL' ? item.original_text : item.content || '');
      const res = await fetch(`${API}/api/ai/image`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          title: item.title || "Words of Wisdom",
          author: item.author_name,
          language: item.language_name,
          theme: item.themes || item.theme || "Philosophy",
          lines: cleanContent
        })
      });
      const data = await res.json();
      if (data.image) {
        setArtImage(data.image);
      } else {
        console.log('Error generating art:', data.error);
      }
    } catch (err) {
      console.log('Art generation API error:', err);
    } finally {
      setArtLoading(false);
    }
  };

  // Handle closing modal
  const handleClose = () => {
    stopSound();
    setZenMode(false);
    setScrollActive(false);
    setCopied(false);
    scrollOffset.current = 0;
    onClose();
  };

  if (!item) return null;

  const color = LANG_COLORS[item.language_name] || C.p3;
  const isRTL = item.direction === 'RTL';
  
  // Content extraction
  const isPoem = type === 'poem';
  const displayTitle = isPoem ? item.title : 'Words of Wisdom';
  const displayContent = isPoem 
    ? (item.original_text && item.direction === 'RTL' ? item.original_text : item.content || '') 
    : (item.original_text && item.direction === 'RTL' ? item.original_text : item.content || '');
  const displayTranslation = isPoem ? item.translated_text : (item.direction === 'RTL' ? item.content : null);

  // Copy to clipboard with selection haptic tick
  const copyToClipboard = async () => {
    const textToCopy = isPoem 
      ? `"${item.title}"\n— ${item.author_name}\n\n${displayContent}\n\n${displayTranslation ? `Translation:\n${displayTranslation}\n\n` : ''}via VerseVault`
      : `"${displayContent}"\n— ${item.author_name}\n\nvia VerseVault`;
    
    await Clipboard.setStringAsync(textToCopy);
    Haptics.selectionAsync(); // Mechanical haptic selection feedback
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  // Share functionality
  const shareItem = async () => {
    const textToShare = isPoem 
      ? `"${item.title}"\n— ${item.author_name}\n\n${displayContent.split('\n').slice(0,6).join('\n')}...\n\nvia VerseVault`
      : `"${displayContent}"\n— ${item.author_name}\n\nvia VerseVault`;
    
    await Share.share({ message: textToShare });
  };

  const orbScale = pulseAnim.interpolate({
    inputRange: [0, 1],
    outputRange: [1, 1.25],
  });

  const orbOpacity = pulseAnim.interpolate({
    inputRange: [0, 1],
    outputRange: [0.015, 0.04],
  });

  return (
    <Modal
      visible={visible}
      animationType="slide"
      transparent={zenMode}
      onRequestClose={handleClose}
    >
      <View style={[styles.container, zenMode && styles.zenContainer]}>
        
        {/* Ambient pulsing orb in Zen mode */}
        {zenMode && (
          <Animated.View style={[
            styles.zenOrb,
            {
              backgroundColor: color,
              transform: [{ scale: orbScale }],
              opacity: orbOpacity
            }
          ]} />
        )}

        {/* ── HEADER ── */}
        <View style={[styles.header, zenMode && styles.zenHeader]}>
          {!zenMode ? (
            <>
              <TouchableOpacity style={styles.closeBtn} onPress={handleClose}>
                <Ionicons name="close" size={24} color={C.text} />
              </TouchableOpacity>
              <View style={styles.headerTitleWrap}>
                <View style={[styles.langDot, { backgroundColor: color }]} />
                <Text style={[styles.headerLang, { color }]}>
                  {item.language_name}
                  {isPoem && item.era ? ` · ${item.era}` : ''}
                </Text>
              </View>
              <View style={styles.headerActions}>
                <TouchableOpacity 
                  style={[styles.actionBtn, styles.zenBtn]} 
                  onPress={() => { setZenMode(true); setScrollActive(true); }}
                >
                  <Ionicons name="eye-outline" size={19} color={C.p3} />
                  <Text style={styles.zenBtnText}>ZEN</Text>
                </TouchableOpacity>
              </View>
            </>
          ) : (
            // Zen Mode Minimal Header Controls
            <View style={styles.zenControls}>
              <TouchableOpacity style={styles.zenExitBtnIcon} onPress={() => setZenMode(false)}>
                <Ionicons name="close" size={18} color={C.text2} />
              </TouchableOpacity>

              <View style={styles.zenControlsRight}>
                {/* TTS Audio Recitation Button */}
                <TouchableOpacity 
                  style={[styles.zenRoundBtn, isPlaying && styles.zenRoundBtnActive]} 
                  onPress={playPauseSound}
                >
                  {audioLoading ? (
                    <ActivityIndicator size="small" color={C.teal} style={{ width: 14, height: 14 }} />
                  ) : (
                    <Ionicons 
                      name={isPlaying ? "volume-high" : "volume-medium-outline"} 
                      size={14} 
                      color={isPlaying ? C.teal : C.text2} 
                    />
                  )}
                </TouchableOpacity>

                {/* Scroll Toggle */}
                <TouchableOpacity 
                  style={[styles.zenRoundBtn, scrollActive && styles.zenRoundBtnActive]} 
                  onPress={() => setScrollActive(!scrollActive)}
                >
                  <Ionicons name={scrollActive ? "pause" : "play"} size={14} color={scrollActive ? C.teal : C.text2} />
                </TouchableOpacity>

                {/* Speed Selector */}
                {scrollActive && (
                  <TouchableOpacity 
                    style={styles.zenRoundBtn} 
                    onPress={() => {
                      setScrollSpeed(prev => prev === 'slow' ? 'medium' : prev === 'medium' ? 'fast' : 'slow');
                    }}
                  >
                    <Text style={styles.speedText}>
                      {scrollSpeed === 'slow' ? '1x' : scrollSpeed === 'medium' ? '2x' : '3x'}
                    </Text>
                  </TouchableOpacity>
                )}

                {/* Font Size Group Capsule */}
                <View style={styles.fontSizerGroup}>
                  <TouchableOpacity 
                    style={styles.fontSizerHalf} 
                    onPress={() => setFontSize(prev => prev > 13 ? prev - 1.5 : 13)}
                    activeOpacity={0.7}
                  >
                    <Text style={styles.fontSizerTextSymbol}>a</Text>
                  </TouchableOpacity>
                  <View style={styles.fontSizerDivider} />
                  <TouchableOpacity 
                    style={styles.fontSizerHalf} 
                    onPress={() => setFontSize(prev => prev < 24 ? prev + 1.5 : 24)}
                    activeOpacity={0.7}
                  >
                    <Text style={[styles.fontSizerTextSymbol, { fontSize: 13, fontWeight: '600' }]}>A</Text>
                  </TouchableOpacity>
                </View>
              </View>
            </View>
          )}
        </View>

        {/* ── CONTENT BODY ── */}
        <ScrollView
          ref={scrollRef}
          style={styles.scroll}
          contentContainerStyle={[
            styles.scrollContent, 
            zenMode && styles.zenScrollContent,
            !isPoem && styles.quoteCentered
          ]}
          showsVerticalScrollIndicator={false}
          onScroll={handleScroll}
          scrollEventThrottle={16}
        >
          {/* Zen tap-to-pause area overlay */}
          {zenMode && (
            <TouchableOpacity 
              activeOpacity={1} 
              style={StyleSheet.absoluteFill} 
              onPress={() => setScrollActive(!scrollActive)} 
            />
          )}

          {!zenMode ? (
            <>
              {/* Title Section */}
              <View style={styles.titleSection}>
                <LinearGradient
                  colors={[color + '18', 'transparent']}
                  style={styles.modalGradient}
                />
                <Text style={styles.titleText}>{displayTitle}</Text>
                <View style={styles.authorRow}>
                  <View style={styles.authorLine} />
                  <Text style={styles.authorText}>{item.author_name}</Text>
                </View>
              </View>

              {/* Verses / Content */}
              <View style={styles.verseSection}>
                {displayContent.split('\n\n').map((stanza, idx) => (
                  <View key={idx} style={styles.stanza}>
                    {stanza.split('\n').map((line, lIdx) => (
                      <Text 
                        key={lIdx} 
                        style={[
                          styles.verseLine, 
                          isRTL && styles.rtlLine,
                          { color: C.text }
                        ]}
                      >
                        {line}
                      </Text>
                    ))}
                  </View>
                ))}
              </View>

              {/* Translation Block */}
              {displayTranslation ? (
                <View style={styles.transSection}>
                  <View style={styles.transHeader}>
                    <Text style={styles.transHeaderEye}>✦ ENGLISH TRANSLATION</Text>
                  </View>
                  {displayTranslation.split('\n\n').map((stanza, idx) => (
                    <View key={idx} style={styles.stanza}>
                      {stanza.split('\n').map((line, lIdx) => (
                        <Text key={lIdx} style={styles.transLine}>
                          {line}
                        </Text>
                      ))}
                    </View>
                  ))}
                </View>
              ) : null}

              {/* AI Inspired Artwork */}
              <View style={styles.artSection}>
                <Text style={styles.artSectionEye}>✦ AI INSPIRED VISUAL ART</Text>
                
                {artImage ? (
                  <View style={styles.artContainer}>
                    <Image source={{ uri: artImage }} style={styles.artImage} resizeMode="cover" />
                    <LinearGradient
                      colors={['transparent', 'rgba(7,7,11,0.9)']}
                      style={StyleSheet.absoluteFill}
                    />
                    <Text style={styles.artCaption}>Generated art inspired by "{displayTitle}"</Text>
                  </View>
                ) : (
                  <TouchableOpacity 
                    style={styles.artGenerateBtn} 
                    onPress={generateArt} 
                    disabled={artLoading}
                    activeOpacity={0.8}
                  >
                    <LinearGradient
                      colors={['rgba(109,40,217,0.12)', 'transparent']}
                      style={StyleSheet.absoluteFill}
                      start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }}
                    />
                    {artLoading ? (
                      <ActivityIndicator size="small" color={C.p4} />
                    ) : (
                      <>
                        <Ionicons name="sparkles-outline" size={16} color={C.p4} style={{ marginRight: 6 }} />
                        <Text style={styles.artGenerateText}>GENERATE VISUAL ART</Text>
                      </>
                    )}
                  </TouchableOpacity>
                )}
              </View>

              {/* Poetic Form Description Card */}
              {isPoem && item.poetic_form ? (
                <View style={[styles.bioSection, { borderTopWidth: 0, marginTop: 4, marginBottom: 12 }]}>
                  <Text style={styles.bioEyebrow}>✦ POETIC STYLE & FORM: {item.poetic_form.toUpperCase()}</Text>
                  <View style={{ backgroundColor: 'rgba(109,40,217,0.03)', borderWidth: 0.5, borderColor: C.border, borderRadius: 12, padding: 14, marginTop: 4 }}>
                    <Text style={[styles.bioText, { fontSize: 13.5 }]}>
                      {{
                        'Sonnet': 'A 14-line poem written in iambic pentameter, employing a strict rhyme scheme (such as Shakespearean or Petrarchan) to explore a thematic volta (turn) of thought.',
                        'Ghazal': 'A classical Arabic/Persian poetic form consisting of syntactically and grammatically complete autonomous couplets sharing a common refrain (radif) and rhyme (qafia).',
                        'Nazm': 'A major genre of Urdu/Persian poetry written in descriptive or narrative form, characterized by a singular controlling theme that is developed logically throughout the verse.',
                        'Rubai': 'A classical Persian quatrain form consisting of four lines with an AABA rhyming scheme, popularized by Omar Khayyam for expressing philosophical meditations.',
                        'Free Verse': 'A modern poetic form that does not use consistent meter patterns, rhyme, or any musical rhythm, matching instead the natural cadences of normal speech.',
                        'Couplet': 'A pair of successive lines of verse, typically rhyming and of the same length, forming a complete autonomous thought or unit.'
                      }[item.poetic_form] || `A classical form of poetry defined by its rhythmic structure, local rhyming patterns, and historical place in ${item.language_name || 'traditional'} literature.`}
                    </Text>
                  </View>
                </View>
              ) : null}

              {/* Remind Me Of Section */}
              <View style={styles.memoriesSection}>
                <View style={styles.memoriesHeader}>
                  <Text style={styles.memoriesEyebrow}>✦ THIS {isPoem ? 'POEM' : 'QUOTE'} REMINDS ME OF…</Text>
                  <TouchableOpacity 
                    onPress={() => {
                      Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
                      setShowMemoryInput(!showMemoryInput);
                    }}
                    style={styles.addMemoryBtn}
                  >
                    <Ionicons 
                      name={showMemoryInput ? "close" : "add-circle-outline"} 
                      size={18} 
                      color={C.p3} 
                    />
                  </TouchableOpacity>
                </View>

                {showMemoryInput && (
                  <View style={styles.memoryInputContainer}>
                    <TextInput
                      style={styles.memoryInput}
                      placeholder="Share a memory, place, or feeling this brings to mind…"
                      placeholderTextColor={C.text3}
                      value={memoryText}
                      onChangeText={setMemoryText}
                      multiline
                    />
                    <TouchableOpacity 
                      style={styles.memorySaveBtn} 
                      onPress={saveMemory}
                      activeOpacity={0.8}
                    >
                      <LinearGradient
                        colors={['#7c3aed', '#e879a0']}
                        style={StyleSheet.absoluteFill}
                        start={{ x: 0, y: 0 }} end={{ x: 1, y: 0 }}
                      />
                      <Text style={styles.memorySaveBtnText}>Share Memory →</Text>
                    </TouchableOpacity>
                  </View>
                )}

                {memories.map((m, idx) => (
                  <View key={idx} style={styles.memoryCard}>
                    <Text style={styles.memoryText}>"{m.text}"</Text>
                    <Text style={styles.memoryDate}>{m.date}</Text>
                  </View>
                ))}
              </View>

              {/* Author bio segment if present */}
              {item.author_bio ? (
                <View style={styles.bioSection}>
                  <Text style={styles.bioEyebrow}>✦ ABOUT THE AUTHOR</Text>
                  <Text style={styles.bioText}>{item.author_bio}</Text>
                </View>
              ) : null}

              {/* Bottom Sticky Action Panel */}
              <View style={styles.bottomBarContainer}>
                <TouchableOpacity 
                  style={[styles.bottomBarBtn, copied && styles.bottomBarBtnActive]} 
                  onPress={copyToClipboard}
                  activeOpacity={0.7}
                >
                  <Ionicons 
                    name={copied ? "checkmark-done-circle" : "copy-outline"} 
                    size={16} 
                    color={copied ? C.teal : C.text2} 
                  />
                  <Text style={[styles.bottomBarBtnText, copied && { color: C.teal }]}>
                    {copied ? 'Copied to Vault' : 'Copy Verse'}
                  </Text>
                </TouchableOpacity>

                <TouchableOpacity 
                  style={styles.bottomBarBtn} 
                  onPress={shareItem}
                  activeOpacity={0.7}
                >
                  <Ionicons name="share-outline" size={16} color={C.text2} />
                  <Text style={styles.bottomBarBtnText}>Share Verse</Text>
                </TouchableOpacity>
              </View>

              <View style={{ height: 60 }} />
            </>
          ) : (
            // ── Zen Mode Immersive Visuals ──
            <View style={styles.zenContentContainer}>
              {isPoem && <Text style={[styles.zenTitle, { color: color + 'bf' }]}>{item.title}</Text>}
              <Text style={styles.zenAuthor}>{item.author_name}</Text>
              
              <View style={styles.zenVerseContainer}>
                {displayContent.split('\n\n').map((stanza, idx) => (
                  <View key={idx} style={styles.zenStanza}>
                    {stanza.split('\n').map((line, lIdx) => (
                      <Text 
                        key={lIdx} 
                        style={[
                          styles.zenLine, 
                          isRTL && styles.rtlLine,
                          { fontSize: fontSize, color: C.p4 }
                        ]}
                      >
                        {line}
                      </Text>
                    ))}
                  </View>
                ))}
              </View>

              {displayTranslation ? (
                <View style={styles.zenTransContainer}>
                  <View style={styles.zenTransLineDivider} />
                  {displayTranslation.split('\n\n').map((stanza, idx) => (
                    <View key={idx} style={styles.zenStanza}>
                      {stanza.split('\n').map((line, lIdx) => (
                        <Text 
                          key={lIdx} 
                          style={[
                            styles.zenTransLine, 
                            { fontSize: fontSize - 2 }
                          ]}
                        >
                          {line}
                        </Text>
                      ))}
                    </View>
                  ))}
                </View>
              ) : null}

              {/* Zen scrolling visual buffer so text can scroll off screen bottom */}
              <View style={{ height: height * 0.45 }} />
            </View>
          )}
        </ScrollView>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: C.bg,
  },
  zenContainer: {
    backgroundColor: '#000000',
  },
  scroll: {
    flex: 1,
  },
  scrollContent: {
    paddingHorizontal: 24,
    paddingTop: 20,
  },
  zenScrollContent: {
    paddingHorizontal: 32,
    paddingTop: height * 0.15,
  },
  quoteCentered: {
    justifyContent: 'center',
    minHeight: height * 0.7,
  },

  // Header
  header: {
    paddingTop: 54,
    paddingHorizontal: 20,
    paddingBottom: 16,
    flexDirection: 'row',
    alignItems: 'center',
    borderBottomWidth: 0.5,
    borderBottomColor: C.border,
    zIndex: 10,
  },
  zenHeader: {
    borderBottomWidth: 0,
    backgroundColor: 'rgba(0,0,0,0.85)',
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
  },
  closeBtn: {
    padding: 4,
    marginRight: 8,
  },
  headerTitleWrap: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  langDot: {
    width: 8,
    height: 8,
    borderRadius: 4,
  },
  headerLang: {
    fontSize: 11,
    letterSpacing: 0.1,
    fontFamily: F.display,
  },
  headerEra: {
    fontSize: 11,
    color: C.text3,
    fontFamily: F.display,
  },
  headerActions: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
  },
  actionBtn: {
    padding: 8,
    alignItems: 'center',
    justifyContent: 'center',
  },
  zenBtn: {
    flexDirection: 'row',
    gap: 4,
    backgroundColor: 'rgba(109,40,217,0.14)',
    borderWidth: 0.5,
    borderColor: C.border2,
    borderRadius: 12,
    paddingHorizontal: 10,
    paddingVertical: 5,
    marginLeft: 6,
  },
  zenBtnText: {
    fontSize: 9,
    fontFamily: F.display,
    color: C.p4,
    letterSpacing: 0.08,
  },

  // Zen Mode Controls
  zenControls: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    width: '100%',
  },
  zenExitBtnIcon: {
    width: 32,
    height: 32,
    borderRadius: 16,
    backgroundColor: 'rgba(255,255,255,0.06)',
    borderWidth: 0.5,
    borderColor: 'rgba(255,255,255,0.1)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  zenControlsRight: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  zenRoundBtn: {
    width: 32,
    height: 32,
    borderRadius: 16,
    backgroundColor: 'rgba(255,255,255,0.06)',
    borderWidth: 0.5,
    borderColor: 'rgba(255,255,255,0.1)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  zenRoundBtnActive: {
    backgroundColor: 'rgba(45,212,191,0.1)',
    borderColor: 'rgba(45,212,191,0.25)',
  },
  speedText: {
    fontSize: 10,
    fontFamily: F.display,
    color: C.text2,
    fontWeight: '600',
  },
  fontSizerGroup: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: 'rgba(255,255,255,0.06)',
    borderWidth: 0.5,
    borderColor: 'rgba(255,255,255,0.1)',
    borderRadius: 16,
    height: 32,
    overflow: 'hidden',
  },
  fontSizerHalf: {
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 12,
    height: '100%',
  },
  fontSizerDivider: {
    width: 0.5,
    height: 16,
    backgroundColor: 'rgba(255,255,255,0.12)',
  },
  fontSizerTextSymbol: {
    fontSize: 10.5,
    fontFamily: F.serifLight,
    color: C.text2,
  },

  // Title Section
  titleSection: {
    borderRadius: 20,
    padding: 24,
    backgroundColor: C.bg2,
    borderWidth: 0.5,
    borderColor: C.border,
    marginBottom: 28,
    position: 'relative',
    overflow: 'hidden',
  },
  modalGradient: {
    ...StyleSheet.absoluteFillObject,
  },
  titleText: {
    fontSize: 26,
    color: C.text,
    fontFamily: F.serifItalic,
    lineHeight: 34,
    marginBottom: 8,
  },
  authorRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  authorLine: {
    width: 16,
    height: 0.5,
    backgroundColor: C.p3,
  },
  authorText: {
    fontSize: 13,
    color: C.p4,
    fontFamily: F.display,
    letterSpacing: 0.08,
  },

  // Verse Section
  verseSection: {
    paddingHorizontal: 8,
    marginBottom: 24,
  },
  stanza: {
    marginBottom: 28,
    gap: 4,
  },
  verseLine: {
    fontSize: 17,
    fontFamily: F.serifLight,
    lineHeight: 28,
  },
  rtlLine: {
    textAlign: 'right',
    writingDirection: 'rtl',
  },

  // Translation Section
  transSection: {
    backgroundColor: 'rgba(109,40,217,0.02)',
    borderRadius: 20,
    padding: 24,
    borderWidth: 0.5,
    borderColor: C.border,
    marginBottom: 24,
  },
  transHeader: {
    borderLeftWidth: 1.5,
    borderLeftColor: C.p3,
    paddingLeft: 8,
    marginBottom: 16,
  },
  transHeaderEye: {
    fontSize: 11,
    fontFamily: F.display,
    color: C.p4,
    letterSpacing: 0.2,
  },
  transLine: {
    fontSize: 16,
    fontFamily: F.serifLightItalic,
    lineHeight: 26,
    color: C.text2,
  },

  // Art Section
  artSection: {
    marginBottom: 28,
  },
  artSectionEye: {
    fontSize: 11,
    fontFamily: F.display,
    color: C.text3,
    letterSpacing: 0.2,
    marginBottom: 12,
  },
  artContainer: {
    width: '100%',
    height: 280,
    borderRadius: 20,
    overflow: 'hidden',
    borderWidth: 0.5,
    borderColor: C.border,
    justifyContent: 'flex-end',
    position: 'relative',
  },
  artImage: {
    ...StyleSheet.absoluteFillObject,
  },
  artCaption: {
    fontSize: 13,
    fontFamily: F.serifLightItalic,
    color: C.text,
    padding: 16,
    zIndex: 10,
  },
  artGenerateBtn: {
    width: '100%',
    height: 120,
    borderRadius: 20,
    borderWidth: 0.5,
    borderColor: C.border,
    alignItems: 'center',
    justifyContent: 'center',
    flexDirection: 'row',
    overflow: 'hidden',
    backgroundColor: C.bg2,
  },
  artGenerateText: {
    fontSize: 11,
    fontFamily: F.display,
    color: C.p4,
    letterSpacing: 0.1,
  },

  // Bio Section
  bioSection: {
    borderTopWidth: 0.5,
    borderTopColor: C.border,
    paddingTop: 24,
    marginTop: 8,
  },
  bioEyebrow: {
    fontSize: 11,
    fontFamily: F.display,
    color: C.text3,
    letterSpacing: 0.2,
    marginBottom: 12,
  },
  bioText: {
    fontSize: 15,
    fontFamily: F.serifLight,
    color: C.text2,
    lineHeight: 25,
    textAlign: 'justify',
  },

  // Zen Mode Ambient Orbs
  zenOrb: {
    position: 'absolute',
    width: width * 0.9,
    height: width * 0.9,
    borderRadius: width * 0.45,
    alignSelf: 'center',
    top: height * 0.2,
    zIndex: 0,
  },

  // Zen Mode Typography
  zenContentContainer: {
    alignItems: 'center',
    width: '100%',
    zIndex: 5,
  },
  zenTitle: {
    fontSize: 28,
    fontFamily: F.serifLightItalic,
    textAlign: 'center',
    marginBottom: 10,
    lineHeight: 38,
    paddingHorizontal: 16,
  },
  zenAuthor: {
    fontSize: 14,
    fontFamily: F.display,
    color: C.text3,
    letterSpacing: 0.16,
    textAlign: 'center',
    marginBottom: 44,
  },
  zenVerseContainer: {
    alignItems: 'center',
    width: '100%',
    marginVertical: 10,
  },
  zenStanza: {
    marginBottom: 34,
    gap: 8,
    width: '100%',
    alignItems: 'center',
  },
  zenLine: {
    fontFamily: F.serifLight,
    textAlign: 'center',
    lineHeight: 34,
  },
  zenTransContainer: {
    width: '100%',
    alignItems: 'center',
    marginTop: 20,
  },
  zenTransLineDivider: {
    width: 24,
    height: 0.5,
    backgroundColor: C.text3,
    opacity: 0.5,
    marginBottom: 32,
  },
  zenTransLine: {
    fontFamily: F.serifLightItalic,
    color: C.text3,
    textAlign: 'center',
    lineHeight: 30,
  },

  // Bottom action bar styles
  bottomBarContainer: {
    flexDirection: 'row',
    gap: 12,
    marginTop: 28,
    marginBottom: 8,
  },
  bottomBarBtn: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    backgroundColor: C.bg2,
    borderWidth: 0.5,
    borderColor: C.border,
    borderRadius: 14,
    paddingVertical: 12,
  },
  bottomBarBtnActive: {
    borderColor: C.teal + '40',
    backgroundColor: 'rgba(45,212,191,0.06)',
  },
  bottomBarBtnText: {
    fontSize: 12,
    fontFamily: F.display,
    color: C.text2,
  },
  memoriesSection: {
    borderTopWidth: 0.5,
    borderTopColor: C.border,
    paddingTop: 24,
    marginTop: 20,
    marginBottom: 12,
  },
  memoriesHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    marginBottom: 16,
  },
  memoriesEyebrow: {
    fontSize: 11,
    fontFamily: F.display,
    color: C.text3,
    letterSpacing: 0.2,
  },
  addMemoryBtn: {
    padding: 4,
  },
  memoryInputContainer: {
    backgroundColor: C.bg2,
    borderWidth: 0.5,
    borderColor: C.border,
    borderRadius: 16,
    padding: 14,
    marginBottom: 16,
  },
  memoryInput: {
    color: C.text,
    fontSize: 14,
    fontFamily: F.serif,
    minHeight: 60,
    textAlignVertical: 'top',
    marginBottom: 12,
  },
  memorySaveBtn: {
    width: '100%',
    height: 38,
    borderRadius: 19,
    alignItems: 'center',
    justifyContent: 'center',
    overflow: 'hidden',
  },
  memorySaveBtnText: {
    color: '#ffffff',
    fontSize: 11,
    fontFamily: F.display,
    letterSpacing: 0.08,
  },
  memoryCard: {
    backgroundColor: 'rgba(255, 255, 255, 0.015)',
    borderWidth: 0.5,
    borderColor: 'rgba(167, 139, 250, 0.08)',
    borderRadius: 14,
    padding: 16,
    marginBottom: 12,
  },
  memoryText: {
    color: C.text,
    fontSize: 14.5,
    fontFamily: F.serifItalic,
    lineHeight: 22,
  },
  memoryDate: {
    color: C.text3,
    fontSize: 10,
    fontFamily: F.display,
    marginTop: 8,
    letterSpacing: 0.04,
  },
});