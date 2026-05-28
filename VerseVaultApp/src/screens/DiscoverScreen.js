import { useEffect, useState, useRef, useCallback } from 'react';
import {
  View, Text, ScrollView, TouchableOpacity,
  StyleSheet, TextInput, ActivityIndicator,
  Dimensions, Modal, Share
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradient } from 'expo-linear-gradient';
import { useFocusEffect } from '@react-navigation/native';
import * as Clipboard from 'expo-clipboard';
import * as Haptics from 'expo-haptics';
import { C, API, F, LANG_COLORS } from '../config';

const { width } = Dimensions.get('window');

const AI_FEATURES = [
  { id: 'generate', icon: 'create-outline', label: 'Generate', sub: 'Write a new poem', color: C.p3 },
  { id: 'analyze', icon: 'eye-outline', label: 'Analyze', sub: 'Break down a poem', color: C.teal },
  { id: 'translate', icon: 'language-outline', label: 'Translate', sub: 'Translate any verse', color: C.gold },
  { id: 'recommend', icon: 'heart-outline', label: 'Recommend', sub: 'Poems for your mood', color: C.rose },
  { id: 'archive', icon: 'journal-outline', label: 'Archive Q&A', sub: 'Ask the collection', color: '#8b5cf6' },
  { id: 'compare', icon: 'git-compare-outline', label: 'Compare Poets', sub: 'Contrast styles', color: '#10b981' },
  { id: 'writeStyle', icon: 'brush-outline', label: 'Write in Style', sub: 'Mimic a legendary master', color: '#ec4899' },
  { id: 'quoteFinder', icon: 'search-outline', label: 'Quote Finder', sub: 'Find quotes by idea', color: '#f59e0b' },
];

const PLACEHOLDER = {
  generate: 'e.g. a poem about longing and moonlight…',
  analyze: 'Paste the poem here…',
  translate: 'Paste Urdu, Persian or Punjabi text…',
  recommend: 'e.g. I feel nostalgic and melancholic…',
  archive: 'Ask about authors, meanings, history, or the collection...',
  compare: 'e.g. Ghalib vs Iqbal, or Rumi and Hafez...',
  writeStyle: 'e.g. Mirza Ghalib: a verse on human mortality...',
  quoteFinder: 'e.g. finding quietness in the midst of trouble...',
};

const LABEL = {
  generate: 'DESCRIBE YOUR POEM',
  analyze: 'PASTE A POEM',
  translate: 'PASTE TEXT TO TRANSLATE',
  recommend: 'DESCRIBE YOUR MOOD',
  archive: 'ASK THE ARCHIVE',
  compare: 'COMPARE POETS',
  writeStyle: 'MIMIC POET STYLE',
  quoteFinder: 'QUOTE FINDER KEYWORDS',
};

const BTN_LABEL = {
  generate: 'Generate Poem',
  analyze: 'Analyze',
  translate: 'Translate',
  recommend: 'Get Recommendations',
  archive: 'Ask Archive',
  compare: 'Compare Poets',
  writeStyle: 'Write Verse',
  quoteFinder: 'Search Quotes',
};

