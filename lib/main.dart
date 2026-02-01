import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

void main() => runApp(const MaterialApp(home: InvoiceApp()));

class InvoiceApp extends StatefulWidget {
  const InvoiceApp({super.key});
  @override
  State<InvoiceApp> createState() => _InvoiceAppState();
}

class _InvoiceAppState extends State<InvoiceApp> {
  // Required Minimum Fields
  final invController = TextEditingController(text: "RDB002");
  final vehicleController = TextEditingController(text: "MP09GH9324");
  final weightController = TextEditingController(text: "4000");
  final amountController = TextEditingController(text: "50.00");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Tax Invoice"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildInput(invController, "Invoice Number"),
              _buildInput(vehicleController, "Vehicle Number"),
              _buildInput(weightController, "Weight / Quantity", isNum: true),
              _buildInput(amountController, "Rate / Amount", isNum: true),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: Colors.blueAccent,
                ),
                onPressed: _generateAndPreview,
                child: const Text("GENERATE & PREVIEW PDF", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController controller, String label, {bool isNum = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: isNum ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );
  }

  Future<void> _generateAndPreview() async {
    final pdf = pw.Document();
    final dateStr = DateFormat('dd/MM/yyyy').format(DateTime.now());

    double qty = double.tryParse(weightController.text) ?? 0;
    double rate = double.tryParse(amountController.text) ?? 0;
    double subTotal = qty * rate;
    double gst = subTotal * 0.09;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Container(
            // FIX: Use decoration to add a border
            decoration: pw.BoxDecoration(border: pw.Border.all(width: 1)),
            child: pw.Column(
              children: [
                pw.Container(
                  padding: const pw.EdgeInsets.all(5),
                  decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide())),
                  // FIX: Use pw.TextStyle for bold formatting
                  child: pw.Center(child: pw.Text("TAX INVOICE", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18))),
                ),
                // Header Table
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    pw.TableRow(children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text("Consignor Name: RUDRANSH TRADING\nInvoice No: ${invController.text}")),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text("Dated: $dateStr\nVehicle No: ${vehicleController.text}")),
                    ]),
                  ],
                ),
                // Main Items Grid
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                      children: [
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text("Description")),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text("Qty")),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text("Rate")),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text("Total")),
                      ],
                    ),
                    pw.TableRow(children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text("CHADDAR")),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(weightController.text)),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(amountController.text)),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(subTotal.toStringAsFixed(2))),
                    ]),
                  ],
                ),
                // Totals Table
                pw.Container(
                  alignment: pw.Alignment.centerRight,
                  child: pw.SizedBox(
                    width: 200,
                    child: pw.Table(
                      border: pw.TableBorder.all(),
                      children: [
                        pw.TableRow(children: [pw.Text(" Sub Total: "), pw.Text(" ${subTotal.toStringAsFixed(2)} ")]),
                        pw.TableRow(children: [pw.Text(" CGST (9%): "), pw.Text(" ${gst.toStringAsFixed(2)} ")]),
                        pw.TableRow(children: [pw.Text(" SGST (9%): "), pw.Text(" ${gst.toStringAsFixed(2)} ")]),
                        pw.TableRow(children: [
                          pw.Text(" Grand Total: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                          pw.Text(" ${(subTotal + (gst * 2)).toStringAsFixed(2)} ")
                        ]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }
}