import { useEffect, useState, useCallback } from 'react';
import {
  View, Text, FlatList, TouchableOpacity,
  StyleSheet, TextInput, ActivityIndicator, ScrollView
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradient } from 'expo-linear-gradient';
import AsyncStorage from '@react-native-async-storage/async-storage';
import { useFocusEffect } from '@react-navigation/native';
import { C, API, LANG_COLORS, F } from '../config';
import ZenReaderModal from '../components/ZenReaderModal';

const LANGS = ['All', 'English', 'Urdu', 'Persian', 'Punjabi'];

export default function QuotesScreen({ route, navigation }) {
  const [quotes, setQuotes] = useState([]);
  const [filtered, setFiltered] = useState([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [lang, setLang] = useState('All');
  const [selected, setSelected] = useState(null);
  const [modalVisible, setModalVisible] = useState(false);
  const [favs, setFavs] = useState(new Set());

  useEffect(() => { fetchQuotes(); }, []);
  useEffect(() => { applyFilters(); }, [quotes, search, lang, route?.params]);

  useFocusEffect(
    useCallback(() => {
      loadFavs();
    }, [])
  );

  async function fetchQuotes() {
    try {
      const res = await fetch(`${API}/api/quotes`);
      const data = await res.json();
      setQuotes(data);
    } catch (e) {
      console.log('quotes error', e);
    } finally {
      setLoading(false);
    }
  }

  async function loadFavs() {
    try {
      const stored = await AsyncStorage.getItem('fav_quotes');
      if (stored) setFavs(new Set(JSON.parse(stored)));
    } catch (e) { }
  }

  async function toggleFav(id) {
    const next = new Set(favs);
    if (next.has(id)) next.delete(id);
    else next.add(id);
    setFavs(next);
    await AsyncStorage.setItem('fav_quotes', JSON.stringify([...next]));
  }

  async function shareQuote(q) {
    const text = q.original_text && q.direction === 'RTL'
      ? `"${q.original_text}"\n\nTranslation:\n"${q.content}"`
      : `"${q.content}"`;
    await Share.share({
      message: `${text}\n— ${q.author_name}\n\nvia VerseVault`,
    });
  }

  function applyFilters() {
    let list = [...quotes];
    const filterPoet = route?.params?.filterPoet;
    const filterTheme = route?.params?.filterTheme;

    if (lang !== 'All') list = list.filter(q => q.language_name === lang);
    if (filterPoet) {
      list = list.filter(q => q.author_name === filterPoet);
    }
    if (filterTheme) {
      list = list.filter(q => q.theme && q.theme.toLowerCase().includes(filterTheme.toLowerCase()));
    }
    if (search.trim()) {
      list = list.filter(q =>
        (q.content || '').toLowerCase().includes(search.toLowerCase()) ||
        (q.author_name || '').toLowerCase().includes(search.toLowerCase()) ||
        (q.theme && q.theme.toLowerCase().includes(search.toLowerCase()))
      );
    }
    setFiltered(list);
  }

  function renderCard({ item: q, index }) {
    const color = LANG_COLORS[q.language_name] || C.p3;
    const isRTL = q.direction === 'RTL';
    const isFav = favs.has(q.quote_id);

    return (
      <TouchableOpacity
        style={[s.card, { borderLeftColor: color }]}
        onPress={() => { setSelected(q); setModalVisible(true); }}
        activeOpacity={0.8}
      >
        <LinearGradient
          colors={[color + '0a', 'transparent']}
          style={StyleSheet.absoluteFill}
          start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }}
        />
        <View style={s.cardTop}>
          <View style={s.langRow}>
            <View style={[s.dot, { backgroundColor: color }]} />
            <Text style={[s.langText, { color }]}>{q.language_name}</Text>
          </View>
          <TouchableOpacity
            onPress={() => toggleFav(q.quote_id)}
            style={s.favBtn}
            hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }}
          >
            <Ionicons
              name={isFav ? 'heart' : 'heart-outline'}
              size={18}
              color={isFav ? C.rose : C.text3}
            />
          </TouchableOpacity>
        </View>

        <Text style={s.qMark}>"</Text>
        {isRTL && q.original_text ? (
          <>
            <Text style={[s.qText, s.rtl]} numberOfLines={4}>
              {q.original_text}
            </Text>
            <Text style={s.qTrans} numberOfLines={2}>{q.content}</Text>
          </>
        ) : (
          <Text style={s.qText} numberOfLines={4}>{q.content}</Text>
        )}

        {q.theme ? (
          <View style={s.themes}>
            {q.theme.split(',').slice(0, 2).map((t, idx) => (
              <View key={idx} style={s.theme}>
                <Text style={s.themeText}>{t.trim()}</Text>
              </View>
            ))}
          </View>
        ) : null}

        <View style={s.attr}>
          <View style={s.attrLine} />
          <Text style={s.attrAuthor}>{q.author_name}</Text>
        </View>
      </TouchableOpacity>
    );
  }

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
        <Text style={s.headerEye}>THE ARCHIVE</Text>
        <View style={s.headerRow}>
          <Text style={s.headerTitle}>Quotes</Text>
          <Text style={s.count}>{filtered.length}</Text>
        </View>
      </View>

      {/* Search */}
      <View style={s.searchWrap}>
        <Ionicons name="search" size={15} color={C.text3} style={s.searchIcon} />
        <TextInput
          style={s.searchInput}
          placeholder="Search quotes or poets…"
          placeholderTextColor={C.text3}
          value={search}
          onChangeText={setSearch}
        />
        {search ? (
          <TouchableOpacity onPress={() => setSearch('')}>
            <Ionicons name="close-circle" size={16} color={C.text3} />
          </TouchableOpacity>
        ) : null}
      </View>

      {/* Active Filter Badges */}
      {(route?.params?.filterPoet || route?.params?.filterTheme) ? (
        <View style={s.activeFilters}>
          {route.params.filterPoet ? (
            <View style={s.filterBadge}>
              <Ionicons name="person" size={11} color={C.teal} />
              <Text style={s.filterBadgeText}>Poet: {route.params.filterPoet}</Text>
              <TouchableOpacity onPress={() => navigation.setParams({ filterPoet: null })}>
                <Ionicons name="close-circle" size={13} color={C.text3} />
              </TouchableOpacity>
            </View>
          ) : null}
          {route.params.filterTheme ? (
            <View style={s.filterBadge}>
              <Ionicons name="leaf" size={11} color={C.gold} />
              <Text style={s.filterBadgeText}>Theme: {route.params.filterTheme}</Text>
              <TouchableOpacity onPress={() => navigation.setParams({ filterTheme: null })}>
                <Ionicons name="close-circle" size={13} color={C.text3} />
              </TouchableOpacity>
            </View>
          ) : null}
        </View>
      ) : null}

      {/* Language chips */}
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        style={s.chipsScroll}
        contentContainerStyle={s.chips}
      >
        {LANGS.map(l => (
          <TouchableOpacity
            key={l}
            style={[s.chip, lang === l && s.chipActive]}
            onPress={() => setLang(l)}
          >
            {l !== 'All' && (
              <View style={[s.chipDot, { backgroundColor: LANG_COLORS[l] || C.p3 }]} />
            )}
            <Text style={[s.chipText, lang === l && s.chipTextActive]}>{l}</Text>
          </TouchableOpacity>
        ))}
      </ScrollView>

      {/* List */}
      {loading ? (
        <View style={s.loader}>
          <ActivityIndicator color={C.p3} size="large" />
        </View>
      ) : (
        <FlatList
          data={filtered}
          keyExtractor={(q, idx) => (q.quote_id || idx).toString()}
          renderItem={renderCard}
          contentContainerStyle={s.list}
          showsVerticalScrollIndicator={false}
          ListEmptyComponent={
            <View style={s.empty}>
              <Text style={s.emptyIcon}>◇</Text>
              <Text style={s.emptyTitle}>No quotes found</Text>
              <Text style={s.emptyText}>Try adjusting your filters</Text>
            </View>
          }
        />
      )}

      {/* Reusable Meditative Viewer Modal */}
      <ZenReaderModal
        visible={modalVisible}
        onClose={() => setModalVisible(false)}
        item={selected}
        type="quote"
      />
    </View>
  );
}