export default function DiscoverScreen({ route, navigation }) {
  const [themes, setThemes] = useState({});
  const [loading, setLoading] = useState(true);
  const [aiMode, setAiMode] = useState(null);
  const [input, setInput] = useState('');
  const [result, setResult] = useState('');
  const [aiLoading, setAiLoading] = useState(false);
  const [copiedResult, setCopiedResult] = useState(false);

  // Sub-navigation state
  const [browseTab, setBrowseTab] = useState('themes');
  const [authors, setAuthors] = useState([]);
  const [authorsLoading, setAuthorsLoading] = useState(true);
  const [selectedAuthor, setSelectedAuthor] = useState(null);
  const [bioVisible, setBioVisible] = useState(false);
  const [poetGrouping, setPoetGrouping] = useState('language'); // 'language' | 'era'

  // Dropdown UI selection states
  const [selectedPoet1, setSelectedPoet1] = useState('');
  const [selectedPoet2, setSelectedPoet2] = useState('');
  const [writeStylePoet, setWriteStylePoet] = useState('');
  const [showDropdown1, setShowDropdown1] = useState(false);
  const [showDropdown2, setShowDropdown2] = useState(false);
  const [showDropdownWrite, setShowDropdownWrite] = useState(false);

  // Proactively fetch all authors on load so they are ready for dropdown lists
  useEffect(() => {
    fetchAuthors();
  }, []);

  useEffect(() => { fetchThemes(); }, []);

  // Listen for navigation parameters to switch tab
  useEffect(() => {
    if (route?.params?.tab) {
      setBrowseTab(route.params.tab);
    }
  }, [route?.params?.tab]);

  // Lazy-load authors when tab changes to poets
  useEffect(() => {
    if (browseTab === 'poets' && authors.length === 0) {
      fetchAuthors();
    }
  }, [browseTab]);

  async function fetchThemes() {
    try {
      const res = await fetch(`${API}/api/themes`);
      const data = await res.json();
      setThemes(data);
    } catch (e) {
      console.log('themes error', e);
    } finally {
      setLoading(false);
    }
  }

  async function fetchAuthors() {
    setAuthorsLoading(true);
    try {
      const res = await fetch(`${API}/api/authors`);
      const data = await res.json();
      setAuthors(data);
    } catch (e) {
      console.log('authors error', e);
    } finally {
      setAuthorsLoading(false);
    }
  }

  const getPoetEra = (birthYear) => {
    if (!birthYear) return 'Historical Masters';
    if (birthYear < 1400) return 'Classical & Medieval Mystics (Pre-1400)';
    if (birthYear >= 1400 && birthYear < 1700) return 'Renaissance / Early Modern (1400–1700)';
    if (birthYear >= 1700 && birthYear < 1900) return 'Romantic & Golden Era (1700–1900)';
    return 'Modern & Contemporary (Post-1900)';
  };

  const getGroupedPoets = () => {
    const groups = {};
    authors.forEach(a => {
      const key = poetGrouping === 'language' ? a.language_name : getPoetEra(a.birth_year);
      if (!groups[key]) groups[key] = [];
      groups[key].push(a);
    });
    return Object.entries(groups).sort(([keyA], [keyB]) => keyA.localeCompare(keyB));
  };

  async function runAI() {
    const needsInput = aiMode !== 'compare' && aiMode !== 'writeStyle';
    if (needsInput && !input.trim()) return;
    setAiLoading(true);
    setResult('');
    try {
      let bodyPayload = { prompt: input };
      let endpointUrl = '/api/ai/generate';

      if (aiMode === 'analyze') {
        endpointUrl = '/api/ai/analyze';
        bodyPayload = { poem: input };
      } else if (aiMode === 'translate') {
        endpointUrl = '/api/ai/translate';
        bodyPayload = { text: input, to_lang: 'English' };
      } else if (aiMode === 'recommend') {
        endpointUrl = '/api/ai/recommend';
        bodyPayload = { mood: input, poems: [] };
      } else if (aiMode === 'archive') {
        endpointUrl = '/api/ai/archive';
        bodyPayload = { question: input };
      } else if (aiMode === 'compare') {
        endpointUrl = '/api/ai/compare';
        const p1 = selectedPoet1 || 'Ghalib';
        const p2 = selectedPoet2 || 'Iqbal';
        bodyPayload = { poets: `${p1} and ${p2}` };
      } else if (aiMode === 'writeStyle') {
        endpointUrl = '/api/ai/write-style';
        bodyPayload = { poet: writeStylePoet || 'Mirza Ghalib', prompt: input };
      } else if (aiMode === 'quoteFinder') {
        endpointUrl = '/api/ai/quote-finder';
        bodyPayload = { query: input };
      }

      const res = await fetch(`${API}${endpointUrl}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(bodyPayload),
      });
      const data = await res.json();
      setResult(data.result || data.error || 'No result');
    } catch (e) {
      setResult('Error: ' + e.message);
    } finally {
      setAiLoading(false);
    }
  }

  const copyResultToClipboard = async () => {
    if (!result) return;
    await Clipboard.setStringAsync(result);
    Haptics.selectionAsync();
    setCopiedResult(true);
    setTimeout(() => setCopiedResult(false), 2000);
  };

  const activeFeature = AI_FEATURES.find(f => f.id === aiMode);

  return (
    <View style={s.root}>
      {/* Ambient orbs */}
      <View style={s.orb1} />
      <View style={s.orb2} />

      {/* Floating Back Nav */}
      <View style={s.backNav}>
        <TouchableOpacity style={s.backBtn} onPress={() => navigation.goBack()} activeOpacity={0.7}>
          <View style={s.backChevronWrap}>
            <Ionicons name="chevron-back" size={14} color={C.p4} />
          </View>
          <Text style={s.backNavText}>VAULT</Text>
        </TouchableOpacity>
      </View>

      <ScrollView
        showsVerticalScrollIndicator={false}
        contentContainerStyle={s.content}
      >
        {/* ── Header ── */}
        <View style={s.header}>
          <Text style={s.eyebrow}>THE WORKSHOP</Text>
          <View style={s.headerRow}>
            <Text style={s.title}>Explore {'&'} Create</Text>
          </View>
          <Text style={s.subtitle}>
            AI-powered tools to generate, analyze, translate{'\n'}and discover poetry.
          </Text>
        </View>

        {/* ── AI Features Grid ── */}
        <View style={s.section}>
          <Text style={s.sectionEye}>✦ AI FEATURES</Text>
          <View style={s.aiGrid}>
            {AI_FEATURES.map(f => (
              <TouchableOpacity
                key={f.id}
                style={[
                  s.aiCard,
                  aiMode === f.id && { borderColor: f.color + '90', borderWidth: 1 },
                ]}
                onPress={() => {
                  setAiMode(f.id);
                  setInput('');
                  setResult('');
                }}
                activeOpacity={0.75}
              >
                <LinearGradient
                  colors={[f.color + '14', 'transparent']}
                  style={StyleSheet.absoluteFill}
                  start={{ x: 0, y: 0 }}
                  end={{ x: 1, y: 1 }}
                />
                {/* Active indicator dot */}
                {aiMode === f.id && (
                  <View style={[s.activeIndicator, { backgroundColor: f.color }]} />
                )}
                <View style={[s.aiIconWrap, { backgroundColor: f.color + '18' }]}>
                  <Ionicons name={f.icon} size={20} color={f.color} />
                </View>
                <Text style={[s.aiLabel, { color: f.color }]}>{f.label}</Text>
                <Text style={s.aiSub}>{f.sub}</Text>
              </TouchableOpacity>
            ))}
          </View>
        </View>

        {/* ── AI Input Panel ── */}
        {aiMode && (
          <View style={s.section}>
            <LinearGradient
              colors={[activeFeature.color + '08', 'transparent']}
              style={s.panelGlow}
              start={{ x: 0, y: 0 }}
              end={{ x: 0, y: 1 }}
            />
            <View style={[s.panelHeader, { borderLeftColor: activeFeature.color }]}>
              <Text style={[s.sectionEye, { color: activeFeature.color }]}>
                {LABEL[aiMode]}
              </Text>
            </View>
            {/* Dropdown selectors for Compare Poets */}
            {aiMode === 'compare' ? (
              <View style={{ gap: 12, marginBottom: 14 }}>
                {/* Poet 1 Dropdown */}
                <View style={{ zIndex: 30 }}>
                  <Text style={[s.sectionEye, { fontSize: 10, marginBottom: 6 }]}>FIRST POET</Text>
                  <TouchableOpacity
                    style={[s.aiInput, { minHeight: 48, justifyContent: 'center', marginBottom: 4 }]}
                    onPress={() => { setShowDropdown1(!showDropdown1); setShowDropdown2(false); }}
                  >
                    <Text style={{ color: selectedPoet1 ? C.text : C.text3, fontFamily: F.display }}>
                      {selectedPoet1 || 'Select First Poet'}
                    </Text>
                  </TouchableOpacity>
                  {showDropdown1 && (
                    <View style={s.dropdownCard}>
                      <ScrollView style={{ maxHeight: 160 }} nestedScrollEnabled>
                        {authors.map(a => (
                          <TouchableOpacity
                            key={a.author_id}
                            style={s.dropdownItem}
                            onPress={() => { setSelectedPoet1(a.name); setShowDropdown1(false); }}
                          >
                            <Text style={s.dropdownItemText}>{a.name}</Text>
                          </TouchableOpacity>
                        ))}
                      </ScrollView>
                    </View>
                  )}
                </View>

                {/* Poet 2 Dropdown */}
                <View style={{ zIndex: 20 }}>
                  <Text style={[s.sectionEye, { fontSize: 10, marginBottom: 6 }]}>SECOND POET</Text>
                  <TouchableOpacity
                    style={[s.aiInput, { minHeight: 48, justifyContent: 'center', marginBottom: 4 }]}
                    onPress={() => { setShowDropdown2(!showDropdown2); setShowDropdown1(false); }}
                  >
                    <Text style={{ color: selectedPoet2 ? C.text : C.text3, fontFamily: F.display }}>
                      {selectedPoet2 || 'Select Second Poet'}
                    </Text>
                  </TouchableOpacity>
                  {showDropdown2 && (
                    <View style={s.dropdownCard}>
                      <ScrollView style={{ maxHeight: 160 }} nestedScrollEnabled>
                        {authors.map(a => (
                          <TouchableOpacity
                            key={a.author_id}
                            style={s.dropdownItem}
                            onPress={() => { setSelectedPoet2(a.name); setShowDropdown2(false); }}
                          >
                            <Text style={s.dropdownItemText}>{a.name}</Text>
                          </TouchableOpacity>
                        ))}
                      </ScrollView>
                    </View>
                  )}
                </View>
              </View>
            ) : aiMode === 'writeStyle' ? (
              <View style={{ gap: 12, marginBottom: 14 }}>
                {/* Style Target Poet Dropdown */}
                <View style={{ zIndex: 30 }}>
                  <Text style={[s.sectionEye, { fontSize: 10, marginBottom: 6 }]}>TARGET POET STYLE</Text>
                  <TouchableOpacity
                    style={[s.aiInput, { minHeight: 48, justifyContent: 'center', marginBottom: 4 }]}
                    onPress={() => setShowDropdownWrite(!showDropdownWrite)}
                  >
                    <Text style={{ color: writeStylePoet ? C.text : C.text3, fontFamily: F.display }}>
                      {writeStylePoet || 'Select Legendary Poet'}
                    </Text>
                  </TouchableOpacity>
                  {showDropdownWrite && (
                    <View style={s.dropdownCard}>
                      <ScrollView style={{ maxHeight: 160 }} nestedScrollEnabled>
                        {authors.map(a => (
                          <TouchableOpacity
                            key={a.author_id}
                            style={s.dropdownItem}
                            onPress={() => { setWriteStylePoet(a.name); setShowDropdownWrite(false); }}
                          >
                            <Text style={s.dropdownItemText}>{a.name}</Text>
                          </TouchableOpacity>
                        ))}
                      </ScrollView>
                    </View>
                  )}
                </View>

                {/* Prompt Details */}
                <Text style={[s.sectionEye, { fontSize: 10, marginBottom: 6 }]}>POEM TOPIC / DESCRIPTION (OPTIONAL)</Text>
                <TextInput
                  style={[s.aiInput, { minHeight: 80 }]}
                  placeholder="e.g. human mortality and fate..."
                  placeholderTextColor={C.text3}
                  value={input}
                  onChangeText={setInput}
                  multiline
                  numberOfLines={3}
                  textAlignVertical="top"
                />
              </View>
            ) : (
              <TextInput
                style={s.aiInput}
                placeholder={PLACEHOLDER[aiMode]}
                placeholderTextColor={C.text3}
                value={input}
                onChangeText={setInput}
                multiline
                numberOfLines={4}
                textAlignVertical="top"
              />
            )}

            <TouchableOpacity
              style={[
                s.aiBtn,
                { backgroundColor: activeFeature.color + 'E6' },
                ((aiMode === 'compare' && (!selectedPoet1 || !selectedPoet2)) ||
                 (aiMode === 'writeStyle' && !writeStylePoet) ||
                 (aiMode !== 'compare' && aiMode !== 'writeStyle' && !input.trim())) && s.aiBtnDisabled,
              ]}
              onPress={runAI}
              disabled={
                aiMode === 'compare' ? (!selectedPoet1 || !selectedPoet2 || aiLoading) :
                aiMode === 'writeStyle' ? (!writeStylePoet || aiLoading) :
                (!input.trim() || aiLoading)
              }
              activeOpacity={0.8}
            >
              {aiLoading ? (
                <ActivityIndicator color="#fff" size="small" />
              ) : (
                <>
                  <Ionicons name="sparkles" size={15} color="#fff" />
                  <Text style={s.aiBtnText}>{BTN_LABEL[aiMode]}</Text>
                </>
              )}
            </TouchableOpacity>

            {/* Loading skeleton */}
            {aiLoading && (
              <View style={s.skeleton}>
                {[90, 75, 85, 60, 80].map((w, i) => (
                  <View key={i} style={[s.skelLine, { width: w + '%' }]} />
                ))}
              </View>
            )}

            {/* Result box */}
            {result ? (
              <View style={s.resultBox}>
                <LinearGradient
                  colors={[activeFeature.color + '10', 'transparent']}
                  style={StyleSheet.absoluteFill}
                  start={{ x: 0, y: 0 }}
                  end={{ x: 0, y: 1 }}
                />
                <View style={[s.resultTopLine, { backgroundColor: activeFeature.color }]} />
                <View style={s.resultHeaderRow}>
                  <Text style={s.resultLabel}>RESULT</Text>
                  <TouchableOpacity onPress={copyResultToClipboard} style={s.resultCopyBtn}>
                    <Ionicons 
                      name={copiedResult ? "checkmark-done-circle" : "copy-outline"} 
                      size={15} 
                      color={copiedResult ? C.teal : C.text2} 
                    />
                    <Text style={[s.resultCopyText, copiedResult && { color: C.teal }]}>
                      {copiedResult ? 'COPIED' : 'COPY'}
                    </Text>
                  </TouchableOpacity>
                </View>
                <Text style={s.resultText}>{result}</Text>
              </View>
            ) : null}
          </View>
        )}

        {/* ── Browse Sub-Tabs Selector ── */}
        <View style={s.section}>
          <View style={s.tabContainer}>
            <TouchableOpacity
              style={[s.tabBtn, browseTab === 'themes' && s.tabBtnActiveTheme]}
              onPress={() => setBrowseTab('themes')}
              activeOpacity={0.8}
            >
              <Ionicons
                name="leaf-outline"
                size={16}
                color={browseTab === 'themes' ? C.p3 : C.text3}
              />
              <Text style={[s.tabBtnText, browseTab === 'themes' && s.tabBtnTextActive]}>
                Themes
              </Text>
            </TouchableOpacity>

            <TouchableOpacity
              style={[s.tabBtn, browseTab === 'poets' && s.tabBtnActivePoet]}
              onPress={() => setBrowseTab('poets')}
              activeOpacity={0.8}
            >
              <Ionicons
                name="person-outline"
                size={16}
                color={browseTab === 'poets' ? C.teal : C.text3}
              />
              <Text style={[s.tabBtnText, browseTab === 'poets' && s.tabBtnTextActive]}>
                Poets
              </Text>
            </TouchableOpacity>
          </View>
        </View>

        {/* ── Conditionally Render Themes or Poets ── */}
        {browseTab === 'themes' ? (
          <View style={s.section}>
            <Text style={s.sectionEye}>✦ BROWSE BY THEME</Text>
            {loading ? (
              <ActivityIndicator color={C.p3} style={{ marginTop: 12 }} />
            ) : (
              Object.entries(themes).map(([category, items]) => (
                <View key={category} style={s.cluster}>
                  <Text style={s.clusterTitle}>{category.toUpperCase()} ({items.length})</Text>
                  <View style={s.clusterTags}>
                    {items.map(t => (
                      <TouchableOpacity
                        key={t.theme_id}
                        style={s.tag}
                        onPress={() => navigation.navigate('Poems', { filterTheme: t.theme_name })}
                        activeOpacity={0.75}
                      >
                        <Text style={s.tagText}>{t.theme_name}</Text>
                        <View style={s.tagCountBadge}>
                          <Text style={s.tagCount}>{t.poem_count}</Text>
                        </View>
                      </TouchableOpacity>
                    ))}
                  </View>
                </View>
              ))
            )}
          </View>
        ) : (
          <View style={s.section}>
            <Text style={s.sectionEye}>✦ BROWSE BY POET</Text>
            
            {/* Poet Grouping Toggle Selector */}
            <View style={s.groupingToggleContainer}>
              <View style={s.groupingToggle}>
                <TouchableOpacity
                  style={[s.groupingBtn, poetGrouping === 'language' && s.groupingBtnActive]}
                  onPress={() => setPoetGrouping('language')}
                  activeOpacity={0.8}
                >
                  <Text style={[s.groupingBtnText, poetGrouping === 'language' && s.groupingBtnTextActive]}>
                    Group by Language
                  </Text>
                </TouchableOpacity>
                <TouchableOpacity
                  style={[s.groupingBtn, poetGrouping === 'era' && s.groupingBtnActive]}
                  onPress={() => setPoetGrouping('era')}
                  activeOpacity={0.8}
                >
                  <Text style={[s.groupingBtnText, poetGrouping === 'era' && s.groupingBtnTextActive]}>
                    Group by Era
                  </Text>
                </TouchableOpacity>
              </View>
            </View>

            {authorsLoading ? (
              <ActivityIndicator color={C.teal} style={{ marginTop: 12 }} />
            ) : (
              <View style={s.poetGroupsContainer}>
                {getGroupedPoets().map(([groupTitle, list]) => (
                  <View key={groupTitle} style={s.poetGroupSection}>
                    <View style={s.groupHeader}>
                      <View style={s.groupHeaderLine} />
                      <Text style={s.groupHeaderTitle}>{groupTitle.toUpperCase()} ({list.length})</Text>
                    </View>
                    <View style={s.poetGrid}>
                      {list.map(a => {
                        const color = LANG_COLORS[a.language_name] || C.p3;
                        return (
                          <TouchableOpacity
                            key={a.author_id}
                            style={[s.poetCard, { borderLeftColor: color }]}
                            onPress={() => {
                              setSelectedAuthor(a);
                              setBioVisible(true);
                            }}
                            activeOpacity={0.75}
                          >
                            <LinearGradient
                              colors={[color + '12', 'transparent']}
                              style={StyleSheet.absoluteFill}
                              start={{ x: 0, y: 0 }}
                              end={{ x: 1, y: 1 }}
                            />
                            <View style={s.poetTextWrap}>
                              <View style={s.poetNameRow}>
                                <Text style={s.poetName} numberOfLines={1}>{a.name}</Text>
                                {a.native_name ? (
                                  <Text style={[s.poetNative, { color: color }]} numberOfLines={1}>
                                    {a.native_name}
                                  </Text>
                                ) : null}
                              </View>
                              <View style={s.poetMetaRow}>
                                <Text style={[s.poetMetaText, { color: color }]}>
                                  {a.language_name}
                                </Text>
                                <View style={s.metaDivider} />
                                <Text style={s.poetMetaText}>
                                  {a.poem_count} {a.poem_count === 1 ? 'Poem' : 'Poems'}
                                </Text>
                                {a.quote_count > 0 ? (
                                  <>
                                    <View style={s.metaDivider} />
                                    <Text style={s.poetMetaText}>
                                      {a.quote_count} {a.quote_count === 1 ? 'Quote' : 'Quotes'}
                                    </Text>
                                  </>
                                ) : null}
                              </View>
                            </View>
                            <Ionicons name="chevron-forward" size={14} color={C.text3} />
                          </TouchableOpacity>
                        );
                      })}
                    </View>
                  </View>
                ))}
              </View>
            )}
          </View>
        )}

        <View style={{ height: 40 }} />
      </ScrollView>

      {/* ── Poet Biography Modal ── */}
      {selectedAuthor && (
        <Modal
          visible={bioVisible}
          animationType="fade"
          transparent
          onRequestClose={() => setBioVisible(false)}
        >
          <View style={s.modalOverlay}>
            <View style={s.modalContainer}>
              <LinearGradient
                colors={['rgba(13,13,20,0.95)', 'rgba(7,7,11,0.99)']}
                style={StyleSheet.absoluteFill}
              />
              
              {/* Decorative Orb */}
              <View style={[s.modalOrb, {
                backgroundColor: (LANG_COLORS[selectedAuthor.language_name] || C.p3) + '08'
              }]} />

              {/* Modal Top Bar */}
              <View style={s.modalHeader}>
                <Text style={s.modalEyebrow}>AUTHOR BIOGRAPHY</Text>
                <TouchableOpacity
                  style={s.modalCloseBtn}
                  onPress={() => setBioVisible(false)}
                >
                  <Ionicons name="close" size={20} color={C.text} />
                </TouchableOpacity>
              </View>

              <ScrollView
                showsVerticalScrollIndicator={false}
                contentContainerStyle={s.modalScrollContent}
              >
                {/* Monogram Badge */}
                <View style={s.monogramContainer}>
                  <LinearGradient
                    colors={[
                      (LANG_COLORS[selectedAuthor.language_name] || C.p3) + '30',
                      'transparent'
                    ]}
                    style={StyleSheet.absoluteFill}
                    start={{ x: 0, y: 0 }}
                    end={{ x: 1, y: 1 }}
                  />
                  <Text style={[s.monogramText, {
                    color: LANG_COLORS[selectedAuthor.language_name] || C.p3
                  }]}>
                    {selectedAuthor.name.charAt(0)}
                  </Text>
                </View>

                {/* Author Info */}
                <Text style={s.modalAuthorName}>{selectedAuthor.name}</Text>
                {selectedAuthor.native_name ? (
                  <Text style={[s.modalAuthorNative, {
                    color: LANG_COLORS[selectedAuthor.language_name] || C.p3
                  }]}>
                    {selectedAuthor.native_name}
                  </Text>
                ) : null}

                {/* Era / Nationality Timeline */}
                <View style={s.timelineBadge}>
                  <Text style={s.timelineText}>
                    {selectedAuthor.nationality || 'Preserved'}
                    {selectedAuthor.birth_year ? `  •  ${selectedAuthor.birth_year}` : ''}
                    {selectedAuthor.death_year ? ` – ${selectedAuthor.death_year}` : ''}
                  </Text>
                </View>

                {/* Biography Text */}
                <View style={s.bioTextContainer}>
                  <Text style={s.bioText}>
                    {selectedAuthor.bio || "No biography is currently registered for this author. However, their works are beautifully preserved in the archive."}
                  </Text>
                </View>

                {/* Stats Summary */}
                <View style={s.modalStatsRow}>
                  <View style={s.modalStatItem}>
                    <Text style={s.modalStatNum}>{selectedAuthor.poem_count}</Text>
                    <Text style={s.modalStatLabel}>Poems</Text>
                  </View>
                  <View style={s.modalStatItem}>
                    <Text style={s.modalStatNum}>{selectedAuthor.quote_count || 0}</Text>
                    <Text style={s.modalStatLabel}>Quotes</Text>
                  </View>
                </View>

                {/* Exquisite Action Triggers to Explore Poet's Works */}
                <View style={s.modalActionsRow}>
                  <TouchableOpacity
                    style={[s.exploreActionBtn, { borderColor: (LANG_COLORS[selectedAuthor.language_name] || C.p3) + '60' }]}
                    activeOpacity={0.8}
                    onPress={() => {
                      setBioVisible(false);
                      navigation.navigate('Poems', { filterPoet: selectedAuthor.name });
                    }}
                  >
                    <Ionicons name="book-outline" size={14} color={LANG_COLORS[selectedAuthor.language_name] || C.p3} />
                    <Text style={[s.exploreActionBtnText, { color: LANG_COLORS[selectedAuthor.language_name] || C.p3 }]}>
                      ✦ EXPLORE POEMS
                    </Text>
                  </TouchableOpacity>

                  <TouchableOpacity
                    style={[s.exploreActionBtn, { borderColor: (LANG_COLORS[selectedAuthor.language_name] || C.p3) + '60' }]}
                    activeOpacity={0.8}
                    onPress={() => {
                      setBioVisible(false);
                      navigation.navigate('Quotes', { filterPoet: selectedAuthor.name });
                    }}
                  >
                    <Ionicons name="chatbubble-outline" size={14} color={LANG_COLORS[selectedAuthor.language_name] || C.p3} />
                    <Text style={[s.exploreActionBtnText, { color: LANG_COLORS[selectedAuthor.language_name] || C.p3 }]}>
                      ✦ EXPLORE QUOTES
                    </Text>
                  </TouchableOpacity>
                </View>

                <View style={{ height: 40 }} />
              </ScrollView>
            </View>
          </View>
        </Modal>
      )}
    </View>
  );
}

const s = StyleSheet.create({
  root: { flex: 1, backgroundColor: C.bg },
  content: { paddingBottom: 30 },

  backNav: {
    paddingTop: 52,
    paddingHorizontal: 22,
    paddingBottom: 4,
  },
  backBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    alignSelf: 'flex-start',
  },
  backChevronWrap: {
    width: 26,
    height: 26,
    borderRadius: 13,
    backgroundColor: 'rgba(167,139,250,0.08)',
    borderWidth: 0.5,
    borderColor: 'rgba(167,139,250,0.18)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  backNavText: {
    fontSize: 10,
    fontFamily: F.display,
    color: C.text3,
    letterSpacing: 0.15,
  },

  // Ambient orbs
  orb1: {
    position: 'absolute', width: 340, height: 340, borderRadius: 170,
    backgroundColor: 'rgba(109,40,217,0.06)', top: -80, right: -100,
  },
  orb2: {
    position: 'absolute', width: 220, height: 220, borderRadius: 110,
    backgroundColor: 'rgba(232,121,160,0.04)', top: 280, left: -80,
  },

  // Header
  header: {
    paddingTop: 10, paddingHorizontal: 24, paddingBottom: 24, overflow: 'hidden',
  },
  eyebrow: {
    fontSize: 9, letterSpacing: 0.28, color: C.p3, marginBottom: 10,
    fontFamily: F.display,
  },
  headerRow: {
    flexDirection: 'row', alignItems: 'flex-end', justifyContent: 'space-between',
    marginBottom: 10,
  },
  title: { fontSize: 32, color: C.text, fontFamily: F.serifLight },
  subtitle: {
    fontSize: 13, color: C.text3, fontFamily: F.display, lineHeight: 20,
  },

  // Section
  section: { paddingHorizontal: 24, marginBottom: 32, position: 'relative' },
  sectionEye: {
    fontSize: 9, letterSpacing: 0.28, color: C.text3, marginBottom: 16,
    fontFamily: F.display,
  },

  // AI Grid
  aiGrid: { flexDirection: 'row', flexWrap: 'wrap', gap: 10 },
  aiCard: {
    width: (width - 48 - 10) / 2,
    backgroundColor: C.bg2, borderRadius: 18,
    borderWidth: 0.5, borderColor: C.border,
    padding: 18, gap: 8, overflow: 'hidden',
    position: 'relative',
  },
  activeIndicator: {
    position: 'absolute', top: 10, right: 10,
    width: 6, height: 6, borderRadius: 3,
  },
  aiIconWrap: {
    width: 36, height: 36, borderRadius: 10,
    alignItems: 'center', justifyContent: 'center',
  },
  aiLabel: { fontSize: 15, fontFamily: F.display, letterSpacing: 0.08 },
  aiSub: { fontSize: 11, color: C.text3, fontFamily: F.display, lineHeight: 16 },

  // AI Input Panel
  panelGlow: { position: 'absolute', top: 0, left: 0, right: 0, height: 80 },
  panelHeader: { borderLeftWidth: 2, paddingLeft: 10, marginBottom: 12 },
  aiInput: {
    backgroundColor: C.bg2, borderRadius: 14, borderWidth: 0.5,
    borderColor: C.border, padding: 16, color: C.text,
    fontSize: 14, minHeight: 110, marginBottom: 14,
    fontFamily: F.display,
  },
  aiBtn: {
    flexDirection: 'row', alignItems: 'center', justifyContent: 'center',
    gap: 8, borderRadius: 14, paddingVertical: 14, paddingHorizontal: 20,
  },
  aiBtnDisabled: { opacity: 0.4 },
  aiBtnText: { color: '#fff', fontSize: 13, fontFamily: F.display, letterSpacing: 0.08 },

  // Skeleton
  skeleton: { marginTop: 16, gap: 10 },
  skelLine: { height: 11, backgroundColor: C.bg2, borderRadius: 6 },

  // Result
  resultBox: {
    marginTop: 16, backgroundColor: C.bg2, borderRadius: 16,
    borderWidth: 0.5, borderColor: C.border, padding: 20,
    overflow: 'hidden',
  },
  resultTopLine: { height: 1, marginBottom: 14, opacity: 0.6 },
  resultHeaderRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    marginBottom: 12,
  },
  resultLabel: {
    fontSize: 9, letterSpacing: 0.24, color: C.text3,
    fontFamily: F.display,
  },
  resultCopyBtn: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
    paddingVertical: 2,
    paddingHorizontal: 8,
    borderRadius: 8,
    backgroundColor: 'rgba(255,255,255,0.04)',
    borderWidth: 0.5,
    borderColor: C.border,
  },
  resultCopyText: {
    fontSize: 9,
    fontFamily: F.display,
    color: C.text3,
    letterSpacing: 0.1,
  },
  resultText: {
    color: C.text, fontSize: 14, fontFamily: F.serifLight, lineHeight: 26,
  },

  // Theme clusters
  cluster: { marginBottom: 20 },
  clusterTitle: {
    fontSize: 10, letterSpacing: 0.2, color: C.text2,
    fontFamily: F.display, marginBottom: 10,
  },
  clusterTags: { flexDirection: 'row', flexWrap: 'wrap', gap: 8 },
  tag: {
    flexDirection: 'row', alignItems: 'center', gap: 6,
    paddingHorizontal: 12, paddingVertical: 7, borderRadius: 20,
    backgroundColor: C.bg2, borderWidth: 0.5, borderColor: C.border,
  },
  tagText: { fontSize: 12, color: C.text2, fontFamily: F.display },
  tagCountBadge: {
    backgroundColor: 'rgba(109,40,217,0.15)', borderRadius: 8,
    paddingHorizontal: 5, paddingVertical: 1,
  },
  tagCount: { fontSize: 9, color: C.p4, fontFamily: F.display },

  // Tab selector styles
  tabContainer: {
    flexDirection: 'row',
    backgroundColor: C.bg2,
    borderRadius: 14,
    borderWidth: 0.5,
    borderColor: C.border,
    padding: 4,
  },
  tabBtn: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 6,
    paddingVertical: 10,
    borderRadius: 10,
  },
  tabBtnActiveTheme: {
    backgroundColor: 'rgba(167,139,250,0.12)',
    borderWidth: 0.5,
    borderColor: 'rgba(167,139,250,0.3)',
  },
  tabBtnActivePoet: {
    backgroundColor: 'rgba(45,212,191,0.12)',
    borderWidth: 0.5,
    borderColor: 'rgba(45,212,191,0.3)',
  },
  tabBtnText: {
    fontSize: 12,
    fontFamily: F.display,
    color: C.text3,
  },
  tabBtnTextActive: {
    color: C.text,
  },

  // Poet styles
  poetGrid: {
    gap: 10,
  },
  poetCard: {
    backgroundColor: C.bg2,
    borderRadius: 16,
    borderWidth: 0.5,
    borderColor: C.border,
    borderLeftWidth: 4,
    padding: 16,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    overflow: 'hidden',
    position: 'relative',
  },
  poetTextWrap: {
    flex: 1,
    gap: 6,
  },
  poetNameRow: {
    flexDirection: 'row',
    alignItems: 'baseline',
    gap: 8,
  },
  poetName: {
    fontSize: 16,
    fontFamily: F.display,
    color: C.text,
  },
  poetNative: {
    fontSize: 15,
    fontFamily: F.serif,
    opacity: 0.85,
  },
  poetMetaRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  poetMetaText: {
    fontSize: 11,
    fontFamily: F.display,
    color: C.text3,
  },
  metaDivider: {
    width: 3,
    height: 3,
    borderRadius: 1.5,
    backgroundColor: C.text3,
    opacity: 0.5,
  },

  // Modal styles
  modalOverlay: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.7)',
    justifyContent: 'flex-end',
  },
  modalContainer: {
    height: '80%',
    borderTopLeftRadius: 28,
    borderTopRightRadius: 28,
    borderWidth: 0.5,
    borderColor: C.border,
    overflow: 'hidden',
    position: 'relative',
  },
  modalOrb: {
    position: 'absolute',
    width: 300,
    height: 300,
    borderRadius: 150,
    top: -50,
    alignSelf: 'center',
  },
  modalHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: 24,
    paddingTop: 24,
    paddingBottom: 16,
    zIndex: 10,
  },
  modalEyebrow: {
    fontSize: 9,
    fontFamily: F.display,
    color: C.text3,
    letterSpacing: 0.2,
  },
  modalCloseBtn: {
    width: 32,
    height: 32,
    borderRadius: 16,
    backgroundColor: 'rgba(255,255,255,0.06)',
    alignItems: 'center',
    justifyContent: 'center',
  },
  modalScrollContent: {
    paddingHorizontal: 24,
    alignItems: 'center',
    paddingBottom: 40,
  },
  monogramContainer: {
    width: 72,
    height: 72,
    borderRadius: 36,
    alignItems: 'center',
    justifyContent: 'center',
    overflow: 'hidden',
    borderWidth: 0.5,
    borderColor: C.border,
    marginBottom: 20,
    marginTop: 10,
  },
  monogramText: {
    fontSize: 32,
    fontFamily: F.display,
  },
  modalAuthorName: {
    fontSize: 28,
    fontFamily: F.display,
    color: C.text,
    textAlign: 'center',
    marginBottom: 4,
  },
  modalAuthorNative: {
    fontSize: 22,
    fontFamily: F.serif,
    textAlign: 'center',
    marginBottom: 16,
  },
  timelineBadge: {
    backgroundColor: 'rgba(109,40,217,0.1)',
    borderWidth: 0.5,
    borderColor: C.border,
    borderRadius: 20,
    paddingHorizontal: 16,
    paddingVertical: 6,
    marginBottom: 24,
  },
  timelineText: {
    fontSize: 11,
    fontFamily: F.display,
    color: C.text2,
    letterSpacing: 0.04,
  },
  bioTextContainer: {
    width: '100%',
    padding: 20,
    backgroundColor: 'rgba(255,255,255,0.02)',
    borderRadius: 16,
    borderWidth: 0.5,
    borderColor: C.border,
    marginBottom: 24,
  },
  bioText: {
    fontSize: 15,
    fontFamily: F.serifLight,
    color: C.text2,
    lineHeight: 26,
    textAlign: 'justify',
  },
  modalStatsRow: {
    flexDirection: 'row',
    gap: 20,
    width: '100%',
  },
  modalStatItem: {
    flex: 1,
    backgroundColor: C.bg2,
    borderRadius: 14,
    borderWidth: 0.5,
    borderColor: C.border,
    paddingVertical: 14,
    alignItems: 'center',
    gap: 4,
  },
  modalStatNum: {
    fontSize: 20,
    fontFamily: F.display,
    color: C.text,
  },
  modalStatLabel: {
    fontSize: 10,
    fontFamily: F.display,
    color: C.text3,
  },
  groupingToggleContainer: {
    marginBottom: 16,
  },
  groupingToggle: {
    flexDirection: 'row',
    backgroundColor: C.bg2,
    borderRadius: 12,
    padding: 3,
    borderWidth: 0.5,
    borderColor: C.border,
  },
  groupingBtn: {
    flex: 1,
    paddingVertical: 8,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: 9,
  },
  groupingBtnActive: {
    backgroundColor: 'rgba(45,212,191,0.08)',
    borderWidth: 0.5,
    borderColor: 'rgba(45,212,191,0.25)',
  },
  groupingBtnText: {
    fontSize: 11,
    color: C.text3,
    fontFamily: F.display,
  },
  groupingBtnTextActive: {
    color: C.teal,
  },
  poetGroupsContainer: {
    gap: 24,
  },
  poetGroupSection: {
    gap: 12,
  },
  groupHeader: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
    marginTop: 4,
  },
  groupHeaderLine: {
    width: 8,
    height: 1,
    backgroundColor: C.teal,
  },
  groupHeaderTitle: {
    fontSize: 10,
    color: C.text2,
    fontFamily: F.display,
    letterSpacing: 0.1,
  },
  modalActionsRow: {
    flexDirection: 'row',
    gap: 12,
    width: '100%',
    marginTop: 20,
  },
  exploreActionBtn: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 8,
    backgroundColor: C.bg2,
    borderRadius: 14,
    borderWidth: 0.5,
    paddingVertical: 12,
  },
  exploreActionBtnText: {
    fontSize: 10,
    fontFamily: F.display,
    letterSpacing: 0.08,
  },
  dropdownCard: {
    backgroundColor: C.bg2,
    borderWidth: 0.5,
    borderColor: C.border,
    borderRadius: 14,
    marginTop: -8,
    marginBottom: 10,
    overflow: 'hidden',
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.2,
    shadowRadius: 5,
    elevation: 6,
  },
  dropdownItem: {
    paddingVertical: 12,
    paddingHorizontal: 16,
    borderBottomWidth: 0.5,
    borderBottomColor: C.border,
  },
  dropdownItemText: {
    fontSize: 13,
    color: C.text2,
    fontFamily: F.display,
  },
});