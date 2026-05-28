import { useEffect, useState, useCallback } from 'react';
import {
  View, Text, ScrollView, TouchableOpacity,
  StyleSheet, Dimensions
} from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { Ionicons } from '@expo/vector-icons';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { useFocusEffect } from '@react-navigation/native';
import { C, API, LANG_COLORS, F } from '../config';
import ZenReaderModal from '../components/ZenReaderModal';

const { width } = Dimensions.get('window');

export default function HomeScreen({ navigation }) {
  const [daily, setDaily]     = useState(null);
  const [random, setRandom]   = useState(null);
  const [loading, setLoading] = useState(true);
  const [quoteLoading, setQuoteLoading] = useState(false);
  const [poemLoading, setPoemLoading] = useState(false);
  const [poemCount, setPoemCount] = useState(null);
  const [quoteCount, setQuoteCount] = useState(null);

  // Reusable modal states
  const [selectedItem, setSelectedItem] = useState(null);
  const [modalType, setModalType] = useState('poem');
  const [modalVisible, setModalVisible] = useState(false);

  const [streak, setStreak] = useState(0);

  useFocusEffect(
    useCallback(() => {
      loadStreak();
    }, [])
  );

  async function loadStreak() {
    try {
      const stored = await AsyncStorage.getItem('vv_read_dates');
      const history = stored ? JSON.parse(stored) : [];
      if (!history.length) {
        setStreak(0);
        return;
      }
      const sorted = [...history].sort().reverse();
      let count = 0;
      const today = new Date();
      for (let i = 0; i < 365; i++) {
        const d = new Date(today);
        d.setDate(d.getDate() - i);
        const s = d.toISOString().slice(0,10);
        if (sorted.includes(s)) count++;
        else if (i > 0) break;
      }
      setStreak(count);
    } catch (e) {
      console.log('Error loading streak', e);
    }
  }

  useEffect(() => { fetchData(); }, []);

  async function fetchData() {
    setLoading(true);
    try {
      const [dRes, rRes, statsRes] = await Promise.all([
        fetch(`${API}/api/quotes/daily`),
        fetch(`${API}/api/poems/random`),
        fetch(`${API}/api/admin/stats`).catch(() => null),
      ]);
      setDaily(await dRes.json());
      setRandom(await rRes.json());
      if (statsRes && statsRes.ok) {
        const stats = await statsRes.json();
        setPoemCount(stats.total_poems || null);
        setQuoteCount(stats.total_quotes || null);
      }
    } catch(e) {
      console.log('fetch error', e);
    } finally {
      setLoading(false);
    }
  }

  async function fetchRandomQuote() {
    setQuoteLoading(true);
    try {
      const res = await fetch(`${API}/api/quotes/random`);
      const data = await res.json();
      if (data) setDaily(data);
    } catch (e) {
      console.log('quote error', e);
    } finally {
      setQuoteLoading(false);
    }
  }

  async function fetchRandomPoem() {
    setPoemLoading(true);
    try {
      const res = await fetch(`${API}/api/poems/random`);
      const data = await res.json();
      if (data) setRandom(data);
    } catch (e) {
      console.log('poem error', e);
    } finally {
      setPoemLoading(false);
    }
  }

  function SkeletonCard() {
    return (
      <View style={s.skeletonCard}>
        {[90,75,85,60,70].map((w,i) => (
          <View key={i} style={[s.skelLine, { width: w+'%' }]} />
        ))}
      </View>
    );
  }

  return (
    <View style={s.root}>
      <View style={s.orb1} />
      <View style={s.orb2} />
      <View style={s.orb3} />
      <LinearGradient
        colors={['rgba(109,40,217,0.5)', 'transparent']}
        style={s.topBorder}
        start={{ x:0.2, y:0 }}
        end={{ x:0.8, y:0 }}
      />

      <ScrollView
        style={s.scroll}
        contentContainerStyle={s.content}
        showsVerticalScrollIndicator={false}
      >
        {/* ── Hero ── */}
        <View style={s.hero}>
          <LinearGradient
            colors={['rgba(109,40,217,0.2)', 'transparent']}
            style={s.heroGlow}
          />
          <Text style={s.brandName}>VERSEVAULT</Text>
          <Text style={s.heroTagline}>
            Some words survive{'\n'}centuries.
          </Text>
          <Text style={s.heroSub}>A Multilingual Literary Archive</Text>
          <Text style={s.heroSubLine}>
            VerseVault preserves poetry, longing,{'\n'}philosophy and memory.
          </Text>
        </View>

        {/* ── Reading Streak Widget ── */}
        {streak > 0 ? (
          <View style={s.streakWidget}>
            <LinearGradient
              colors={['rgba(245,158,11,0.08)', 'transparent']}
              style={StyleSheet.absoluteFill}
              start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }}
            />
            <Text style={s.streakFire}>🔥</Text>
            <View style={s.streakTextContainer}>
              <Text style={s.streakTitle}>{streak} Day{streak !== 1 ? 's' : ''} Streak</Text>
              <Text style={s.streakSub}>You are keeping the flame of wisdom alive.</Text>
            </View>
          </View>
        ) : null}

        {/* ── The Archive 3x2 Grid Directory (Moved to Top) ── */}
        <View style={s.section}>
          <Text style={s.sectionEye}>✦ THE VAULT DIRECTORY</Text>
          <View style={s.statsGrid}>
            {[
              { label:'Poems',       icon:'book-outline',       color:C.p3,   sub: poemCount ? `${poemCount} Verses` : 'Classic Verses',     screen: 'Poems' },
              { label:'Quotes',      icon:'chatbubble-outline',  color:C.rose, sub: quoteCount ? `${quoteCount} Quotes` : 'Daily Wisdom',       screen: 'Quotes' },
              { label:'Poets',       icon:'person-outline',      color:C.teal, sub: 'Meet the Masters',      screen: 'Discover', params: { tab: 'poets' } },
              { label:'Themes',      icon:'leaf-outline',        color:C.gold, sub: 'Explore by Mood',       screen: 'Discover', params: { tab: 'themes' } },
              { label:'Workshop',    icon:'sparkles-outline',    color:C.p4,   sub: 'AI Creative Suite',     screen: 'Discover', params: { tab: 'generate' } },
              { label:'Favourites',  icon:'heart-outline',       color:C.rose, sub: 'Your Collection',       screen: 'Favourites' },
            ].map(({ label, icon, color, sub, screen, params }) => (
              <TouchableOpacity
                key={label}
                style={[s.statCard, { borderColor: color + '30' }]}
                onPress={() => navigation.navigate(screen, params)}
                activeOpacity={0.75}
              >
                <LinearGradient
                  colors={[color + '12', 'transparent']}
                  style={StyleSheet.absoluteFill}
                  start={{ x: 0, y: 0 }}
                  end={{ x: 1, y: 1 }}
                />
                <View style={[s.statIconWrap, { backgroundColor: color + '15' }]}>
                  <Ionicons name={icon} size={18} color={color} />
                </View>
                <View style={s.statTextWrap}>
                  <Text style={[s.statLabel, { color: C.text }]}>{label}</Text>
                  <Text style={s.statSub}>{sub}</Text>
                </View>
              </TouchableOpacity>
            ))}
          </View>
        </View>

        {/* ── Daily Quote ── */}
        <View style={s.section}>
          <View style={s.sectionRow}>
            <Text style={s.sectionEye}>✦ DAILY QUOTE</Text>
            <TouchableOpacity onPress={fetchRandomQuote} style={s.refreshBtn}>
              <Ionicons name="refresh" size={14} color={C.text3} />
              <Text style={s.refreshText}>Shuffle</Text>
            </TouchableOpacity>
          </View>
          
          {loading || quoteLoading ? <SkeletonCard /> : daily ? (
            <TouchableOpacity
              style={s.dailyCard}
              activeOpacity={0.8}
              onPress={() => {
                setSelectedItem(daily);
                setModalType('quote');
                setModalVisible(true);
              }}
            >
              <LinearGradient
                colors={['rgba(109,40,217,0.12)','rgba(109,40,217,0.02)']}
                style={StyleSheet.absoluteFill}
              />
              <LinearGradient
                colors={['transparent', LANG_COLORS[daily.language_name] || C.p3, 'transparent']}
                start={{ x:0, y:0 }} end={{ x:1, y:0 }}
                style={s.cardTopLine}
              />
              <View style={s.dailyTop}>
                <View style={[s.langDot, {
                  backgroundColor: LANG_COLORS[daily.language_name] || C.p3
                }]} />
                <Text style={[s.dailyLang, {
                  color: LANG_COLORS[daily.language_name] || C.p3
                }]}>{daily.language_name}</Text>
              </View>
              <Text style={s.qMark}>"</Text>
              <Text style={[
                s.dailyText,
                daily.direction === 'RTL' && s.rtl
              ]}>
                {daily.direction === 'RTL' && daily.original_text
                  ? daily.original_text
                  : daily.content}
              </Text>
              {daily.direction === 'RTL' && daily.content ? (
                <Text style={s.dailyTrans} numberOfLines={2}>
                  {daily.content}
                </Text>
              ) : null}
              <View style={s.dailyAttr}>
                <View style={s.attrLine} />
                <Text style={s.dailyAuthor}>{daily.author_name}</Text>
              </View>
            </TouchableOpacity>
          ) : (
            <Text style={s.errorText}>Could not load quote</Text>
          )}
        </View>

        {/* ── Random Poem ── */}
        <View style={s.section}>
          <View style={s.sectionRow}>
            <Text style={s.sectionEye}>✦ RANDOM POEM</Text>
            <TouchableOpacity onPress={fetchRandomPoem} style={s.refreshBtn}>
              <Ionicons name="refresh" size={14} color={C.text3} />
              <Text style={s.refreshText}>Shuffle</Text>
            </TouchableOpacity>
          </View>
          
          {loading || poemLoading ? <SkeletonCard /> : random ? (
            <TouchableOpacity
              style={s.poemCard}
              activeOpacity={0.8}
              onPress={() => {
                setSelectedItem(random);
                setModalType('poem');
                setModalVisible(true);
              }}
            >
              <View style={[s.poemAccent, {
                backgroundColor: LANG_COLORS[random.language_name] || C.p3
              }]} />
              <View style={s.poemBody}>
                <View style={s.poemTop}>
                  <View style={[s.langDot, {
                    backgroundColor: LANG_COLORS[random.language_name] || C.p3
                  }]} />
                  <Text style={[s.poemLang, {
                    color: LANG_COLORS[random.language_name] || C.p3
                  }]}>{random.language_name}</Text>
                  {random.era ? (
                    <Text style={s.poemEra}> · {random.era}</Text>
                  ) : null}
                  {random.poetic_form ? (
                    <Text style={s.poemEra}> · {random.poetic_form}</Text>
                  ) : null}
                </View>
                <Text style={s.poemTitle}>{random.title}</Text>
                <Text style={s.poemAuthor}>{random.author_name}</Text>
                <View style={s.excerptLines}>
                  {(random.direction === 'RTL' && random.original_text
                    ? random.original_text
                    : random.content || ''
                  ).split('\n').slice(0,4).map((line, i) => (
                    line.trim() ? (
                      <Text
                        key={i}
                        style={[s.excerptLine,
                          random.direction === 'RTL' && s.rtl
                        ]}
                      >
                        {line}
                      </Text>
                    ) : null
                  ))}
                </View>
              </View>
            </TouchableOpacity>
          ) : null}
        </View>

        <View style={{ height: 40 }} />
      </ScrollView>

      {/* Reusable Meditative Viewer Modal */}
      <ZenReaderModal
        visible={modalVisible}
        onClose={() => setModalVisible(false)}
        item={selectedItem}
        type={modalType}
      />
    </View>
  );
}

