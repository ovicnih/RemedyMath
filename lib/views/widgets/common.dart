/// Barrel re-export untuk seluruh widget dasar.
///
/// Sembilan halaman mengimpor `common.dart` dan memakai simbol dari
/// sini. Identitas "satu import" itu dipertahankan supaya pemecahan berkas
/// tidak menyentuh satu pun call site, sementara tiap komponen sudah
/// memiliki berkasnya sendiri (AGENTS.md §3).
///
/// Berkas ini sengaja tidak berisi implementasi apa pun.
library;

export 'analytics_widgets.dart';
export 'answer_option.dart';
export 'app_bottom_nav.dart';
export 'app_header.dart';
export 'bento_visuals.dart';
export 'brand.dart';
export 'empty_state.dart';
export 'entry_splash_gate.dart';
export 'eyebrow_label.dart';
export 'hint_box.dart';
export 'key_point_list.dart';
export 'math_box.dart';
export 'neo_button.dart';
export 'neo_card.dart';
export 'neo_celebration.dart';
export 'neo_motion.dart';
export 'neo_progress_bar.dart';
export 'neo_sheet_motion.dart';
export 'pill.dart';
export 'section_title.dart';
export 'stat_card.dart';
export 'video_lesson.dart';
