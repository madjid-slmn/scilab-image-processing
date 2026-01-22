# 🖼️ Traitement d’Images avec Scilab

## 📌 Description
Ce projet est une application graphique de **traitement d’images développée sous Scilab**.  
Il permet de charger une image, d’appliquer différents **filtres**, **transformations** et **opérations mathématiques**, puis de sauvegarder le résultat.

Projet réalisé dans le cadre du **Master 1 Informatique – et Big Data (M1 IBD)**.

---

## 👤 Auteur
- **Nom** : SELMANE Madjid  


---

## 🛠️ Technologies utilisées
- **Scilab**
- **IPCV Toolbox (Image Processing and Computer Vision)**

---

## ⚙️ Fonctionnalités principales

### 📥 Import / Export
- Charger une image
- Sauvegarder l’image traitée
- Réinitialiser l’image originale

### 🎨 Transformations
- Rotation 90°
- Rotation par angle libre
- Flip horizontal / vertical
- Cisaillement

### 🎚️ Ajustements
- Luminance (+ / −)
- Contraste
- Seuillage

### 📊 Histogramme
- Affichage de l’histogramme
- Calcul de la dynamique
- Égalisation de l’histogramme

### 🧪 Filtres
- Conversion RGB → Gris
- Conversion RGB → HSV
- Image négative
- Filtre moyenneur
- Filtre gaussien
- Filtre médian
- Filtre passe-haut

### 🔍 Détection de contours
- Sobel
- Prewitt
- Laplacien

### ➕➖ Opérations sur images
- Addition de deux images
- Soustraction de deux images
- Multiplication par coefficient

---

## ▶️ Exécution du projet
1. Ouvrir **Scilab**
2. Installer la toolbox IPCV si nécessaire :
   ```scilab
   atomsInstall("IPCV")
   atomsLoad("IPCV")

