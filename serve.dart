import 'dart:io';

void main() async {
  final webDir = Directory('build/web');
  final server = await HttpServer.bind('localhost', 9090);
  print('Serving on http://localhost:9090');

  await for (final request in server) {
    var path = request.uri.path;
    if (path == '/') path = '/index.html';

    final file = File('${webDir.path}$path');
    if (await file.exists()) {
      final ext = path.split('.').last;
      final contentType = _contentType(ext);
      request.response.headers.contentType = contentType;
      request.response.add(await file.readAsBytes());
    } else {
      // For SPA, serve index.html for non-file routes
      final indexFile = File('${webDir.path}/index.html');
      request.response.headers.contentType = ContentType.html;
      request.response.add(await indexFile.readAsBytes());
    }
    await request.response.close();
  }
}

ContentType _contentType(String ext) {
  switch (ext) {
    case 'html': return ContentType.html;
    case 'js': return ContentType('application', 'javascript');
    case 'css': return ContentType('text', 'css');
    case 'json': return ContentType.json;
    case 'png': return ContentType('image', 'png');
    case 'jpg': case 'jpeg': return ContentType('image', 'jpeg');
    case 'svg': return ContentType('image', 'svg+xml');
    case 'woff': return ContentType('font', 'woff');
    case 'woff2': return ContentType('font', 'woff2');
    case 'ttf': return ContentType('font', 'ttf');
    case 'frag': return ContentType('text', 'plain');
    default: return ContentType.binary;
  }
}
