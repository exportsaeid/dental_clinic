import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:signature/signature.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:image_picker/image_picker.dart';
import 'package:shamsi_date/shamsi_date.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مدیریت مطب',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF004D40),
              Color(0xFF00897B),
              Color(0xFF26A69A),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.medical_services,
                        size: 80,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'مدیریت مطب',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'دندانپزشکی',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 18,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 50),
                    _buildMenuItem(
                      icon: Icons.people,
                      title: 'مدیریت بیماران',
                      subtitle: 'افزودن، ویرایش و حذف',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (BuildContext ctx) => const PatientListScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildMenuItem(
                      icon: Icons.print,
                      title: 'چاپ گزارش',
                      subtitle: 'چاپ لیست بیماران',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('به صفحه مدیریت بیماران بروید'),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildMenuItem(
                      icon: Icons.settings,
                      title: 'تنظیمات',
                      subtitle: 'تنظیمات برنامه',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تنظیمات در حال توسعه'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.white.withOpacity(0.5),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PatientListScreen extends StatefulWidget {
  const PatientListScreen({super.key});

  @override
  State<PatientListScreen> createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
  List<Map<String, String>> patients = [];
  List<Map<String, String>> filteredPatients = [];
  final TextEditingController nameController = TextEditingController();
  final TextEditingController familyController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  late SignatureController signatureController;
  int? editIndex;

  List<String> imagePaths = [];
  final ImagePicker _picker = ImagePicker();
  Jalali? selectedJalaliDate;

  @override
  void initState() {
    super.initState();
    _loadPatients();
    signatureController = SignatureController(
      penStrokeWidth: 2,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );
  }

  @override
  void dispose() {
    signatureController.dispose();
    nameController.dispose();
    familyController.dispose();
    phoneController.dispose();
    searchController.dispose();
    dateController.dispose();
    super.dispose();
  }

  List<String> getPatientImages(Map<String, String> patient) {
    if (patient['images'] == null || patient['images']!.isEmpty) {
      return [];
    }
    return patient['images']!.split('|||').where((s) => s.isNotEmpty).toList();
  }

  String imagesListToString(List<String> images) {
    return images.where((s) => s.isNotEmpty).join('|||');
  }

  // ===== روش جدید ذخیره‌سازی =====
  Future<void> _loadPatients() async {
    final prefs = await SharedPreferences.getInstance();
    
    List<Map<String, String>> loadedPatients = [];
    
    // دریافت لیست کلیدها
    List<String>? patientKeys = prefs.getStringList('patient_keys');
    
    if (patientKeys != null) {
      for (String key in patientKeys) {
        try {
          Map<String, String> patient = {
            'name': prefs.getString('${key}_name') ?? '',
            'family': prefs.getString('${key}_family') ?? '',
            'phone': prefs.getString('${key}_phone') ?? '',
            'signature': prefs.getString('${key}_signature') ?? '',
            'images': prefs.getString('${key}_images') ?? '',
            'date': prefs.getString('${key}_date') ?? '',
          };
          
          // فقط بیمارانی که نام و نام خانوادگی دارند اضافه کن
          if (patient['name']!.isNotEmpty && patient['family']!.isNotEmpty) {
            loadedPatients.add(patient);
          }
        } catch (e) {
          print('خطا در بارگذاری بیمار: $e');
        }
      }
    }
    
    setState(() {
      patients = loadedPatients;
      filteredPatients = List.from(patients);
    });
  }

  Future<void> _savePatients() async {
    final prefs = await SharedPreferences.getInstance();
    
    // اول همه کلیدهای قبلی رو پاک کن
    List<String>? oldKeys = prefs.getStringList('patient_keys');
    if (oldKeys != null) {
      for (String key in oldKeys) {
        await prefs.remove('${key}_name');
        await prefs.remove('${key}_family');
        await prefs.remove('${key}_phone');
        await prefs.remove('${key}_signature');
        await prefs.remove('${key}_images');
        await prefs.remove('${key}_date');
      }
    }
    
    // ذخیره هر بیمار به صورت جداگانه با کلید منحصر به فرد
    List<String> patientKeys = [];
    
    for (int i = 0; i < patients.length; i++) {
      final p = patients[i];
      String key = 'patient_${DateTime.now().millisecondsSinceEpoch}_$i';
      patientKeys.add(key);
      
      // ذخیره اطلاعات هر بیمار به صورت جداگانه
      await prefs.setString('${key}_name', p['name'] ?? '');
      await prefs.setString('${key}_family', p['family'] ?? '');
      await prefs.setString('${key}_phone', p['phone'] ?? '');
      await prefs.setString('${key}_signature', p['signature'] ?? '');
      await prefs.setString('${key}_images', p['images'] ?? '');
      await prefs.setString('${key}_date', p['date'] ?? '');
    }
    
    // ذخیره لیست کلیدها
    await prefs.setStringList('patient_keys', patientKeys);
  }

  // ===== بقیه توابع =====
  
  void _searchPatients(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredPatients = List.from(patients);
      } else {
        filteredPatients = patients.where((p) =>
        p['name']!.contains(query) ||
            p['family']!.contains(query) ||
            p['phone']!.contains(query) ||
            p['date']!.contains(query)).toList();
      }
    });
  }

  Future<void> _selectDate(BuildContext context, StateSetter setStateDialog) async {
    final now = DateTime.now();
    final jalaliNow = now.toJalali();

    int year = selectedJalaliDate?.year ?? jalaliNow.year;
    int month = selectedJalaliDate?.month ?? jalaliNow.month;
    int day = selectedJalaliDate?.day ?? jalaliNow.day;

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('انتخاب تاریخ مراجعه'),
            content: SizedBox(
              width: 300,
              height: 250,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: year,
                          items: List.generate(50, (i) => 1400 + i).map((y) {
                            return DropdownMenuItem(
                              value: y,
                              child: Text('$y'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setStateDialog(() {
                              year = value!;
                            });
                          },
                          decoration: const InputDecoration(
                            labelText: 'سال',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: month,
                          items: List.generate(12, (i) => i + 1).map((m) {
                            return DropdownMenuItem(
                              value: m,
                              child: Text('$m'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setStateDialog(() {
                              month = value!;
                            });
                          },
                          decoration: const InputDecoration(
                            labelText: 'ماه',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: day,
                          items: List.generate(31, (i) => i + 1).map((d) {
                            return DropdownMenuItem(
                              value: d,
                              child: Text('$d'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setStateDialog(() {
                              day = value!;
                            });
                          },
                          decoration: const InputDecoration(
                            labelText: 'روز',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      final selected = Jalali(year, month, day);
                      setStateDialog(() {
                        selectedJalaliDate = selected;
                        dateController.text = '${selected.year}/${selected.month.toString().padLeft(2, '0')}/${selected.day.toString().padLeft(2, '0')}';
                      });
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal[700],
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('تایید'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<String?> _saveImage(File imageFile) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'patient_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final fullPath = path.join(dir.path, fileName);
      final newFile = await imageFile.copy(fullPath);
      return newFile.path;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا در ذخیره عکس: $e')),
      );
      return null;
    }
  }

  Future<void> _pickMultipleImages() async {
    try {
      final List<XFile>? images = await _picker.pickMultiImage(
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (images != null && images.isNotEmpty) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        int successCount = 0;
        for (XFile image in images) {
          final String? savedPath = await _saveImage(File(image.path));
          if (savedPath != null) {
            setState(() {
              imagePaths.add(savedPath);
            });
            successCount++;
          }
        }

        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$successCount از ${images.length} عکس با موفقیت انتخاب شد'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا در انتخاب عکس‌ها: $e')),
      );
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (image != null) {
        final String? savedPath = await _saveImage(File(image.path));
        if (savedPath != null) {
          setState(() {
            imagePaths.add(savedPath);
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا در گرفتن عکس: $e')),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      try {
        final file = File(imagePaths[index]);
        if (file.existsSync()) {
          file.deleteSync();
        }
      } catch (_) {}
      imagePaths.removeAt(index);
    });
  }

  void _showImagePreview(String imagePath) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.teal[700],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'نمایش عکس',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.white),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: InteractiveViewer(
                          minScale: 0.5,
                          maxScale: 4.0,
                          child: Image.file(
                            File(imagePath),
                            width: MediaQuery.of(context).size.width * 0.8,
                            height: MediaQuery.of(context).size.height * 0.6,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 200,
                                height: 200,
                                color: Colors.grey[200],
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.broken_image, size: 64, color: Colors.grey),
                                    SizedBox(height: 8),
                                    Text('خطا در بارگذاری عکس'),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                _shareImage(imagePath);
                              },
                              icon: const Icon(Icons.share),
                              label: const Text('اشتراک‌گذاری'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal[700],
                                foregroundColor: Colors.white,
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                _deleteSingleImage(imagePath);
                              },
                              icon: const Icon(Icons.delete),
                              label: const Text('حذف عکس'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red[700],
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _shareImage(String imagePath) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('قابلیت اشتراک‌گذاری در حال توسعه'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _deleteSingleImage(String imagePath) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('حذف عکس'),
            content: const Text('آیا از حذف این عکس اطمینان دارید؟'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('خیر'),
              ),
              TextButton(
                onPressed: () {
                  try {
                    final file = File(imagePath);
                    if (file.existsSync()) {
                      file.deleteSync();
                    }
                    setState(() {
                      imagePaths.remove(imagePath);
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('عکس با موفقیت حذف شد'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('خطا در حذف عکس: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('بله'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<String?> _saveSignature() async {
    if (signatureController.isEmpty) {
      return null;
    }

    try {
      final image = await signatureController.toImage();
      if (image != null) {
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData != null) {
          final dir = await getApplicationDocumentsDirectory();
          final fileName = 'sign_${DateTime.now().millisecondsSinceEpoch}.png';
          final fullPath = path.join(dir.path, fileName);
          final file = File(fullPath);
          await file.writeAsBytes(byteData.buffer.asUint8List());
          return fullPath;
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا در ذخیره امضا: $e')),
      );
    }
    return null;
  }

  Future<pw.Font> _getPersianFont() async {
    try {
      final fontData = await rootBundle.load('assets/fonts/Vazirmatn-Regular.ttf');
      return pw.Font.ttf(fontData);
    } catch (_) {
      return pw.Font.helvetica();
    }
  }

  Future<void> _printAllPatients() async {
    if (filteredPatients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('هیچ بیماری برای چاپ وجود ندارد')),
      );
      return;
    }

    final pdf = pw.Document();
    final font = await _getPersianFont();

    pdf.addPage(
      pw.MultiPage(
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          return [
            pw.Center(
              child: pw.Text(
                'لیست بیماران مطب',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  font: font,
                ),
                textDirection: pw.TextDirection.rtl,
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'تاریخ مراجعه',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          font: font,
                        ),
                        textDirection: pw.TextDirection.rtl,
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'تلفن',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          font: font,
                        ),
                        textDirection: pw.TextDirection.rtl,
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'نام خانوادگی',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          font: font,
                        ),
                        textDirection: pw.TextDirection.rtl,
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'نام',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          font: font,
                        ),
                        textDirection: pw.TextDirection.rtl,
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Text(
                        'ردیف',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          font: font,
                        ),
                        textDirection: pw.TextDirection.rtl,
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                  ],
                ),
                ...filteredPatients.asMap().entries.map((entry) {
                  final index = entry.key + 1;
                  final patient = entry.value;
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          patient['date'] ?? '',
                          style: pw.TextStyle(font: font),
                          textDirection: pw.TextDirection.rtl,
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          patient['phone']!,
                          style: pw.TextStyle(font: font),
                          textDirection: pw.TextDirection.rtl,
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          patient['family']!,
                          style: pw.TextStyle(font: font),
                          textDirection: pw.TextDirection.rtl,
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          patient['name']!,
                          style: pw.TextStyle(font: font),
                          textDirection: pw.TextDirection.rtl,
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          index.toString(),
                          style: pw.TextStyle(font: font),
                          textDirection: pw.TextDirection.rtl,
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Future<void> _printSinglePatient(int index) async {
    final patient = filteredPatients[index];
    final imagesList = getPatientImages(patient);

    final pdf = pw.Document();
    final font = await _getPersianFont();

    pdf.addPage(
      pw.Page(
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          List<pw.Widget> children = [
            pw.Center(
              child: pw.Text(
                'اطلاعات بیمار',
                style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, font: font),
                textDirection: pw.TextDirection.rtl,
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Text('نام: ${patient['name']}',
              style: pw.TextStyle(fontSize: 16, font: font),
              textDirection: pw.TextDirection.rtl,
            ),
            pw.SizedBox(height: 8),
            pw.Text('نام خانوادگی: ${patient['family']}',
              style: pw.TextStyle(fontSize: 16, font: font),
              textDirection: pw.TextDirection.rtl,
            ),
            pw.SizedBox(height: 8),
            pw.Text('تلفن: ${patient['phone']}',
              style: pw.TextStyle(fontSize: 16, font: font),
              textDirection: pw.TextDirection.rtl,
            ),
          ];

          if (patient['date'] != null && patient['date']!.isNotEmpty) {
            children.addAll([
              pw.SizedBox(height: 8),
              pw.Text('تاریخ مراجعه: ${patient['date']}',
                style: pw.TextStyle(fontSize: 16, font: font),
                textDirection: pw.TextDirection.rtl,
              ),
            ]);
          }

          if (imagesList.isNotEmpty) {
            children.addAll([
              pw.SizedBox(height: 20),
              pw.Text('عکس‌های بیمار:',
                style: pw.TextStyle(fontSize: 16, font: font),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 8),
              pw.Wrap(
                children: imagesList.map((imagePath) {
                  try {
                    return pw.Container(
                      margin: const pw.EdgeInsets.all(4),
                      child: pw.Image(
                        pw.MemoryImage(File(imagePath).readAsBytesSync()),
                        width: 120,
                        height: 120,
                      ),
                    );
                  } catch (e) {
                    return pw.Container(
                      margin: const pw.EdgeInsets.all(4),
                      child: pw.Text(
                        '❌ خطا در بارگذاری عکس',
                        style: pw.TextStyle(font: font, color: PdfColors.red),
                      ),
                    );
                  }
                }).toList(),
              ),
            ]);
          }

          if (patient['signature'] != null && patient['signature']!.isNotEmpty) {
            children.addAll([
              pw.SizedBox(height: 20),
              pw.Text('امضا:',
                style: pw.TextStyle(fontSize: 16, font: font),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 8),
            ]);

            try {
              children.add(
                pw.Image(
                  pw.MemoryImage(File(patient['signature']!).readAsBytesSync()),
                  width: 200,
                  height: 80,
                ),
              );
            } catch (e) {
              children.add(
                pw.Text('❌ خطا در بارگذاری امضا',
                  style: pw.TextStyle(font: font, color: PdfColors.red),
                ),
              );
            }
          }

          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: children,
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  void _showAddDialog() {
    editIndex = null;
    nameController.clear();
    familyController.clear();
    phoneController.clear();
    signatureController.clear();
    imagePaths.clear();
    dateController.clear();
    selectedJalaliDate = null;
    _showFormDialog('افزودن بیمار جدید');
  }

  void _showEditDialog(int index) {
    editIndex = index;
    final patient = filteredPatients[index];
    nameController.text = patient['name']!;
    familyController.text = patient['family']!;
    phoneController.text = patient['phone']!;
    signatureController.clear();

    imagePaths = getPatientImages(patient);

    if (patient['date'] != null && patient['date']!.isNotEmpty) {
      dateController.text = patient['date']!;
      try {
        final parts = patient['date']!.split('/');
        if (parts.length == 3) {
          selectedJalaliDate = Jalali(
              int.parse(parts[0]),
              int.parse(parts[1]),
              int.parse(parts[2])
          );
        }
      } catch (_) {
        selectedJalaliDate = null;
      }
    } else {
      dateController.clear();
      selectedJalaliDate = null;
    }

    _showFormDialog('ویرایش بیمار');
  }

  void _showFormDialog(String title) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogCtx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setStateDialog) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: Row(
                  children: [
                    Icon(
                      editIndex == null ? Icons.person_add : Icons.edit,
                      color: Colors.teal[700],
                    ),
                    const SizedBox(width: 10),
                    Text(title),
                  ],
                ),
                content: SizedBox(
                  width: 420,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: nameController,
                          textAlign: TextAlign.right,
                          decoration: const InputDecoration(
                            labelText: 'نام',
                            labelStyle: TextStyle(fontSize: 14),
                            prefixIcon: Icon(Icons.person_outline, color: Colors.teal),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: familyController,
                          textAlign: TextAlign.right,
                          decoration: const InputDecoration(
                            labelText: 'نام خانوادگی',
                            labelStyle: TextStyle(fontSize: 14),
                            prefixIcon: Icon(Icons.person_outline, color: Colors.teal),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: phoneController,
                          textAlign: TextAlign.right,
                          decoration: const InputDecoration(
                            labelText: 'تلفن',
                            labelStyle: TextStyle(fontSize: 14),
                            prefixIcon: Icon(Icons.phone_outlined, color: Colors.teal),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(12)),
                            ),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.calendar_today, color: Colors.teal, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'تاریخ مراجعه',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: dateController,
                                      textAlign: TextAlign.center,
                                      readOnly: true,
                                      decoration: InputDecoration(
                                        hintText: 'انتخاب تاریخ',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        suffixIcon: IconButton(
                                          icon: const Icon(Icons.calendar_today, color: Colors.teal),
                                          onPressed: () => _selectDate(ctx, setStateDialog),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (selectedJalaliDate != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.teal[50],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle, color: Colors.teal, size: 16),
                                      const SizedBox(width: 8),
                                      Text(
                                        'تاریخ انتخاب شد: ${dateController.text}',
                                        style: TextStyle(
                                          color: Colors.teal[700],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.photo_library, color: Colors.teal, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'عکس‌های بیمار',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (imagePaths.isNotEmpty)
                                SizedBox(
                                  height: 120,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: imagePaths.length,
                                    itemBuilder: (context, index) {
                                      return Stack(
                                        children: [
                                          GestureDetector(
                                            onTap: () => _showImagePreview(imagePaths[index]),
                                            child: Container(
                                              margin: const EdgeInsets.all(4),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(8),
                                                child: Image.file(
                                                  File(imagePaths[index]),
                                                  width: 100,
                                                  height: 100,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) {
                                                    return Container(
                                                      width: 100,
                                                      height: 100,
                                                      color: Colors.grey[300],
                                                      child: const Icon(Icons.broken_image, color: Colors.red),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 4,
                                            right: 4,
                                            child: CircleAvatar(
                                              radius: 12,
                                              backgroundColor: Colors.red.shade700,
                                              child: IconButton(
                                                icon: const Icon(Icons.close, color: Colors.white, size: 14),
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(
                                                  minWidth: 20,
                                                  minHeight: 20,
                                                ),
                                                onPressed: () {
                                                  setStateDialog(() {
                                                    _removeImage(index);
                                                  });
                                                },
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            bottom: 8,
                                            left: 8,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: Colors.black54,
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.visibility, color: Colors.white, size: 12),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    'مشاهده',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 10,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                )
                              else
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 20),
                                  child: Center(
                                    child: Text(
                                      'هیچ عکسی انتخاب نشده',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () async {
                                        await _pickMultipleImages();
                                        setStateDialog(() {});
                                      },
                                      icon: const Icon(Icons.photo_library, size: 18),
                                      label: const Text('انتخاب عکس'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.teal[700],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () async {
                                        await _takePhoto();
                                        setStateDialog(() {});
                                      },
                                      icon: const Icon(Icons.camera_alt, size: 18),
                                      label: const Text('دوربین'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.teal[700],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (editIndex != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  '${getPatientImages(filteredPatients[editIndex!]).length} عکس قبلی وجود دارد',
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (editIndex != null && filteredPatients[editIndex!]['signature']!.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('امضای قبلی:', style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Image.file(
                                File(filteredPatients[editIndex!]['signature']!),
                                height: 80,
                                width: double.infinity,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 80,
                                    color: Colors.grey[200],
                                    child: const Center(
                                      child: Text('❌ خطا در بارگذاری امضا'),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 8),
                              const Text('برای تغییر امضا، در کادر زیر بکشید', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              const SizedBox(height: 12),
                            ],
                          ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.edit_note, color: Colors.teal, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'امضا (جدید)',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 120,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[200]!),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Signature(
                                  controller: signatureController,
                                  backgroundColor: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      signatureController.clear();
                                      setStateDialog(() {});
                                    },
                                    child: const Text('پاک کردن', style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogCtx);
                    },
                    child: const Text('انصراف'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      if (nameController.text.isNotEmpty &&
                          familyController.text.isNotEmpty &&
                          phoneController.text.isNotEmpty) {

                        String signaturePath = '';
                        if (signatureController.isNotEmpty) {
                          String? pathResult = await _saveSignature();
                          if (pathResult != null) {
                            signaturePath = pathResult;
                          }
                        }

                        List<String> allImages = [];

                        if (editIndex != null) {
                          Map<String, String> oldPatient = filteredPatients[editIndex!];
                          List<String> oldImages = getPatientImages(oldPatient);
                          allImages.addAll(oldImages);
                        }

                        allImages.addAll(imagePaths);
                        allImages = allImages.toSet().toList();
                        String imagesString = imagesListToString(allImages);

                        String dateString = dateController.text;
                        if (dateString.isNotEmpty && !RegExp(r'^\d{4}/\d{2}/\d{2}$').hasMatch(dateString)) {
                          dateString = '';
                        }

                        if (editIndex != null) {
                          Map<String, String> oldPatient = filteredPatients[editIndex!];
                          int originalIndex = patients.indexOf(oldPatient);
                          if (originalIndex != -1) {
                            patients[originalIndex] = {
                              'name': nameController.text,
                              'family': familyController.text,
                              'phone': phoneController.text,
                              'signature': signaturePath.isNotEmpty ? signaturePath : oldPatient['signature']!,
                              'images': imagesString,
                              'date': dateString,
                            };
                          }
                        } else {
                          patients.add({
                            'name': nameController.text,
                            'family': familyController.text,
                            'phone': phoneController.text,
                            'signature': signaturePath,
                            'images': imagesString,
                            'date': dateString,
                          });
                        }

                        await _savePatients();
                        _searchPatients(searchController.text);
                        Navigator.pop(dialogCtx);

                        ScaffoldMessenger.of(dialogCtx).showSnackBar(
                          SnackBar(
                            content: Text(editIndex != null ? 'بیمار ویرایش شد' : 'بیمار با موفقیت اضافه شد'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(dialogCtx).showSnackBar(
                          const SnackBar(
                            content: Text('لطفاً همه فیلدها را پر کنید'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal[700],
                      foregroundColor: Colors.white,
                    ),
                    child: Text(editIndex != null ? 'ویرایش' : 'ثبت'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _deletePatient(int index) async {
    final patientToRemove = filteredPatients[index];
    final patientName = '${patientToRemove['name']} ${patientToRemove['family']}';
    final imagesList = getPatientImages(patientToRemove);
    final imageCount = imagesList.length;
    final hasSignature = patientToRemove['signature'] != null && patientToRemove['signature']!.isNotEmpty;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
                const SizedBox(width: 8),
                const Text(
                  'تایید حذف',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'آیا از حذف این بیمار اطمینان دارید؟',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person, size: 16, color: Colors.teal),
                          const SizedBox(width: 4),
                          Text(
                            'نام: $patientName',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.phone, size: 16, color: Colors.teal),
                          const SizedBox(width: 4),
                          Text('تلفن: ${patientToRemove['phone']}'),
                        ],
                      ),
                      if (patientToRemove['date'] != null && patientToRemove['date']!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 16, color: Colors.teal),
                            const SizedBox(width: 4),
                            Text('تاریخ مراجعه: ${patientToRemove['date']}'),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.photo_library, size: 16, color: Colors.purple),
                          const SizedBox(width: 4),
                          Text('تعداد عکس‌ها: $imageCount'),
                        ],
                      ),
                      if (hasSignature) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.edit_note, size: 16, color: Colors.orange),
                            const SizedBox(width: 4),
                            const Text('دارای امضا'),
                          ],
                        ),
                      ],
                      const Divider(height: 16),
                      const Text(
                        '⚠️ با حذف بیمار، تمام عکس‌ها و امضای او نیز حذف می‌شوند.',
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'خیر',
                  style: TextStyle(
                    color: Colors.teal,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);

                  if (patientToRemove['signature'] != null && patientToRemove['signature']!.isNotEmpty) {
                    try {
                      final file = File(patientToRemove['signature']!);
                      if (await file.exists()) {
                        await file.delete();
                      }
                    } catch (_) {}
                  }

                  for (String imagePath in imagesList) {
                    try {
                      final file = File(imagePath);
                      if (await file.exists()) {
                        await file.delete();
                      }
                    } catch (_) {}
                  }

                  final originalIndex = patients.indexOf(patientToRemove);
                  if (originalIndex != -1) {
                    patients.removeAt(originalIndex);
                  }
                  filteredPatients.removeAt(index);
                  await _savePatients();
                  setState(() {});

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('بیمار با موفقیت حذف شد'),
                      backgroundColor: Colors.red,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'بله',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _clearSearch() {
    searchController.clear();
    _searchPatients('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE0F2F1),
              Color(0xFFB2DFDB),
              Color(0xFF80CBC4),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.teal[700]!, Colors.teal[400]!],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'لیست بیماران',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${filteredPatients.length} بیمار',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.print, color: Colors.white),
                      onPressed: _printAllPatients,
                      tooltip: 'چاپ لیست',
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: searchController,
                  onChanged: _searchPatients,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: 'جستجوی بیمار...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: Icon(Icons.search, color: Colors.teal[400]),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                      icon: Icon(Icons.close, color: Colors.grey[400]),
                      onPressed: _clearSearch,
                    )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.teal[200]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.teal[700]!, width: 2),
                    ),
                  ),
                ),
              ),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Expanded(
                  child: filteredPatients.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          searchController.text.isNotEmpty
                              ? Icons.search_off
                              : Icons.people_outline,
                          size: 80,
                          color: Colors.teal[200],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          searchController.text.isNotEmpty
                              ? 'نتیجه‌ای یافت نشد'
                              : 'هیچ بیماری ثبت نشده',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.teal[400],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (searchController.text.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _clearSearch,
                            child: const Text('نمایش همه'),
                          ),
                        ] else ...[
                          const SizedBox(height: 8),
                          Text(
                            'برای افزودن، روی دکمه سبز کلیک کنید',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.teal[300],
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                      : Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                        decoration: BoxDecoration(
                          color: Colors.teal[700],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 30,
                              child: Text(
                                'ردیف',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                'نام',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                'نام خانوادگی',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                'تلفن',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                'تاریخ',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                'عملیات',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                          itemCount: filteredPatients.length,
                          itemBuilder: (BuildContext listCtx, int index) {
                            final patient = filteredPatients[index];
                            final imageCount = getPatientImages(patient).length;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 2),
                              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                              decoration: BoxDecoration(
                                color: index % 2 == 0 ? Colors.white : Colors.teal[50],
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: Colors.grey[200]!,
                                  width: 0.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 30,
                                    child: Text(
                                      '${index + 1}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Column(
                                      children: [
                                        Text(
                                          patient['name']!,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        if (imageCount > 0)
                                          InkWell(
                                            onTap: () {
                                              final images = getPatientImages(patient);
                                              if (images.isNotEmpty) {
                                                _showImagePreview(images[0]);
                                              }
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.purple[50],
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.image,
                                                    size: 12,
                                                    color: Colors.purple[700],
                                                  ),
                                                  const SizedBox(width: 2),
                                                  Text(
                                                    '$imageCount',
                                                    style: TextStyle(
                                                      fontSize: 9,
                                                      color: Colors.purple[700],
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      patient['family']!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      patient['phone']!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.teal[600],
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      patient['date'] ?? '',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        InkWell(
                                          onTap: () => _showEditDialog(index),
                                          borderRadius: BorderRadius.circular(12),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            child: Icon(
                                              Icons.edit,
                                              size: 16,
                                              color: Colors.blue.shade700,
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => _printSinglePatient(index),
                                          borderRadius: BorderRadius.circular(12),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            child: Icon(
                                              Icons.print,
                                              size: 16,
                                              color: Colors.teal.shade700,
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => _deletePatient(index),
                                          borderRadius: BorderRadius.circular(12),
                                          child: Container(
                                            padding: const EdgeInsets.all(4),
                                            child: Icon(
                                              Icons.delete,
                                              size: 16,
                                              color: Colors.red.shade700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddDialog();
        },
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('افزودن بیمار'),
        elevation: 8,
      ),
    );
  }
}