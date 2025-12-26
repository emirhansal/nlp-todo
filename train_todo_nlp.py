import os
import json
import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split

import tensorflow as tf
from tensorflow.keras.preprocessing.text import Tokenizer
from tensorflow.keras.preprocessing.sequence import pad_sequences
from tensorflow.keras import layers, models


# ==========================
#   AYARLAR
# ==========================

DATA_DIR = "data/processed"
MODEL_DIR = "data/models"
CONFIG_DIR = "data/config"

CATEGORY_CSV = os.path.join(DATA_DIR, "category_dataset.csv")
PRIORITY_CSV = os.path.join(DATA_DIR, "priority_dataset.csv")

VOCAB_SIZE = 5000
MAX_LEN = 20
EMBED_DIM = 128
BATCH_SIZE = 16
EPOCHS = 50  # veri sayına göre artırıp azaltabilirsin


os.makedirs(MODEL_DIR, exist_ok=True)
os.makedirs(CONFIG_DIR, exist_ok=True)


# ==========================
#   YARDIMCI FONKSİYONLAR
# ==========================

def load_dataset(csv_path, text_col, label_col):
    df = pd.read_csv(csv_path)
    df = df.dropna(subset=[text_col, label_col])
    texts = df[text_col].astype(str).tolist()
    labels = df[label_col].astype(str).tolist()
    return texts, labels


def build_label_map(labels):
    """String label listesinden label->id ve id->label map çıkarır."""
    unique_labels = sorted(list(set(labels)))
    label2id = {label: idx for idx, label in enumerate(unique_labels)}
    id2label = {idx: label for label, idx in label2id.items()}
    return label2id, id2label


def texts_to_sequences(tokenizer, texts, max_len):
    seqs = tokenizer.texts_to_sequences(texts)
    padded = pad_sequences(seqs, maxlen=max_len, padding="post", truncating="post")
    return padded


def build_model(num_classes, vocab_size=VOCAB_SIZE, max_len=MAX_LEN, embed_dim=EMBED_DIM):
    model = models.Sequential([
        layers.Embedding(vocab_size, embed_dim, input_length=max_len),
        layers.Conv1D(128, 5, activation='relu'),
        layers.GlobalMaxPooling1D(),
        layers.Dense(128, activation="relu"),
        layers.Dropout(0.5),
        layers.Dense(64, activation="relu"),
        layers.Dropout(0.3),
        layers.Dense(num_classes, activation="softmax")
    ])
    model.compile(
        loss="sparse_categorical_crossentropy",
        optimizer=tf.keras.optimizers.Adam(learning_rate=0.001),
        metrics=["accuracy"]
    )
    return model


def save_json(obj, path):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(obj, f, ensure_ascii=False, indent=2)


def convert_to_tflite_from_keras(model, tflite_path, quantize=False):
    """Keras model objesini direkt TFLite'a çevirir - dynamic batch size ile."""
    # Model'in layer yapısını al
    num_classes = model.layers[-1].units
    vocab_size = model.layers[0].input_dim
    embed_dim = model.layers[0].output_dim
    
    # Yeni model oluştur - dynamic batch size ile
    export_model = models.Sequential([
        layers.Input(shape=(MAX_LEN,), batch_size=None),  # Explicit dynamic batch size
        layers.Embedding(vocab_size, embed_dim),
        layers.Conv1D(128, 5, activation='relu'),
        layers.GlobalMaxPooling1D(),
        layers.Dense(128, activation="relu"),
        layers.Dropout(0.5),
        layers.Dense(64, activation="relu"),
        layers.Dropout(0.3),
        layers.Dense(num_classes, activation="softmax")
    ])
    
    # Trained model'in weight'lerini kopyala
    export_model.set_weights(model.get_weights())
    
    # TFLite'a çevir
    converter = tf.lite.TFLiteConverter.from_keras_model(export_model)
    if quantize:
        converter.optimizations = [tf.lite.Optimize.DEFAULT]
    tflite_model = converter.convert()
    
    with open(tflite_path, "wb") as f:
        f.write(tflite_model)
    print(f"[OK] TFLite kaydedildi: {tflite_path}")




# ==========================
#   ANA AKIŞ
# ==========================

