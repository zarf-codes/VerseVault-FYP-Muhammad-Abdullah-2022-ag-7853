import { useEffect, useState, useCallback } from 'react';
import {
  View, Text, FlatList, TouchableOpacity,
  StyleSheet, Dimensions
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { useFocusEffect } from '@react-navigation/native';
import { LinearGradient } from 'expo-linear-gradient';
import { C, API, LANG_COLORS, F } from '../config';
import ZenReaderModal from '../components/ZenReaderModal';

const { width, height } = Dimensions.get('window');

export default function FavsScreen({ navigation }) {
  const [favPoems, setFavPoems]   = useState([]);
  const [favQuotes, setFavQuotes] = useState([]);
  const [tab, setTab]             = useState('poems');
  const [selected, setSelected]   = useState(null);
  const [modalVisible, setModalVisible] = useState(false);
  const [loading, setLoading]     = useState(true);

  useFocusEffect(
    useCallback(() => {
      loadFavs();
    }, [])
  );

  async function loadFavs() {
    try {
      const [pIds, qIds] = await Promise.all([
        AsyncStorage.getItem('fav_poems'),
        AsyncStorage.getItem('fav_quotes'),
      ]);
      const poemIds  = JSON.parse(pIds  || '[]');
      const quoteIds = JSON.parse(qIds  || '[]');

      const [pData, qData] = await Promise.all([
        Promise.all(
          poemIds.map(id => 
            fetch(`${API}/api/poems/${id}`)
              .then(r => r.ok ? r.json() : null)
              .catch(err => {
                console.log(`Error fetching poem ${id}:`, err);
                return null;
              })
          )
        ),
        Promise.all(
          quoteIds.map(id => 
            fetch(`${API}/api/quotes/${id}`)
              .then(r => r.ok ? r.json() : null)
              .catch(err => {
                console.log(`Error fetching quote ${id}:`, err);
                return null;
              })
          )
        ),
      ]);
      setFavPoems(pData.filter(p => p && p.poem_id && !p.error));
      setFavQuotes(qData.filter(q => q && q.quote_id && !q.error));
    } catch(e) {
      console.log('favs error', e);
    } finally {
      setLoading(false);
    }
  }

  async function removeFav(type, id) {
    const key  = type === 'poem' ? 'fav_poems' : 'fav_quotes';
    const curr = JSON.parse(await AsyncStorage.getItem(key) || '[]');
    const next = curr.filter(i => i !== id);
    await AsyncStorage.setItem(key, JSON.stringify(next));
    if (type === 'poem')  setFavPoems(favPoems.filter(p   => p.poem_id  !== id));
    else                  setFavQuotes(favQuotes.filter(q => q.quote_id !== id));
  }

  function renderPoem({ item: p }) {
    const color = LANG_COLORS[p.language_name] || C.p3;
    const isRTL = p.direction === 'RTL';
    const excerpt = (isRTL && p.original_text ? p.original_text : p.content || '')
      .split('\n').slice(0,3).join('\n');
    
    return (
      <TouchableOpacity
        style={[s.card, { borderLeftColor: color }]}
        onPress={() => { setSelected(p); setModalVisible(true); }}
        activeOpacity={0.8}
      >
        <LinearGradient
          colors={[color + '0c', 'transparent']}
          style={StyleSheet.absoluteFill}
          start={{ x: 0, y: 0 }}
          end={{ x: 1, y: 1 }}
        />
        <View style={s.cardTop}>
          <View style={s.langRow}>
            <View style={[s.dot, { backgroundColor: color }]} />
            <Text style={[s.langText, { color }]}>{p.language_name}</Text>
          </View>
          <TouchableOpacity onPress={() => removeFav('poem', p.poem_id)} style={s.heartBtn}>
            <Ionicons name="heart" size={18} color={C.rose} />
          </TouchableOpacity>
        </View>
        <Text style={s.title} numberOfLines={2}>{p.title}</Text>
        <Text style={s.author}>{p.author_name}</Text>
        <Text style={[s.excerpt, isRTL && s.rtl]} numberOfLines={3}>{excerpt}</Text>
      </TouchableOpacity>
    );
  }

  function renderQuote({ item: q }) {
    const color = LANG_COLORS[q.language_name] || C.p3;
    const isRTL = q.direction === 'RTL';
    
    return (
      <TouchableOpacity
        style={s.qCard}
        onPress={() => { setSelected(q); setModalVisible(true); }}
        activeOpacity={0.8}
      >
        <LinearGradient
          colors={[color + '0c', 'transparent']}
          style={StyleSheet.absoluteFill}
          start={{ x: 0, y: 0 }}
          end={{ x: 1, y: 1 }}
        />
        <View style={s.cardTop}>
          <View style={s.langRow}>
            <View style={[s.dot, { backgroundColor: color }]} />
            <Text style={[s.langText, { color }]}>{q.language_name}</Text>
          </View>
          <TouchableOpacity onPress={() => removeFav('quote', q.quote_id)} style={s.heartBtn}>
            <Ionicons name="heart" size={18} color={C.rose} />
          </TouchableOpacity>
        </View>
        <Text style={s.qMark}>"</Text>
        <Text style={[s.qText, isRTL && s.rtl]} numberOfLines={4}>
          {isRTL && q.original_text ? q.original_text : q.content}
        </Text>
        <View style={s.qAttr}>
          <View style={s.attrLine} />
          <Text style={s.qAuthor}>{q.author_name}</Text>
        </View>
      </TouchableOpacity>
    );
  }

  const isEmpty = tab === 'poems' ? favPoems.length === 0 : favQuotes.length === 0;

  return (
    <View style={s.root}>
      {/* Background orbs */}
      <View style={s.orb1} />
      <View style={s.orb2} />

      {/* Floating Back Nav + Header merged */}
      <View style={s.backNav}>
        <TouchableOpacity style={s.backBtn} onPress={() => navigation.goBack()} activeOpacity={0.7}>
          <View style={s.backChevronWrap}>
            <Ionicons name="chevron-back" size={14} color={C.p4} />
          </View>
          <Text style={s.backNavText}>VAULT</Text>
        </TouchableOpacity>
      </View>

      {/* Header */}
      <View style={s.header}>
        <Text style={s.eye}>SAVED ARCHIVE</Text>
        <Text style={s.subtitle}>Your Preserved Vault</Text>
      </View>

      {/* Glassmorphic Tabs Selector */}
      <View style={s.tabsContainer}>
        <View style={s.tabs}>
          <TouchableOpacity
            style={[s.tabBtn, tab === 'poems' && s.tabActive]}
            onPress={() => setTab('poems')}
            activeOpacity={0.8}
          >
            <Ionicons name="book-outline" size={15} color={tab === 'poems' ? C.p4 : C.text3} />
            <Text style={[s.tabText, tab === 'poems' && s.tabTextActive]}>
              Poems ({favPoems.length})
            </Text>
          </TouchableOpacity>

          <TouchableOpacity
            style={[s.tabBtn, tab === 'quotes' && s.tabActive]}
            onPress={() => setTab('quotes')}
            activeOpacity={0.8}
          >
            <Ionicons name="chatbubble-outline" size={15} color={tab === 'quotes' ? C.p4 : C.text3} />
            <Text style={[s.tabText, tab === 'quotes' && s.tabTextActive]}>
              Quotes ({favQuotes.length})
            </Text>
          </TouchableOpacity>
        </View>
      </View>

      {/* List / Empty Vault Illustration */}
      {isEmpty ? (
        <View style={s.emptyContainer}>
          <View style={s.emptyIllustration}>
            <LinearGradient
              colors={['rgba(109,40,217,0.12)', 'transparent']}
              style={StyleSheet.absoluteFill}
              start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }}
            />
            <Ionicons name="heart-dislike-outline" size={32} color={C.p3} />
          </View>
          <Text style={s.emptyTitle}>THE VAULT IS SILENT</Text>
          <Text style={s.emptyText}>
            You have not preserved any {tab === 'poems' ? 'poems' : 'quotes'} yet. Tap the heart icon while exploring to save them here forever.
          </Text>
        </View>
      ) : (
        <FlatList
          data={tab === 'poems' ? favPoems : favQuotes}
          keyExtractor={item => (item.poem_id || item.quote_id).toString()}
          renderItem={tab === 'poems' ? renderPoem : renderQuote}
          contentContainerStyle={s.list}
          showsVerticalScrollIndicator={false}
        />
      )}

      {/* Reusable Meditative Viewer Modal */}
      <ZenReaderModal
        visible={modalVisible}
        onClose={() => setModalVisible(false)}
        item={selected}
        type={tab === 'poems' ? 'poem' : 'quote'}
      />
    </View>
  );
}

