import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:image/image.dart' as im;
import 'package:win32/win32.dart';

/// The shell icon for [path], as PNG. A missing file and a failed lookup return null.
Uint8List? windowsFileIcon(String path) {
  final pathPtr = path.toNativeUtf16();
  final info = calloc<SHFILEINFO>();
  try {
    final found = SHGetFileInfo(pathPtr, 0, info, sizeOf<SHFILEINFO>(), SHGFI_ICON);
    if (found == 0 || info.ref.hIcon == 0) {
      return null;
    }
    return _iconToPng(info.ref.hIcon);
  } finally {
    if (info.ref.hIcon != 0) {
      DestroyIcon(info.ref.hIcon);
    }
    calloc.free(pathPtr);
    calloc.free(info);
  }
}

Uint8List? _iconToPng(int hIcon) {
  final iconInfo = calloc<ICONINFO>();
  final bitmap = calloc<BITMAP>();
  Pointer<BITMAPINFO>? header;
  Pointer<Uint8>? pixels;
  var hdc = 0;
  var color = 0;
  var mask = 0;
  try {
    if (GetIconInfo(hIcon, iconInfo) == 0) {
      return null;
    }
    color = iconInfo.ref.hbmColor;
    mask = iconInfo.ref.hbmMask;
    if (color == 0 || GetObject(color, sizeOf<BITMAP>(), bitmap) == 0) {
      return null;
    }
    final width = bitmap.ref.bmWidth;
    final height = bitmap.ref.bmHeight.abs();
    if (width <= 0 || height <= 0 || width > 1024 || height > 1024) {
      return null;
    }
    hdc = GetDC(0);
    if (hdc == 0) {
      return null;
    }
    header = calloc<BITMAPINFO>();
    header.ref.bmiHeader
      ..biSize = sizeOf<BITMAPINFOHEADER>()
      ..biWidth = width
      ..biHeight = -height
      ..biPlanes = 1
      ..biBitCount = 32
      ..biCompression = BI_RGB;
    pixels = calloc<Uint8>(width * height * 4);
    if (GetDIBits(hdc, color, 0, height, pixels, header, DIB_RGB_COLORS) == 0) {
      return null;
    }
    return _pngFromBgra(pixels.asTypedList(width * height * 4), width, height);
  } finally {
    if (color != 0) {
      DeleteObject(color);
    }
    if (mask != 0) {
      DeleteObject(mask);
    }
    if (hdc != 0) {
      ReleaseDC(0, hdc);
    }
    if (header != null) {
      calloc.free(header);
    }
    if (pixels != null) {
      calloc.free(pixels);
    }
    calloc.free(iconInfo);
    calloc.free(bitmap);
  }
}

/// 32-bit icons carry alpha. Older icons leave it at zero, so those become opaque.
Uint8List _pngFromBgra(Uint8List bgra, int width, int height) {
  var hasAlpha = false;
  for (var i = 3; i < bgra.length; i += 4) {
    if (bgra[i] != 0) {
      hasAlpha = true;
      break;
    }
  }
  final pixels = Uint8List.fromList(bgra);
  if (!hasAlpha) {
    for (var i = 3; i < pixels.length; i += 4) {
      pixels[i] = 255;
    }
  }
  final image = im.Image.fromBytes(width: width, height: height, bytes: pixels.buffer, numChannels: 4, order: im.ChannelOrder.bgra);
  return im.encodePng(image);
}
