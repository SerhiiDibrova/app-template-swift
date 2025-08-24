package ios.source.invoicereport;

import java.awt.*;
import java.awt.print.PageFormat;
import java.awt.print.Printable;
import java.awt.print.PrinterException;
import java.awt.print.PrinterJob;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.HashMap;
import java.util.Map;

public class PrintExportManager {

    public interface Localizer {
        String localize(String key);
    }

    public static class DefaultLocalizer implements Localizer {
        private static final Map<String, String> M = new HashMap<>();
        static {
            M.put("no_data_available", "No data available.");
            M.put("print_cancelled", "Print cancelled by user.");
            M.put("printing_failed", "Printing failed. Please try again.");
            M.put("export_failed", "Failed to export PDF.");
            M.put("create_dir_failed", "Failed to create destination directories.");
            M.put("no_invoice_data_to_print", "No data available to print.");
            M.put("no_invoice_data_to_export", "No data available to export.");
            M.put("invoice_filename_prefix", "Invoice_");
            M.put("invoice_number_missing", "Invoice");
        }

        public String localize(String key) {
            return M.getOrDefault(key, key);
        }
    }

    public interface InvoiceViewModel {
        String getInvoiceNumber();
        String getDate();
        String getDueDate();
        String getCustomerName();
        Iterable<InvoiceItemViewModel> getItems();
    }

    public interface InvoiceItemViewModel {
        String getDescription();
        String getName();
        String getItemName();
        String getQuantity();
        String getQty();
        String getPrice();
        String getUnitPrice();
    }

    public interface PrintCallback {
        void onSuccess();
        void onError(String localizedMessage, Exception e);
    }

    public interface PdfExportCallback {
        void onSuccess(File destination);
        void onError(String localizedMessage, Exception e);
    }

    private final Localizer localizer;

    public PrintExportManager() {
        this.localizer = new DefaultLocalizer();
    }

    public PrintExportManager(Localizer localizer) {
        this.localizer = localizer != null ? localizer : new DefaultLocalizer();
    }

    public void printInvoice(InvoiceViewModel invoice, PrintCallback callback) {
        List<String> lines = renderInvoiceLines(invoice);
        if (lines.isEmpty()) {
            if (callback != null) {
                callback.onError(localizer.localize("no_invoice_data_to_print"), null);
            }
            return;
        }

        Printable printable = new Printable() {
            @Override
            public int print(Graphics g, PageFormat pf, int pageIndex) throws PrinterException {
                int linesPerPage = (int) Math.floor(pf.getImageableHeight() / 14);
                if (linesPerPage <= 0) linesPerPage = 1;

                int start = pageIndex * linesPerPage;
                if (start >= lines.size()) {
                    return NO_SUCH_PAGE;
                }

                Graphics2D g2d = (Graphics2D) g;
                g2d.setColor(Color.black);
                g2d.setFont(new Font("Serif", Font.PLAIN, 12));

                float x = (float) pf.getImageableX();
                float y = (float) pf.getImageableY() + 14;

                for (int i = start; i < Math.min(start + linesPerPage, lines.size()); i++) {
                    g2d.drawString(lines.get(i), x, y);
                    y += 14;
                }

                return PAGE_EXISTS;
            }
        };

        PrinterJob job = PrinterJob.getPrinterJob();
        job.setPrintable(printable);

        boolean proceed = job.printDialog();
        if (!proceed) {
            if (callback != null) {
                callback.onError(localizer.localize("print_cancelled"), null);
            }
            return;
        }

        try {
            job.print();
            if (callback != null) callback.onSuccess();
        } catch (PrinterException e) {
            if (callback != null) callback.onError(localizer.localize("printing_failed"), e);
        }
    }

    public void exportInvoiceToPdf(InvoiceViewModel invoice, URL destination, PdfExportCallback callback) {
        List<String> lines = renderInvoiceLines(invoice);
        if (lines.isEmpty()) {
            if (callback != null) callback.onError(localizer.localize("no_invoice_data_to_export"), null);
            return;
        }

        File destFile = resolveDestinationFile(destination, invoice);

        File parent = destFile.getParentFile();
        if (parent != null && !parent.exists()) {
            if (!parent.mkdirs()) {
                if (callback != null) callback.onError(localizer.localize("create_dir_failed"), null);
                return;
            }
        }

        try {
            byte[] pdfBytes = generateMinimalPdf(lines, 72, 780);
            try (FileOutputStream fos = new FileOutputStream(destFile)) {
                fos.write(pdfBytes);
            }
            if (callback != null) callback.onSuccess(destFile);
        } catch (IOException ex) {
            if (callback != null) callback.onError(localizer.localize("export_failed"), ex);
        } catch (Exception ex) {
            if (callback != null) callback.onError(localizer.localize("export_failed"), ex);
        }
    }

    private File resolveDestinationFile(URL destination, InvoiceViewModel invoice) {
        String path = destination.getPath();
        File file = new File(path);

        if (path.endsWith("/") || path.endsWith(File.separator)) {
            file = new File(path, suggestInvoiceFilename(invoice));
        }

        return file;
    }

    private String suggestInvoiceFilename(InvoiceViewModel invoice) {
        String number = null;
        try {
            number = invoice.getInvoiceNumber();
        } catch (Exception ignore) { }

        if (number != null && !number.isEmpty()) {
            return "Invoice_" + number + ".pdf";
        }

        return "Invoice.pdf";
    }