def main():
    # 1) CSV'leri yükle
    print("=== Veriler yükleniyor ===")
    cat_texts, cat_labels_str = load_dataset(CATEGORY_CSV, "text", "category")
    pri_texts, pri_labels_str = load_dataset(PRIORITY_CSV, "text", "priority")

    print(f"Kategori örnek sayısı: {len(cat_texts)}")
    print(f"Priority örnek sayısı: {len(pri_texts)}")

    # 2) Label map'leri çıkar ve kaydet
    cat_label2id, cat_id2label = build_label_map(cat_labels_str)
    pri_label2id, pri_id2label = build_label_map(pri_labels_str)

    save_json(cat_label2id, os.path.join(CONFIG_DIR, "category_label_map.json"))
    save_json(pri_label2id, os.path.join(CONFIG_DIR, "priority_label_map.json"))

    print("[OK] Label map'ler kaydedildi.")

    # 3) Tokenizer: kategori + priority tüm textleri birlikte kullan
    print("\n=== Tokenizer eğitiliyor ===")
    all_texts = cat_texts + pri_texts
    tokenizer = Tokenizer(num_words=VOCAB_SIZE, oov_token="<OOV>")
    tokenizer.fit_on_texts(all_texts)

    word_index = tokenizer.word_index
    # Sadece VOCAB_SIZE limitine kadar kullanmak isteyebilirsin, Flutter tarafında da buna göre bakarsın
    save_json(word_index, os.path.join(CONFIG_DIR, "word_index.json"))
    print(f"[OK] word_index.json kaydedildi. Kelime sayısı: {len(word_index)}")

    # 4) Textleri sequence'e çevir

    # Kategori dataset
    X_cat = texts_to_sequences(tokenizer, cat_texts, MAX_LEN)
    y_cat = np.array([cat_label2id[l] for l in cat_labels_str], dtype="int32")

    # Priority dataset
    X_pri = texts_to_sequences(tokenizer, pri_texts, MAX_LEN)
    y_pri = np.array([pri_label2id[l] for l in pri_labels_str], dtype="int32")

    # 5) Train/Validation split
    X_cat_train, X_cat_val, y_cat_train, y_cat_val = train_test_split(
        X_cat, y_cat, test_size=0.2, random_state=42
    )
    X_pri_train, X_pri_val, y_pri_train, y_pri_val = train_test_split(
        X_pri, y_pri, test_size=0.2, random_state=42
    )

    # 6) Kategori modeli
    print("\n=== Kategori modeli eğitiliyor ===")
    num_cat_classes = len(cat_label2id)
    cat_model = build_model(num_cat_classes)

    cat_model.summary()

    early_stop = tf.keras.callbacks.EarlyStopping(
        monitor='val_loss',
        patience=10,
        restore_best_weights=True
    )

    cat_model.fit(
        X_cat_train,
        y_cat_train,
        validation_data=(X_cat_val, y_cat_val),
        batch_size=BATCH_SIZE,
        epochs=EPOCHS,
        callbacks=[early_stop],
        verbose=2
    )

    # Keras formatında .keras dosyası olarak kaydetmek istersen:
    cat_model_path = os.path.join(MODEL_DIR, "category_model.keras")
    cat_model.save(cat_model_path)
    print(f"[OK] Kategori modeli kaydedildi: {cat_model_path}")

    # TFLite'a çevir
    convert_to_tflite_from_keras(
        cat_model,
        os.path.join(MODEL_DIR, "todo_category.tflite"),
        quantize=False  # istersen True yaparak quantization da deneyebilirsin
    )


    # 7) Priority modeli
    print("\n=== Priority modeli eğitiliyor ===")
    num_pri_classes = len(pri_label2id)
    pri_model = build_model(num_pri_classes)

    pri_model.summary()

    early_stop_pri = tf.keras.callbacks.EarlyStopping(
        monitor='val_loss',
        patience=10,
        restore_best_weights=True
    )

    pri_model.fit(
        X_pri_train,
        y_pri_train,
        validation_data=(X_pri_val, y_pri_val),
        batch_size=BATCH_SIZE,
        epochs=EPOCHS,
        callbacks=[early_stop_pri],
        verbose=2
    )

    pri_model_path = os.path.join(MODEL_DIR, "priority_model.keras")
    pri_model.save(pri_model_path)
    print(f"[OK] Priority modeli kaydedildi: {pri_model_path}")

    convert_to_tflite_from_keras(
        pri_model,
        os.path.join(MODEL_DIR, "todo_priority.tflite"),
        quantize=False
    )


    print("\n=== İşlem tamamlandı! ===")
    print("Üretilen dosyalar:")
    print(" - models/todo_category.tflite")
    print(" - models/todo_priority.tflite")
    print(" - config/word_index.json")
    print(" - config/category_label_map.json")
    print(" - config/priority_label_map.json")


if __name__ == "__main__":
    main()
