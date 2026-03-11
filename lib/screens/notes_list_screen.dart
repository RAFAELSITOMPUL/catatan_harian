import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_date_timeline/easy_date_timeline.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../providers/note_provider.dart';
import '../models/note.dart';
import 'note_edit_screen.dart';
import 'settings_screen.dart';
import 'analytics_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  bool _isOffline = false;
  bool _showOnlineBanner = false;
  final TextEditingController _searchController = TextEditingController();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  bool _isCalendarVisible = false;
  bool _useTimeline = true;

  // Daftar libur (Sekarang diambil dari API di AppProvider)
  final Map<String, String> _fixedHolidays = {
    '01-01': 'Tahun Baru Masehi',
    '05-01': 'Hari Buruh Internasional',
    '06-01': 'Hari Lahir Pancasila',
    '08-17': 'Hari Kemerdekaan RI',
    '12-25': 'Hari Raya Natal',
  };

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NoteProvider>().refreshNotes();
    });
    
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      bool offlineNow = results.isEmpty || results.contains(ConnectivityResult.none);
      
      if (_isOffline && !offlineNow) {
        if (mounted) {
          setState(() {
            _isOffline = false;
            _showOnlineBanner = true;
          });
        }
        context.read<NoteProvider>().refreshNotes();
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) setState(() => _showOnlineBanner = false);
        });
      } else if (offlineNow) {
        if (mounted) {
          setState(() {
            _isOffline = true;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    if (mounted) {
      setState(() {
        _isOffline = results.contains(ConnectivityResult.none);
      });
    }
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      itemCount: 6,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              title: Container(height: 15, color: Colors.white),
              subtitle: Container(height: 10, margin: const EdgeInsets.only(top: 10), color: Colors.white),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final noteProvider = Provider.of<NoteProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(appProvider.translate('app_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_outlined, color: Colors.blue),
            tooltip: 'Statistik',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(_isCalendarVisible 
              ? (_useTimeline ? Icons.grid_view : Icons.calendar_view_day) 
              : Icons.calendar_month_outlined),
            onPressed: () {
              setState(() {
                if (!_isCalendarVisible) {
                  _isCalendarVisible = true;
                } else {
                  _useTimeline = !_useTimeline;
                }
              });
            },
          ),
          if (_isCalendarVisible)
            IconButton(
               icon: const Icon(Icons.close, size: 20),
               onPressed: () {
                 setState(() {
                   _isCalendarVisible = false;
                   noteProvider.refreshNotes();
                 });
               },
               tooltip: "Tutup Kalender",
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => noteProvider.searchNotes(value),
              decoration: InputDecoration(
                hintText: appProvider.translate('search_hint'),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey[800] : Colors.grey[200],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (_isCalendarVisible)
            _useTimeline 
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: EasyDateTimeLinePicker.itemBuilder(
                  focusedDate: _selectedDay,
                  firstDate: DateTime(2020, 1, 1),
                  lastDate: DateTime(2030, 12, 31),
                  onDateChange: (selectedDate) {
                    setState(() => _selectedDay = selectedDate);
                    noteProvider.filterByDate(DateFormat('yyyy-MM-dd').format(selectedDate));
                  },
                  selectionMode: SelectionMode.autoCenter(),
                  itemExtent: 70.0,
                  itemBuilder: (context, date, isSelected, isDisabled, isToday, onTap) {
                    final dayNotes = noteProvider.notes.where((n) {
                      final nDate = DateTime.parse(n.date);
                      return isSameDay(nDate, date);
                    }).toList();
                    final hasNote = dayNotes.isNotEmpty;

                    return GestureDetector(
                      onTap: onTap,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? appProvider.themeColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected 
                              ? appProvider.themeColor 
                              : (isToday ? appProvider.themeColor.withValues(alpha: 0.5) : Colors.grey.shade300),
                          ),
                          boxShadow: isSelected ? [
                            BoxShadow(
                              color: appProvider.themeColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ] : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('E').format(date),
                              style: TextStyle(
                                fontSize: 10,
                                color: isSelected ? Colors.white : Colors.grey,
                              ),
                            ),
                            Text(
                              date.day.toString(),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : Colors.black,
                              ),
                            ),
                            if (hasNote)
                              Container(
                                margin: const EdgeInsets.only(top: 2),
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.white : appProvider.themeColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              )
            : TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: CalendarFormat.month,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                  noteProvider.filterByDate(DateFormat('yyyy-MM-dd').format(selectedDay));
                },
                calendarStyle: const CalendarStyle(
                  holidayTextStyle: TextStyle(color: Colors.red),
                  holidayDecoration: BoxDecoration(
                    border: Border.fromBorderSide(BorderSide(color: Colors.red, width: 1)),
                    shape: BoxShape.circle,
                  ),
                ),
                holidayPredicate: (day) {
                  // 1. Cek Akhir Pekan (Sabtu & Minggu)
                  if (day.weekday == DateTime.saturday || day.weekday == DateTime.sunday) return true;
                  
                  // 2. Cek Libur Tetap (Format MM-dd)
                  String keyMMDD = DateFormat('MM-dd').format(day);
                  if (_fixedHolidays.containsKey(keyMMDD)) return true;
                  
                  // 3. Cek Libur dari API (Format yyyy-MM-dd)
                  String keyYYYYMMDD = DateFormat('yyyy-MM-dd').format(day);
                  return appProvider.apiHolidays.containsKey(keyYYYYMMDD);
                },
                calendarBuilders: CalendarBuilders(
                  markerBuilder: (context, date, events) {
                    final dayNotes = noteProvider.notes.where((n) {
                      final nDate = DateTime.parse(n.date);
                      return isSameDay(nDate, date);
                    }).toList();

                    if (dayNotes.isEmpty) return null;

                    return Positioned(
                      right: 1,
                      bottom: 1,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: appProvider.themeColor.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          dayNotes.first.mood ?? '📝',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    );
                  },
                  defaultBuilder: (context, day, focusedDay) {
                    final dayNotes = noteProvider.notes.where((n) {
                      final nDate = DateTime.parse(n.date);
                      return isSameDay(nDate, day);
                    }).toList();

                    if (dayNotes.isNotEmpty) {
                      return Container(
                        margin: const EdgeInsets.all(4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: appProvider.themeColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: appProvider.themeColor.withValues(alpha: 0.3)),
                        ),
                        child: Text(day.day.toString()),
                      );
                    }
                    return null;
                  },
                ),
              ),
          if (appProvider.todayHoliday != null && appProvider.todayHoliday!['is_holiday'] == true)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                border: Border(bottom: BorderSide(color: Colors.red.shade100, width: 1)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.celebration, color: Colors.red, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Hari Libur Nasional",
                          style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                        ),
                        Text(
                          (appProvider.todayHoliday!['holiday_list'] as List).isNotEmpty
                              ? appProvider.todayHoliday!['holiday_list'][0]['name']
                              : "Hari Libur",
                          style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (_isOffline)
            Container(
              width: double.infinity,
              color: Colors.orange.shade100,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 18, color: Colors.brown),
                  const SizedBox(width: 10),
                  Text(
                    appProvider.translate('offline_banner'),
                    style: const TextStyle(fontSize: 11, color: Colors.brown, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: noteProvider.refreshNotes,
              child: noteProvider.isLoading
                  ? _buildShimmerLoading()
                  : noteProvider.notes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.edit_note_outlined, size: 80, color: Colors.grey.shade300),
                              const SizedBox(height: 16),
                              Text(
                                appProvider.translate('no_notes'),
                                style: const TextStyle(color: Colors.grey, fontSize: 16),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: noteProvider.notes.length,
                          itemBuilder: (context, index) {
                            final note = noteProvider.notes[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                leading: note.imagePath != null 
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(File(note.imagePath!), width: 50, height: 50, fit: BoxFit.cover),
                                    )
                                  : Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: appProvider.themeColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(note.mood ?? '📝', style: const TextStyle(fontSize: 24)),
                                    ),
                                title: Row(
                                  children: [
                                    if (note.mood != null && note.imagePath != null) 
                                      Padding(
                                        padding: const EdgeInsets.only(right: 8),
                                        child: Text(note.mood!),
                                      ),
                                    Expanded(child: Text(note.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(note.content, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade700)),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.access_time, size: 12, color: Colors.grey),
                                        const SizedBox(width: 4),
                                        Text(
                                          DateFormat('dd MMM yyyy').format(DateTime.parse(note.date)),
                                          style: const TextStyle(fontSize: 10, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                  onPressed: () {
                                    noteProvider.deleteNote(note.id!);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(appProvider.translate('deleted'))),
                                    );
                                  },
                                ),
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => NoteEditScreen(note: note)),
                                  );
                                },
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: appProvider.themeColor,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NoteEditScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