const s = StyleSheet.create({
  root:         { flex:1, backgroundColor:C.bg },
  
  // Orbs
  orb1: {
    position: 'absolute', width: 300, height: 300, borderRadius: 150,
    backgroundColor: 'rgba(109,40,217,0.06)', top: -80, right: -80,
  },
  orb2: {
    position: 'absolute', width: 220, height: 220, borderRadius: 110,
    backgroundColor: 'rgba(232,121,160,0.03)', bottom: 200, left: -60,
  },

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

  // Header
  header:       { paddingTop:10, paddingHorizontal:24, paddingBottom:20, position:'relative', overflow:'hidden' },
  eye:          { fontSize:9, letterSpacing:0.24, color:C.text3, marginBottom:6, fontFamily:F.display },
  subtitle:     { fontSize:32, color:C.text, fontFamily:F.serifLight },

  // Tabs Selector Container
  tabsContainer: {
    paddingHorizontal: 24,
    marginBottom: 24,
  },
  tabs:         { 
    flexDirection:'row', 
    backgroundColor:C.bg2, 
    borderRadius:14, 
    padding:4,
    borderWidth:0.5, 
    borderColor:C.border 
  },
  tabBtn:       { 
    flex:1, 
    paddingVertical:10, 
    alignItems:'center', 
    justifyContent:'center',
    borderRadius:10,
    flexDirection:'row',
    gap:6
  },
  tabActive:    { 
    backgroundColor:'rgba(167,139,250,0.12)',
    borderWidth:0.5,
    borderColor:'rgba(167,139,250,0.25)'
  },
  tabText:      { fontSize:12, color:C.text3, fontFamily:F.display },
  tabTextActive:{ color:C.p4 },

  list:         { paddingHorizontal:24, paddingBottom:30, gap:14 },

  // Empty Vault Screen
  emptyContainer: { 
    flex:1, 
    alignItems:'center', 
    justifyContent:'center', 
    paddingHorizontal:32,
    paddingBottom: height * 0.1,
    gap: 16
  },
  emptyIllustration: {
    width: 68,
    height: 68,
    borderRadius: 34,
    alignItems: 'center',
    justifyContent: 'center',
    borderWidth: 0.5,
    borderColor: C.border,
    overflow: 'hidden',
    backgroundColor: C.bg2,
  },
  emptyTitle:   { fontSize:16, color:C.text2, fontFamily:F.display, letterSpacing:0.12 },
  emptyText:    { fontSize:13, color:C.text3, textAlign:'center',
                  lineHeight:22, fontFamily:F.serifLight },

  // Poem card
  card:         { backgroundColor:C.bg2, borderRadius:16, padding:18,
                  borderWidth:0.5, borderColor:C.border, borderLeftWidth:3, overflow:'hidden', position:'relative' },
  cardTop:      { flexDirection:'row', justifyContent:'space-between',
                  alignItems:'center', marginBottom:12, zIndex:2 },
  langRow:      { flexDirection:'row', alignItems:'center', gap:6 },
  dot:          { width:6, height:6, borderRadius:3 },
  langText:     { fontSize:10, letterSpacing:0.06, fontFamily:F.display },
  title:        { fontSize:19, color:C.text, fontFamily:F.serifItalic, marginBottom:4, zIndex:2 },
  author:       { fontSize:11, color:C.p4, marginBottom:12, letterSpacing:0.04, fontFamily:F.display, zIndex:2 },
  excerpt:      { fontSize:14, color:C.text2, lineHeight:22, fontFamily:F.serifLight, zIndex:2 },
  rtl:          { textAlign:'right', writingDirection:'rtl' },
  heartBtn:     { padding:4 },

  // Quote card
  qCard:        { backgroundColor:C.bg2, borderRadius:16, padding:20,
                  borderWidth:0.5, borderColor:C.border, overflow:'hidden', position:'relative' },
  qMark:        { fontSize:44, color:C.p2, lineHeight:34, opacity:0.5, marginBottom:2, fontFamily:F.serifLight },
  qText:        { fontSize:16, color:C.text, lineHeight:26, fontFamily:F.serifLight, marginBottom:14 },
  qAttr:        { flexDirection:'row', alignItems:'center', gap:8 },
  attrLine:     { width:18, height:0.5, backgroundColor:C.p3, opacity:0.5 },
  qAuthor:      { fontSize:11, color:C.p4, flex:1, fontFamily:F.display },
});