/// File types the player offers to open. Used by the file picker, drag and
/// drop filtering and the Windows "Open with" registration.
library;

const videoExtensions = <String>[
  'mkv', 'webm', 'mp4', 'm4v', 'mov', 'avi', 'ts', 'm2ts', 'mts', 'flv',
  'wmv', 'asf', 'ogv', 'mpg', 'mpeg', 'vob', '3gp', 'divx', 'xvid', 'rmvb',
  'rm', 'mxf', 'y4m', 'h264', 'h265', 'hevc', 'avc', 'ivf', 'obu',
];

const audioExtensions = <String>[
  'mp3', 'aac', 'm4a', 'm4b', 'opus', 'ogg', 'oga', 'flac', 'alac', 'wav',
  'aif', 'aiff', 'aifc', 'ape', 'wv', 'tta', 'dsf', 'dff', 'ac3', 'eac3',
  'ec3', 'thd', 'truehd', 'dts', 'dtshd', 'mka', 'wma', 'mpc', 'tak', 'caf',
];

const subtitleExtensions = <String>[
  'srt', 'vtt', 'ass', 'ssa', 'sub', 'idx', 'sup',
];

const playableExtensions = <String>[...videoExtensions, ...audioExtensions];

String extensionOf(String path) {
  final name = path.split(RegExp(r'[\\/]')).last;
  final dot = name.lastIndexOf('.');
  return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
}

bool isPlayablePath(String path) =>
    playableExtensions.contains(extensionOf(path));

bool isSubtitlePath(String path) =>
    subtitleExtensions.contains(extensionOf(path));
