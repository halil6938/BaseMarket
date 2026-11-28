import 'dart:html' as html;
import 'dart:js' as js;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

/// Scanner de code-barres/QR pour Flutter Web.
/// Utilise html5-qrcode (ZXing JS) via HtmlElementView.
///
/// Optimisations :
/// - Résolution caméra élevée (1920x1080 idéal)
/// - Autofocus continu (quand supporté)
/// - 15 FPS pour détection rapide
/// - Formats limités aux codes courants (EAN/UPC/QR/Code128) → plus rapide
class WebBarcodeScanner extends StatefulWidget {
  const WebBarcodeScanner({
    super.key,
    required this.onDetect,
    this.continuous = false,
  });
  final void Function(String code) onDetect;

  /// Caméra laissée active après chaque lecture (scan de plusieurs articles).
  final bool continuous;

  @override
  State<WebBarcodeScanner> createState() => _WebBarcodeScannerState();
}

class _WebBarcodeScannerState extends State<WebBarcodeScanner> {
  late final String _viewId;
  html.EventListener? _listener;

  @override
  void initState() {
    super.initState();
    _viewId = 'barcode-scanner-${DateTime.now().millisecondsSinceEpoch}';

    ui_web.platformViewRegistry.registerViewFactory(_viewId, (int viewId) {
      return html.DivElement()
        ..id = _viewId
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.backgroundColor = '#000000';
    });

    // Démarrer le scanner après que le DOM soit prêt
    Future.delayed(const Duration(milliseconds: 600), _startScanner);
  }

  void _startScanner() {
    js.context.callMethod('eval', ['''
      (function() {
        const id = "$_viewId";

        // html5-qrcode n'est chargé qu'à la première ouverture du scanner :
        // inutile aux clients, il ne doit pas ralentir le démarrage de l'app.
        if (typeof Html5Qrcode === "undefined") {
          let s = document.getElementById("cc-html5-qrcode");
          if (!s) {
            s = document.createElement("script");
            s.id = "cc-html5-qrcode";
            s.src = "https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js";
            document.head.appendChild(s);
          }
          s.addEventListener("load", run);
          s.addEventListener("error", function() {
            console.warn("[Scanner] html5-qrcode non disponible");
          });
          return;
        }
        run();

        function run() {
        const el = document.getElementById(id);
        if (!el || typeof Html5Qrcode === "undefined") return;

        // Forcer une taille minimale pour le conteneur
        el.style.minHeight = "300px";

        // Formats supportés : codes courants en commerce
        const formats = [
          Html5QrcodeSupportedFormats.QR_CODE,
          Html5QrcodeSupportedFormats.EAN_13,
          Html5QrcodeSupportedFormats.EAN_8,
          Html5QrcodeSupportedFormats.UPC_A,
          Html5QrcodeSupportedFormats.UPC_E,
          Html5QrcodeSupportedFormats.CODE_128,
          Html5QrcodeSupportedFormats.CODE_39,
          Html5QrcodeSupportedFormats.ITF,
        ];

        try {
          const scanner = new Html5Qrcode(id, { formatsToSupport: formats });
          window.__ccScanner = scanner;

          // Mode continu (préparation de commande) : la caméra reste active
          // et un même code n'est renvoyé qu'une fois toutes les 2,5 s.
          // Sinon (ajout produit) : arrêt au premier code lu.
          const continuous = ${widget.continuous};
          let lastCode = null, lastAt = 0;
          function onCode(decodedText) {
            if (continuous) {
              const now = Date.now();
              if (decodedText === lastCode && now - lastAt < 2500) return;
              lastCode = decodedText;
              lastAt = now;
            } else {
              scanner.stop().catch(function(){});
            }
            window.dispatchEvent(
              new CustomEvent("cc_barcode", { detail: decodedText })
            );
          }

          // Configuration vidéo haute qualité + autofocus
          const videoConstraints = {
            facingMode: { ideal: "environment" },
            width: { ideal: 1920 },
            height: { ideal: 1080 },
            advanced: [
              { focusMode: "continuous" },
              { focusDistance: { ideal: 0.3 } }
            ]
          };

          const config = {
            fps: 15,
            qrbox: function(viewfinderWidth, viewfinderHeight) {
              const minEdge = Math.min(viewfinderWidth, viewfinderHeight);
              const w = Math.floor(minEdge * 0.8);
              const h = Math.floor(w * 0.6);
              return { width: w, height: h };
            },
            aspectRatio: 1.7777,
            disableFlip: false,
            videoConstraints: videoConstraints,
            experimentalFeatures: { useBarCodeDetectorIfSupported: false }
          };

          scanner.start(
            videoConstraints,
            config,
            onCode,
            function(err) { /* ignore scan errors */ }
          ).catch(function(e) {
            console.warn("[Scanner] scanner start error", e);
            // Fallback : config simplifiée si la première échoue
            scanner.start(
              { facingMode: "environment" },
              { fps: 10, qrbox: { width: 280, height: 180 } },
              onCode,
              function(err) {}
            ).catch(function(e2) { console.warn("[Scanner] fallback aussi", e2); });
          });
        } catch(e) { console.warn("[Scanner] scanner init error", e); }
        }
      })();
    ''']);

    _listener = (html.Event event) {
      if (!mounted) return;
      final detail = (event as html.CustomEvent).detail;
      widget.onDetect(detail.toString());
    };
    html.window.addEventListener('cc_barcode', _listener!);
  }

  @override
  void dispose() {
    if (_listener != null) {
      html.window.removeEventListener('cc_barcode', _listener!);
    }
    js.context.callMethod('eval', ['''
      if (window.__ccScanner) {
        window.__ccScanner.stop().catch(function(){});
        window.__ccScanner = null;
      }
    ''']);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewId);
  }
}
