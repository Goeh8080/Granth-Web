import 'package:material_ui/material_ui.dart';

import '../screens/bhakti_bodh.dart' show GurujiBook;
import '../services/file_actions.dart';
import '../theme/colors.dart';
import 'web_frame.dart';

/// Web build: the PDF opens straight from the network inside the page (the browser's own
/// PDF viewer in a frame). Nothing is downloaded or saved. "नए टैब में खोलें" is the
/// fallback for browsers that do not show PDFs in a frame (some phones).
class EbookReaderPage extends StatelessWidget {
  const EbookReaderPage({super.key, required this.book, this.pdfPath = '', this.playOpen = true, this.downloadLabel});
  final GurujiBook book;
  final String pdfPath;
  final bool playOpen;
  final String? downloadLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GColors.cream,
      appBar: AppBar(
        backgroundColor: GColors.cream,
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: GText.sans(size: 16, weight: FontWeight.w700, color: GColors.maroon)),
        actions: [
          TextButton(
            key: const ValueKey('pdf-new-tab'),
            onPressed: () => FileActions.openUrl(book.url),
            child: Text('नए टैब में खोलें', style: GText.sans(size: 13, color: GColors.maroon)),
          ),
        ],
      ),
      body: book.hasWebUrl ? WebFrame(url: book.url, viewType: 'pdf-${book.url.hashCode}') : const Center(child: Text('PDF का लिंक नहीं मिला')),
    );
  }
}

const kGurujiCoverAsset = {
  'gyan_ganga_hindi.pdf': 'assets/brand/ebook/covers/gyanganga.jpg',
  'jeene-ki-rah.pdf': 'assets/brand/ebook/covers/jeenekirah.jpg',
  'andh_shradha_khatra_e_jaan.pdf': 'assets/brand/ebook/covers/andhshradha.jpg',
  'gita_tera_gyan_amrit_full.pdf': 'assets/brand/ebook/covers/gitateragyanamritfull.jpg',
  'garima-gita-ki.pdf': 'assets/brand/ebook/covers/garimagitaki.jpg',
  'bhaktibodh_hindi_lts-1.pdf': 'assets/brand/ebook/covers/bhaktibodhhindilts1.jpg',
  'bhakti_se_bhagwan_tak.pdf': 'assets/brand/ebook/covers/bhaktisebhagwantak.jpg',
  'muktibodh.pdf': 'assets/brand/ebook/covers/muktibodh.jpg',
  'adhyatm-gyan-roopi-tob-ka-gola.pdf': 'assets/brand/ebook/covers/adhyatmgyanroopitobkagola.jpg',
  'kabir-bada-ya-krishna.pdf': 'assets/brand/ebook/covers/kabirbadayakrishna.jpg',
  'kabir-sagar-ka-sarlarth.pdf': 'assets/brand/ebook/covers/kabirsagarkasarlarth.jpg',
  'Dharti_Par_Avtar.pdf': 'assets/brand/ebook/covers/dhartiparavtar.jpg',
  'Dharti-Upar-Swarg.pdf': 'assets/brand/ebook/covers/dhartiuparswarg.jpg',
  'aag.pdf': 'assets/brand/ebook/covers/aag.jpg',
  'kkkr.pdf': 'assets/brand/ebook/covers/kkkr.jpg',
};
