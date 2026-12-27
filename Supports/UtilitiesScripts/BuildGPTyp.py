def build_typst_story(txt_path: str, out_path: str = None, gp_num:str = "00"):
    with open(txt_path, "r", encoding="utf-8") as f:
        lines = [line.rstrip("\n") for line in f]

    paragraphs = []
    current_sentences = []

    for line in lines:
        stripped = line.strip()
        if stripped.startswith("#"):   # 新增：跳过块头注释
            continue
        if not stripped:
            # 遇到空行，结束当前段落
            if current_sentences:
                paragraphs.append(current_sentences)
                current_sentences = []
        else:
            current_sentences.append(line)
    # 收尾最后一段
    if current_sentences:
        paragraphs.append(current_sentences)

    # 拼接 typst 文本
    parts = []
    for para in paragraphs:
        sent_lines = ",\n      ".join(f'story-sentence("{s}")' for s in para)
        parts.append(f"    story-paragraph(\n      {sent_lines},\n    )")

    body = ",\n".join(parts)
    typst_code = f"""#import "../Template.typ": *
// Paragraphs: 000-000
#let gp{gp_num:02d} = {{
  story-group(
{body}
  )
}}"""

    if out_path:
        with open(out_path, "w", encoding="utf-8") as fw:
            fw.write(typst_code)
    return typst_code


if __name__ == "__main__":
    gp_num = 1
    in_file = f".\\Supports\\UtilitiesScripts\\input.txt"
    out_file = f".\\Supports\\UtilitiesScripts\\gp{gp_num:02d}.typ"
    res = build_typst_story(in_file, out_file, gp_num)
    print(res)