const s = StyleSheet.create({
  root:         { flex:1, backgroundColor:C.bg },

  orb1: {
    position:'absolute', width:320, height:320, borderRadius:160,
    backgroundColor:'rgba(109,40,217,0.06)', top:-100, right:-100,
  },
  orb2: {
    position:'absolute', width:240, height:240, borderRadius:120,
    backgroundColor:'rgba(232,121,160,0.04)', bottom:300, left:-80,
  },
  orb3: {
    position:'absolute', width:180, height:180, borderRadius:90,
    backgroundColor:'rgba(45,212,191,0.03)', bottom:100, right:-40,
  },

  topBorder:    {
    position:'absolute', top:0, left:0, right:0, height:1, zIndex:10,
  },

  scroll:       { flex:1 },
  content:      { paddingBottom:20 },

  // Hero
  hero:         { paddingTop:70, paddingHorizontal:24, paddingBottom:40, position:'relative' },
  heroGlow:     { position:'absolute', top:0, left:0, right:0, height:240 },
  brandName:    {
    fontSize:32, color:C.text, letterSpacing:0.18,
    fontFamily:F.display, marginBottom:16,
  },
  heroTagline:  {
    fontSize:42, color:C.text, lineHeight:50,
    fontFamily:F.serifLightItalic, marginBottom:14,
  },
  heroSub:      {
    fontSize:12, color:C.p4, letterSpacing:0.1,
    fontFamily:F.display, marginBottom:6,
  },
  heroSubLine:  {
    fontSize:14, color:C.text2, lineHeight:22,
    fontFamily:F.serifLightItalic,
  },

  // Section
  section:      { paddingHorizontal:24, marginBottom:32 },
  sectionEye:   {
    fontSize:9, letterSpacing:0.28, color:C.text3,
    fontFamily:F.display, marginBottom:16,
  },
  sectionRow:   {
    flexDirection:'row', alignItems:'center',
    justifyContent:'space-between', marginBottom:16,
  },
  refreshBtn:   { flexDirection:'row', alignItems:'center', gap:4 },
  refreshText:  { fontSize:11, color:C.text3, fontFamily:F.display },

  // Daily quote card
  dailyCard:    {
    borderRadius:20, padding:26, overflow:'hidden',
    borderWidth:0.5, borderColor:C.border2,
    backgroundColor:C.bg2,
  },
  cardTopLine:  { position:'absolute', top:0, left:0, right:0, height:1 },
  dailyTop:     { flexDirection:'row', alignItems:'center', gap:6, marginBottom:14 },
  langDot:      { width:7, height:7, borderRadius:4 },
  dailyLang:    { fontSize:10, letterSpacing:0.1, fontFamily:F.display },
  qMark:        {
    fontSize:52, color:C.p2, lineHeight:48,
    fontFamily:F.serifLight, opacity:0.5, marginBottom:4,
  },
  dailyText:    {
    fontSize:20, color:C.text, lineHeight:32,
    fontFamily:F.serifLight, marginBottom:10,
  },
  dailyTrans:   {
    fontSize:13, color:C.text3, lineHeight:20,
    fontFamily:F.serifLightItalic, marginBottom:16,
  },
  dailyAttr:    { flexDirection:'row', alignItems:'center', gap:10, marginTop:8 },
  attrLine:     { width:22, height:0.5, backgroundColor:C.p3, opacity:0.6 },
  dailyAuthor:  {
    fontSize:12, color:C.p4,
    fontFamily:F.display, letterSpacing:0.08,
  },

  // Poem card
  poemCard:     {
    backgroundColor:C.bg2, borderRadius:16,
    borderWidth:0.5, borderColor:C.border,
    flexDirection:'row', overflow:'hidden',
  },
  poemAccent:   { width:3 },
  poemBody:     { flex:1, padding:20 },
  poemTop:      { flexDirection:'row', alignItems:'center', gap:6, marginBottom:12 },
  poemLang:     { fontSize:10, letterSpacing:0.08, fontFamily:F.display },
  poemEra:      { fontSize:10, color:C.text3, fontFamily:F.display },
  poemTitle:    {
    fontSize:20, color:C.text,
    fontFamily:F.serifItalic, marginBottom:4, lineHeight:26,
  },
  poemAuthor:   {
    fontSize:11, color:C.p4,
    fontFamily:F.display, letterSpacing:0.08, marginBottom:14,
  },
  excerptLines: { gap:4 },
  excerptLine:  {
    fontSize:14, color:C.text2,
    fontFamily:F.serifLight, lineHeight:22,
  },

  // Archive stats
  statsGrid:    { flexDirection:'row', flexWrap:'wrap', gap:12 },
  statCard:     {
    width:          (width - 48 - 12) / 2,
    height:         74,
    backgroundColor: C.bg2,
    borderRadius:    16,
    borderWidth:     0.5,
    paddingVertical: 12,
    paddingHorizontal: 14,
    flexDirection:   'row',
    alignItems:      'center',
    gap:             10,
    overflow:        'hidden',
  },
  statIconWrap: {
    width:           34,
    height:          34,
    borderRadius:    10,
    alignItems:      'center',
    justifyContent:  'center',
  },
  statTextWrap: {
    flex:            1,
    justifyContent:  'center',
  },
  statLabel:    {
    fontSize:       13,
    fontFamily:     F.display,
    letterSpacing:  0.04,
  },
  statSub:      {
    fontSize:       11,
    fontFamily:     F.serifLightItalic,
    color:          C.text3,
    marginTop:      2,
  },

  // Skeleton
  skeletonCard: {
    backgroundColor:C.bg2, borderRadius:16, padding:24,
    borderWidth:0.5, borderColor:C.border, gap:10,
  },
  skelLine:     { height:12, backgroundColor:C.bg3, borderRadius:6 },

  // Misc
  rtl:          { textAlign:'right', writingDirection:'rtl' },
  errorText:    { color:C.text3, fontSize:13 },

  // Streak Widget
  streakWidget: {
    marginHorizontal: 24,
    marginBottom: 28,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 14,
    backgroundColor: C.bg2,
    borderWidth: 0.5,
    borderColor: 'rgba(245, 158, 11, 0.25)',
    borderRadius: 16,
    padding: 16,
    overflow: 'hidden',
    position: 'relative',
  },
  streakFire: {
    fontSize: 26,
  },
  streakTextContainer: {
    flex: 1,
    justifyContent: 'center',
  },
  streakTitle: {
    fontSize: 14.5,
    fontFamily: F.display,
    color: C.text,
  },
  streakSub: {
    fontSize: 11.5,
    fontFamily: F.serifLightItalic,
    color: C.text3,
    marginTop: 2,
  },
});