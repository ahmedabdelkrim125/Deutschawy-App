import 'models/course_level.dart';
import 'models/course_track.dart';

class CourseCatalog {
  CourseCatalog._();

  static const String dwNicosWegUrl =
      'https://learngerman.dw.com/en/nicos-weg/c-36519789';
  static const String vhsPortalUrl =
      'https://www.vhs-lernportal.de/wws/9.php#/wws/home.php';
  static const String _dwA1Playlist = 'PLs7zUO7VPyJ6eoN6SmB1UcwvPUagK87ix';
  static const String _dwA2Playlist = 'PLs7zUO7VPyJ7YxTq_g2Rcl3Jthd5bpTdY';
  static const String _dwB1Playlist = 'PLs7zUO7VPyJ5razSfhOUVbTv9q6SAuPx-';

  static final List<CourseTrack> builtIns = [
    CourseTrack(
      id: 'deutsch-mit-hend',
      title: 'Deutsch mit Hend - الألمانية مع هند',
      subtitle: 'قوائم التشغيل الرسمية مرتبة حسب المستوى',
      isBuiltIn: true,
      levels: [
        _playlistLevel(
          id: 'hend-a1-core',
          title: 'A1 · الشرح الأساسي',
          playlistId: 'PL-N_ooNpDdsNliG7czWGYvif1XJFe8Jzu',
        ),
        _playlistLevel(
          id: 'hend-a1-review',
          title: 'A1 · تدريبات ومراجعة',
          playlistId: 'PL-N_ooNpDdsNmtDJcU6l4eI188sD5O0br',
        ),
        _playlistLevel(
          id: 'hend-a2',
          title: 'A2',
          playlistId: 'PL-N_ooNpDdsPmnyh8WXJJ-M2bEBE6Lxn_',
        ),
        _playlistLevel(
          id: 'hend-b1',
          title: 'B1',
          playlistId: 'PL-N_ooNpDdsOvRGEvuPnON1ul4MFwWXUo',
        ),
        _playlistLevel(
          id: 'hend-b2',
          title: 'B2',
          playlistId: 'PL-N_ooNpDdsP7gIREN1jOOf1vYKtncmke',
        ),
      ],
    ),
    CourseTrack(
      id: 'german-government',
      title: 'الحكومة الألمانية',
      subtitle: 'DW Nicos Weg · VHS Lernportal',
      isBuiltIn: true,
      levels: [
        _officialLevel('dw-a1', 'A1', _dwA1Playlist),
        _officialLevel('dw-a2', 'A2', _dwA2Playlist),
        _officialLevel('dw-b1', 'B1', _dwB1Playlist),
      ],
    ),
  ];

  static CourseLevel _playlistLevel({
    required String id,
    required String title,
    required String playlistId,
  }) {
    return CourseLevel(
      id: id,
      title: title,
      playlistUrl: 'https://www.youtube.com/playlist?list=$playlistId',
    );
  }

  static CourseLevel _officialLevel(
    String id,
    String title,
    String playlistId,
  ) => CourseLevel(
    id: id,
    title: title,
    playlistUrl: 'https://www.youtube.com/playlist?list=$playlistId',
    sourceUrl: dwNicosWegUrl,
  );
}
