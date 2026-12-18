import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';

/// A country a peer is in, with its centre for the globe.
class Country {
  const Country(this.code, this.name, this.lat, this.lon);
  final String code, name;
  final double lat, lon;
}

/// Offline IP to country, from DB-IP's free "IP to Country Lite" table (CC BY 4.0), packed
/// into assets/geo/ip-country.bin. Nothing leaves the phone.
class Geo {
  Geo._(this._countries, this._v4, this._v4c, this._v6, this._v6c);
  final List<Country> _countries;
  final Uint32List _v4;
  final Uint8List _v4c;
  final Uint64List _v6;
  final Uint8List _v6c;

  static Future<Geo>? _loading;

  static Future<Geo> load() => _loading ??= _read();

  static Future<Geo> _read() async {
    final data = await rootBundle.load('assets/geo/ip-country.bin');
    final b = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final v = ByteData.sublistView(b);
    var o = 4;
    final n = v.getUint16(o, Endian.little);
    o += 2;
    final countries = <Country>[];
    for (var i = 0; i < n; i++) {
      final code = String.fromCharCodes(b.sublist(o, o + 2));
      final lat = v.getFloat32(o + 2, Endian.little);
      final lon = v.getFloat32(o + 6, Endian.little);
      final len = b[o + 10];
      final name = utf8.decode(b.sublist(o + 11, o + 11 + len), allowMalformed: true);
      countries.add(Country(code, name, lat, lon));
      o += 11 + len;
    }
    final n4 = v.getUint32(o, Endian.little);
    o += 4;
    final v4 = Uint32List(n4);
    for (var i = 0; i < n4; i++) {
      v4[i] = v.getUint32(o + i * 4, Endian.little);
    }
    o += n4 * 4;
    final v4c = Uint8List.fromList(b.sublist(o, o + n4));
    o += n4;
    final n6 = v.getUint32(o, Endian.little);
    o += 4;
    final v6 = Uint64List(n6);
    for (var i = 0; i < n6; i++) {
      v6[i] = v.getUint64(o + i * 8, Endian.little);
    }
    o += n6 * 8;
    final v6c = Uint8List.fromList(b.sublist(o, o + n6));
    return Geo._(countries, v4, v4c, v6, v6c);
  }

  Country? byCode(String code) {
    for (final c in _countries) {
      if (c.code == code) return c;
    }
    return null;
  }

  /// The country of an address like "203.0.113.7:51413" or "[2001:db8::1]:6881".
  Country? lookup(String addr) {
    var host = addr;
    if (host.startsWith('[')) {
      host = host.substring(1, host.indexOf(']'));
    } else if (host.split(':').length == 2) {
      host = host.split(':').first;
    }
    final ip = InternetAddress.tryParse(host);
    if (ip == null) return null;
    final raw = ip.rawAddress;
    if (ip.type == InternetAddressType.IPv4) {
      final x = (raw[0] << 24) | (raw[1] << 16) | (raw[2] << 8) | raw[3];
      final i = _floor32(x);
      return i < 0 ? null : _named(_v4c[i]);
    }
    if (raw.length == 16) {
      // Mapped IPv4 (::ffff:a.b.c.d) is looked up as IPv4.
      if (raw.sublist(0, 10).every((e) => e == 0) && raw[10] == 0xff && raw[11] == 0xff) {
        final x = (raw[12] << 24) | (raw[13] << 16) | (raw[14] << 8) | raw[15];
        final i = _floor32(x);
        return i < 0 ? null : _named(_v4c[i]);
      }
      var hi = 0;
      for (var k = 0; k < 8; k++) {
        hi = (hi << 8) | raw[k];
      }
      final i = _floor64(hi);
      return i < 0 ? null : _named(_v6c[i]);
    }
    return null;
  }

  Country? _named(int idx) {
    final c = _countries[idx];
    return c.code == 'ZZ' ? null : c;
  }

  int _floor32(int x) {
    var lo = 0, hi = _v4.length - 1, ans = -1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      if (_v4[mid] <= x) {
        ans = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return ans;
  }

  /// Unsigned compare of 64-bit prefixes stored in Dart's signed ints.
  int _floor64(int x) {
    bool le(int a, int b) => (a ^ 0x8000000000000000) <= (b ^ 0x8000000000000000);
    var lo = 0, hi = _v6.length - 1, ans = -1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      if (le(_v6[mid], x)) {
        ans = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return ans;
  }
}