    private List<String> renderInvoiceLines(InvoiceViewModel invoice) {
        List<String> lines = new ArrayList<>();
        if (invoice == null) return lines;

        // Header
        String invoiceNumber = null;
        try { invoiceNumber = invoice.getInvoiceNumber(); } catch (Exception ignore) { }
        if (invoiceNumber != null && !invoiceNumber.isEmpty()) {
            lines.add("Invoice Number: " + invoiceNumber);
        }

        String date = null;
        try { date = invoice.getDate(); } catch (Exception ignore) { }
        if (date != null && !date.isEmpty()) {
            lines.add("Date: " + date);
        }

        String dueDate = null;
        try { dueDate = invoice.getDueDate(); } catch (Exception ignore) { }
        if (dueDate != null && !dueDate.isEmpty()) {
            lines.add("Due Date: " + dueDate);
        }

        String customer = null;
        try { customer = invoice.getCustomerName(); } catch (Exception ignore) { }
        if (customer != null && !customer.isEmpty()) {
            lines.add("Bill To: " + customer);
        }

        lines.add("");

        Iterable<InvoiceItemViewModel> itemsObj = null;
        try { itemsObj = invoice.getItems(); } catch (Exception ignore) { }

        if (itemsObj != null) {
            int idx = 1;
            for (InvoiceItemViewModel item : itemsObj) {
                String desc = null;
                try { desc = item.getDescription(); } catch (Exception ignore) { }
                if (desc == null || desc.isEmpty()) {
                    try { desc = item.getName(); } catch (Exception ignore) { }
                }
                if (desc == null || desc.isEmpty()) {
                    try { desc = item.getItemName(); } catch (Exception ignore) { }
                }

                String qty = null;
                try { qty = item.getQuantity(); } catch (Exception ignore) { }
                if (qty == null || qty.isEmpty()) {
                    try { qty = item.getQty(); } catch (Exception ignore) { }
                }

                String price = null;
                try { price = item.getPrice(); } catch (Exception ignore) { }
                if (price == null || price.isEmpty()) {
                    try { price = item.getUnitPrice(); } catch (Exception ignore) { }
                }

                String line = "";
                if (desc != null && !desc.isEmpty()) {
                    line += "- " + desc;
                } else {
                    line += "- Item " + idx;
                }

                if (qty != null && !qty.isEmpty()) {
                    line += "  qty: " + qty;
                }
                if (price != null && !price.isEmpty()) {
                    line += "  price: " + price;
                }
                lines.add(line);
                idx++;
            }
        }

        if (lines.isEmpty()) {
            lines.add(localizerOrDefault().localize("no_data_available"));
        }

        return lines;
    }

    private Localizer localizerOrDefault() {
        return this.localizer != null ? this.localizer : new DefaultLocalizer();
    }

    private String escapePdfText(String text) {
        if (text == null) return "";
        return text
                .replace("\\", "\\\\")
                .replace("(", "\\(")
                .replace(")", "\\)");
    }

    private byte[] generateMinimalPdf(List<String> lines, int startX, int startY) throws IOException {
        String contentStream;
        if (lines.isEmpty()) {
            contentStream = "";
        } else {
            contentStream = generateContentStream(lines);
        }

        byte[] streamBytes = contentStream.getBytes(StandardCharsets.US_ASCII);
        ByteArrayOutputStream out = new ByteArrayOutputStream();

        out.write("%PDF-1.4\n".getBytes(StandardCharsets.US_ASCII));

        List<Long> offsets = new ArrayList<>();

        offsets.add((long) out.size());
        writeObject(out, 1, "<< /Type /Catalog /Pages 2 0 R >>");

        offsets.add((long) out.size());
        writeObject(out, 2, "<< /Type /Pages /Kids [3 0 R] /Count 1 >>");

        offsets.add((long) out.size());
        writeObject(out, 3, "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>");

        offsets.add((long) out.size());
        String streamObj = "<< /Length " + streamBytes.length + " >>\nstream\n" ;
        streamObj += contentStream;
        streamObj += "\nendstream";
        writeObject(out, 4, streamObj);

        offsets.add((long) out.size());
        writeObject(out, 5, "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>");

        long xrefPosition = out.size();
        out.write("xref\n0 6\n".getBytes(StandardCharsets.US_ASCII));
        out.write("0000000000 65535 f \n".getBytes(StandardCharsets.US_ASCII));
        for (long off : offsets) {
            out.write(String.format("%010d 00000 n \n", off).getBytes(StandardCharsets.US_ASCII));
        }

        out.write("trailer\n".getBytes(StandardCharsets.US_ASCII));
        out.write("<< /Size 6 /Root 1 0 R >>\n".getBytes(StandardCharsets.US_ASCII));
        out.write("startxref\n".getBytes(StandardCharsets.US_ASCII));
        out.write((xrefPosition + "\n").getBytes(StandardCharsets.US_ASCII));
        out.write("%%EOF\n".getBytes(StandardCharsets.US_ASCII));

        return out.toByteArray();
    }

    private void writeObject(ByteArrayOutputStream out, int objNum, String content) throws IOException {
        String header = objNum + " 0 obj\n";
        out.write(header.getBytes(StandardCharsets.US_ASCII));
        out.write((content + "\n").getBytes(StandardCharsets.US_ASCII));
        out.write("endobj\n".getBytes(StandardCharsets.US_ASCII));
    }

    private String generateContentStream(List<String> lines) {
        StringBuilder sb = new StringBuilder();
        sb.append("BT /F1 12 Tf 72 780 Td (").append(escapePdfText(lines.get(0))).append(") Tj");
        for (int i = 1; i < lines.size(); i++) {
            sb.append(" 0 -14 Td (").append(escapePdfText(lines.get(i))).append(") Tj");
        }
        sb.append(" ET");
        return sb.toString();
    }
}