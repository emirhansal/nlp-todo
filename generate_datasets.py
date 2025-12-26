import os
import csv

# ---------- Ayarlar ----------
BASE_DIR = "data/raw"
OUTPUT_DIR = "data/processed"

CATEGORY_DIR = os.path.join(BASE_DIR, "categories")
PRIORITY_DIR = os.path.join(BASE_DIR, "priorities")

CATEGORY_CSV = os.path.join(OUTPUT_DIR, "category_dataset.csv")
PRIORITY_CSV = os.path.join(OUTPUT_DIR, "priority_dataset.csv")

# CSV başlıkları
CATEGORY_HEADER = ["text", "category"]
PRIORITY_HEADER = ["text", "priority"]


def read_txt_file(filepath):
    """Bir txt dosyasını okuyup boş olmayan satırları döner."""
    with open(filepath, "r", encoding="utf-8") as f:
        lines = [line.strip() for line in f.readlines()]
        lines = [l for l in lines if l]  # boş satırları temizle
    return lines


def create_dataset(input_dir, output_csv, header, label_type):
    """
    input_dir → içinde .txt dosyaları olan klasör
    output_csv → üretilecek CSV dosyası
    header → ["text", "category"] veya ["text", "priority"]
    label_type → "category" veya "priority"
    """

    rows = []

    for filename in os.listdir(input_dir):
        if not filename.endswith(".txt"):
            continue

        label_name = os.path.splitext(filename)[0]  # shopping.txt → shopping

        filepath = os.path.join(input_dir, filename)
        examples = read_txt_file(filepath)

        print(f"[OK] {filename} içinden {len(examples)} örnek alındı.")

        for text in examples:
            rows.append([text, label_name])

    # Klasör yoksa oluştur
    os.makedirs(os.path.dirname(output_csv), exist_ok=True)

    # CSV yaz
    with open(output_csv, "w", encoding="utf-8", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(header)
        writer.writerows(rows)

    print(f"\n➡ CSV oluşturuldu: {output_csv}")
    print(f"Toplam örnek sayısı: {len(rows)}\n")


def main():
    print("\n=== CATEGORY DATASET OLUŞTURULUYOR ===")
    create_dataset(CATEGORY_DIR, CATEGORY_CSV, CATEGORY_HEADER, "category")

    print("\n=== PRIORITY DATASET OLUŞTURULUYOR ===")
    create_dataset(PRIORITY_DIR, PRIORITY_CSV, PRIORITY_HEADER, "priority")


if __name__ == "__main__":
    main()
