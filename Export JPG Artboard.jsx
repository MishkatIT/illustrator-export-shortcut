// JPG export used by the Ctrl+F3 "Export" action.
// Full artboard, 300 ppi, file name = document name (no "-01" suffix).
// The output folder is set by install.ps1.
(function () {
    if (app.documents.length === 0) return;
    var doc = app.activeDocument;
    var ppi = 300;
    var outFolder = new Folder('D:/FIVERR/Exported');
    if (!outFolder.exists) outFolder.create();

    var base = doc.name.replace(/\.[^\.]+$/, '');
    var file = new File(outFolder.fsName + '/' + base + '.jpg');

    var opts = new ExportOptionsJPEG();
    opts.artBoardClipping = true;
    opts.antiAliasing = true;
    opts.qualitySetting = 100;
    opts.optimization = false;
    opts.horizontalScale = ppi / 72 * 100;
    opts.verticalScale = ppi / 72 * 100;
    doc.exportFile(file, ExportType.JPEG, opts);
})();