const s = StyleSheet.create({
  root: { flex: 1, backgroundColor: C.bg },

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

  orb1: {
    position: 'absolute', width: 280, height: 280, borderRadius: 140,
    backgroundColor: 'rgba(109,40,217,0.05)', top: -60, right: -80,
  },
  orb2: {
    position: 'absolute', width: 200, height: 200, borderRadius: 100,
    backgroundColor: 'rgba(232,121,160,0.03)', bottom: 200, left: -60,
  },

  // Header
  header: {
    paddingTop: 10, paddingHorizontal: 24, paddingBottom: 16,
    overflow: 'hidden',
  },
  headerEye: {
    fontSize: 9, letterSpacing: 0.28, color: C.text3,
    fontFamily: F.display, marginBottom: 6,
  },
  headerRow: { flexDirection: 'row', alignItems: 'flex-end', justifyContent: 'space-between' },
  headerTitle: { fontSize: 32, color: C.text, fontFamily: F.serifLight },
  count: {
    fontSize: 13, color: C.text3, fontFamily: F.display,
    marginBottom: 4,
  },

  // Search
  searchWrap: {
    marginHorizontal: 24, marginBottom: 14, flexDirection: 'row',
    alignItems: 'center', backgroundColor: C.bg2, borderRadius: 14,
    borderWidth: 0.5, borderColor: C.border, paddingHorizontal: 14, height: 44,
  },
  searchIcon: { marginRight: 8 },
  searchInput: { flex: 1, color: C.text, fontSize: 14, fontFamily: F.display },

  // Chips
  chipsScroll: { marginBottom: 12 },
  chips: { paddingHorizontal: 24, paddingVertical: 8, gap: 8, flexDirection: 'row', alignItems: 'center' },
  chip: {
    flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 4,
    paddingHorizontal: 12, height: 30, borderRadius: 15,
    borderWidth: 0.5, borderColor: C.border, backgroundColor: C.bg2,
  },
  chipActive: { borderColor: C.p2, backgroundColor: 'rgba(109,40,217,0.15)' },
  chipDot: { width: 5, height: 5, borderRadius: 2.5 },
  chipText: {
    fontSize: 11, color: C.text2, fontFamily: F.display,
    includeFontPadding: false, textAlignVertical: 'center'
  },
  chipTextActive: { color: C.p4 },

  // List
  list: { paddingHorizontal: 24, paddingBottom: 30, gap: 14 },
  loader: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  empty: { alignItems: 'center', paddingTop: 80, gap: 8 },
  emptyIcon: { fontSize: 32, color: C.text3 },
  emptyTitle: { fontSize: 18, color: C.text2, fontFamily: F.serifLight },
  emptyText: { fontSize: 13, color: C.text3, fontFamily: F.display },

  // Quote card
  card: {
    backgroundColor: C.bg2, borderRadius: 18, padding: 20,
    borderWidth: 0.5, borderColor: C.border, borderLeftWidth: 3,
    overflow: 'hidden',
  },
  cardTop: {
    flexDirection: 'row', justifyContent: 'space-between',
    alignItems: 'center', marginBottom: 10,
  },
  langRow: { flexDirection: 'row', alignItems: 'center', gap: 6 },
  favBtn: { padding: 2 },
  qMark: { fontSize: 40, color: C.p2, lineHeight: 40, marginBottom: 4, opacity: 0.5, fontFamily: F.serifLight },
  qText: { fontSize: 16, color: C.text, lineHeight: 28, fontWeight: '300', marginBottom: 8, fontFamily: F.serifLight },
  qTrans: { fontSize: 13, color: C.text3, lineHeight: 21, marginBottom: 8, fontStyle: 'italic', fontFamily: F.serifLightItalic },
  themes: { flexDirection: 'row', gap: 6, marginBottom: 12, flexWrap: 'wrap' },
  theme: {
    paddingHorizontal: 10, paddingVertical: 4, borderRadius: 20,
    backgroundColor: 'rgba(109,40,217,0.12)',
    borderWidth: 0.5, borderColor: C.border,
  },
  themeText: { fontSize: 10, color: C.p4, fontFamily: F.display },
  attr: { flexDirection: 'row', alignItems: 'center', gap: 8, marginTop: 4 },
  attrLine: { width: 22, height: 0.5, backgroundColor: C.p3, opacity: 0.6 },
  attrAuthor: { fontSize: 12, color: C.p4, letterSpacing: 0.08, fontFamily: F.display },
  dot: { width: 7, height: 7, borderRadius: 4 },
  langText: { fontSize: 10, letterSpacing: 0.08, fontFamily: F.display, fontWeight: '500' },
  rtl: { textAlign: 'right', writingDirection: 'rtl' },

  // Modal
  modal: { flex: 1, backgroundColor: C.bg },
  modalOrb1: {
    position: 'absolute', width: 300, height: 300, borderRadius: 150,
    backgroundColor: 'rgba(109,40,217,0.06)', top: -80, right: -80,
  },
  modalOrb2: {
    position: 'absolute', width: 200, height: 200, borderRadius: 100,
    backgroundColor: 'rgba(232,121,160,0.03)', bottom: 100, left: -60,
  },
  modalHeader: {
    paddingTop: 54, paddingHorizontal: 20, paddingBottom: 16,
    flexDirection: 'row', alignItems: 'center',
    borderBottomWidth: 0.5, borderBottomColor: C.border,
  },
  closeBtn: { padding: 4, marginRight: 8 },
  modalHeaderCenter: {
    flex: 1, flexDirection: 'row', alignItems: 'center', gap: 8,
  },
  modalLang: { fontSize: 11, letterSpacing: 0.1, fontFamily: F.display },
  modalActions: { flexDirection: 'row', gap: 4 },
  modalActionBtn: { padding: 8 },

  modalScroll: { flex: 1 },
  modalContent: { paddingHorizontal: 24, paddingTop: 28 },
  modalTopLine: { height: 1, marginBottom: 28 },

  bigMark: { fontSize: 64, color: C.p2, lineHeight: 64, opacity: 0.4, marginBottom: 8, fontFamily: F.serifLight },
  modalText: { fontSize: 20, color: C.text, lineHeight: 34, fontWeight: '300', marginBottom: 24, fontFamily: F.serifLight },
  transBlock: {
    marginTop: 28, padding: 20, backgroundColor: C.bg2,
    borderRadius: 14, borderWidth: 0.5, borderColor: C.border, marginBottom: 24
  },
  transLabel: {
    fontSize: 9, letterSpacing: 0.24, color: C.text3,
    fontFamily: F.display, marginBottom: 14,
  },
  transText: { fontSize: 15, color: C.text2, fontFamily: F.serifLight, lineHeight: 26 },
  modalAttr: { flexDirection: 'row', alignItems: 'center', gap: 10, marginBottom: 20 },
  modalAuthor: { fontSize: 13, color: C.p4, fontFamily: F.display, letterSpacing: 0.08 },
  modalThemes: { flexDirection: 'row', flexWrap: 'wrap', gap: 6 },
  bioBlock: {
    marginTop: 28, padding: 20, backgroundColor: C.bg2,
    borderRadius: 14, borderWidth: 0.5, borderColor: C.border,
  },
  bioLabel: {
    fontSize: 9, letterSpacing: 0.24, color: C.text3,
    fontFamily: F.display, marginBottom: 12,
  },
  bioText: {
    fontSize: 13, color: C.text2, fontFamily: F.serifLight,
    lineHeight: 22,
  },
  activeFilters: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 8,
    paddingHorizontal: 24,
    marginBottom: 16,
    marginTop: -4,
  },
  filterBadge: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 6,
    backgroundColor: C.bg2,
    borderWidth: 0.5,
    borderColor: C.border,
    borderRadius: 20,
    paddingVertical: 5,
    paddingHorizontal: 12,
  },
  filterBadgeText: {
    fontSize: 11,
    color: C.text2,
    fontFamily: F.display,
  },
});