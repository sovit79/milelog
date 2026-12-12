import pypdfium2 as pdfium

pdf = pdfium.PdfDocument("build/sample-mileage-log-2026.pdf")
print("pages:", len(pdf))
for i in range(min(3, len(pdf))):
    page = pdf[i]
    bitmap = page.render(scale=2.0)
    img = bitmap.to_pil()
    out = f"build/sample-report-page{i + 1}.png"
    img.save(out)
    print("saved", out, img.size)
