"""在五课时课程目录中运行，按课堂顺序合并学生放映页。"""

from pathlib import Path

from pypdf import PdfReader, PdfWriter


folder = Path(__file__).resolve().parent / "课件"
files = {
    2: ("02-指数方程.pdf", 14),
    3: ("03-圆反演取像.pdf", 10),
    4: ("04-两圆求交.pdf", 9),
    5: ("05-同一直线的两种像.pdf", 10),
    "图": ("第2至5课探究图.pdf", 13),
}

# 每段的第一项是来源，后面是从 1 开始的实际 PDF 页码。
sections = [
    ("第2课 复指数方程", [(2, *range(1, 10)), ("图", 1), (2, *range(10, 15))]),
    ("第3课 圆反演取像", [
        (3, 1, 2, 3), ("图", 2), (3, 4, 5, 6, 7), ("图", 2), (3, 8, 9, 10),
    ]),
    ("第4课 两圆求交", [
        (4, *range(1, 7)), ("图", 3), (4, 7, 8), ("图", 8), (4, 9),
    ]),
    ("第5课 放大一个点附近", [(5, 1, 2, 3), ("图", 1, 4, 10, 5, 6, 11)]),
    ("第2课备用 输出绕一圈", [("图", 7)]),
    ("第4课备用 夹在平行线间的圆", [("图", 9)]),
]

readers = {}
for source, (filename, expected) in files.items():
    reader = PdfReader(folder / filename)
    actual = len(reader.pages)
    if actual != expected:
        raise ValueError(f"{filename} 应有 {expected} 页，实际为 {actual} 页，请核对插页位置。")
    readers[source] = reader

writer = PdfWriter()
writer.add_metadata({"/Title": "复分析选修课 第2至5课课堂放映稿"})
for title, segments in sections:
    first_page = len(writer.pages)
    for source, *numbers in segments:
        for number in numbers:
            page = readers[source].pages[number - 1]
            writer.add_page(page, excluded_keys=("/Annots",))
    writer.add_outline_item(title, first_page)

writer.write(folder / "第2至5课_课堂放映稿.pdf")
