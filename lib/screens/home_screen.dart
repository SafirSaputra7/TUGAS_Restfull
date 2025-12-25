import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/database_helper.dart';
import '../utils/app_theme.dart';
import '../widgets/note_card.dart';
import '../widgets/empty_state.dart';
import 'note_editor_screen.dart';

/// Halaman utama yang menampilkan daftar semua catatan
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _searchController = TextEditingController();
  
  List<Note> _notes = [];
  List<Note> _filteredNotes = [];
  List<String> _categories = [];
  String _selectedCategory = 'Semua';
  bool _isLoading = true;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Load semua data dari database
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final notes = await _dbHelper.getAllNotes();
      final categories = await _dbHelper.getAllCategories();
      
      setState(() {
        _notes = notes;
        _filteredNotes = notes;
        _categories = ['Semua', ...categories];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Gagal memuat data');
    }
  }

  /// Filter notes berdasarkan kategori dan search query
  void _filterNotes() {
    final query = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredNotes = _notes.where((note) {
        final matchesCategory = _selectedCategory == 'Semua' || 
                               note.category == _selectedCategory;
        final matchesSearch = query.isEmpty ||
                             note.title.toLowerCase().contains(query) ||
                             note.content.toLowerCase().contains(query);
        return matchesCategory && matchesSearch;
      }).toList();
    });
  }

  /// Navigasi ke editor untuk membuat/edit note
  Future<void> _openNoteEditor({Note? note}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => NoteEditorScreen(note: note),
      ),
    );

    if (result == true) {
      _loadData();
    }
  }

  /// Toggle pin status note
  Future<void> _togglePin(Note note) async {
    await _dbHelper.togglePinNote(note.id, !note.isPinned);
    _loadData();
    
    _showSnackBar(
      note.isPinned ? 'Catatan dilepas dari pin' : 'Catatan di-pin',
      icon: note.isPinned ? Icons.push_pin_outlined : Icons.push_pin_rounded,
    );
  }

  /// Hapus note
  Future<void> _deleteNote(Note note) async {
    await _dbHelper.deleteNote(note.id);
    _loadData();
    
    _showSnackBar(
      'Catatan dihapus',
      icon: Icons.delete_outline_rounded,
    );
  }

  void _showSnackBar(String message, {IconData? icon, SnackBarAction? action}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(message)),
          ],
        ),
        action: action,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App bar custom
            _buildAppBar(),
            
            // Search bar
            _buildSearchBar(),
            
            // Category chips
            _buildCategoryChips(),
            
            // Notes list
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildNotesList(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNoteEditor(),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Catatan Saya',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '${_notes.length} catatan',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          // Stats badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Text(
                  '${_notes.where((n) => n.isPinned).length} pin',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() => _isSearching = value.isNotEmpty);
          _filterNotes();
        },
        decoration: InputDecoration(
          hintText: 'Cari catatan...',
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textTertiary),
          suffixIcon: _isSearching
              ? IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _isSearching = false);
                    _filterNotes();
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          final color = category == 'Semua'
              ? AppColors.primary
              : AppColors.categoryColors[category] ?? AppColors.primary;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedCategory = category);
                _filterNotes();
              },
              backgroundColor: AppColors.surface,
              selectedColor: color.withOpacity(0.15),
              labelStyle: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? color : AppColors.textSecondary,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? color : const Color(0xFFE2E8F0),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotesList() {
    if (_filteredNotes.isEmpty) {
      if (_isSearching) {
        return SearchEmptyState(searchQuery: _searchController.text);
      }
      return EmptyState(
        buttonText: 'Buat Catatan',
        onButtonPressed: () => _openNoteEditor(),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        itemCount: _filteredNotes.length,
        itemBuilder: (context, index) {
          final note = _filteredNotes[index];
          return NoteCard(
            note: note,
            onTap: () => _openNoteEditor(note: note),
            onDelete: () => _deleteNote(note),
            onTogglePin: () => _togglePin(note),
          );
        },
      ),
    );
  }
}
