# 🍿 PopCorn — APK Android (TWA)

Ce projet génère une application Android native qui ouvre
**https://steady-starlight-abf391.netlify.app** en plein écran,
exactement comme Twitter ou TikTok.

---

## ✅ Méthode RECOMMANDÉE — GitHub Actions (sans rien installer)

### Étape 1 — Créer un dépôt GitHub

1. Va sur https://github.com/new
2. Nom du dépôt : `popcorn-apk`
3. Visibilité : **Private**
4. Clique **Create repository**

### Étape 2 — Uploader ce dossier

Dans le terminal (ou GitHub Desktop) :

```bash
cd popcorn_apk
git init
git add .
git commit -m "Initial commit — PopCorn TWA"
git remote add origin https://github.com/TON_USERNAME/popcorn-apk.git
git push -u origin main
```

### Étape 3 — GitHub Actions build l'APK automatiquement

Dès que tu pousses le code, GitHub Actions lance le build.
Va dans l'onglet **Actions** de ton dépôt → clique sur le workflow
**Build PopCorn APK** → télécharge `popcorn-debug.apk` dans les artefacts.

⏱️ Le build prend environ **3 à 5 minutes**.

---

## 🔐 Étape 4 — Générer un Keystore (signature APK)

Le keystore sert à signer l'APK (obligatoire pour le Play Store).
**À faire UNE SEULE FOIS**, puis garder précieusement.

```bash
keytool -genkey -v \
  -keystore popcorn-release.jks \
  -alias popcorn \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000
```

Il te pose des questions : nom, organisation, pays (FR), mot de passe.
Note bien le mot de passe — il ne peut pas être récupéré.

### Récupérer le SHA256 (pour assetlinks.json)

```bash
keytool -list -v \
  -keystore popcorn-release.jks \
  -alias popcorn
```

Copie la ligne `SHA256:` → colle-la dans :
- `app/src/main/res/values/strings.xml` (champ `sha256_cert_fingerprints`)
- `assetlinks.json` (même champ)

### Encoder le keystore en base64

```bash
base64 -i popcorn-release.jks | pbcopy   # Mac
base64 popcorn-release.jks | xclip       # Linux
```

### Ajouter les secrets dans GitHub

Va dans ton dépôt → **Settings** → **Secrets and variables** → **Actions** → **New repository secret** :

| Nom du secret    | Valeur                          |
|------------------|---------------------------------|
| `KEYSTORE_B64`   | Le base64 du keystore           |
| `KEY_ALIAS`      | `popcorn`                       |
| `KEY_PASSWORD`   | Ton mot de passe de clé         |
| `STORE_PASSWORD` | Ton mot de passe du keystore    |

Ensuite dans `.github/workflows/build.yml`, décommente les blocs
**Build Release APK** et **Upload Release APK**.

---

## 🌐 Étape 5 — Déployer assetlinks.json sur Netlify

Ce fichier permet à Android de vérifier que l'APK appartient
bien à ton domaine.

1. Crée le dossier `.well-known/` à la racine de ton site Netlify
2. Mets-y le fichier `assetlinks.json` (avec ton vrai SHA256)
3. Redéploie sur Netlify

Vérifie que c'est accessible ici :
https://steady-starlight-abf391.netlify.app/.well-known/assetlinks.json

Pour que Netlify serve ce fichier correctement, ajoute dans `netlify.toml` :

```toml
[[headers]]
  for = "/.well-known/assetlinks.json"
  [headers.values]
    Content-Type = "application/json"
    Access-Control-Allow-Origin = "*"
```

---

## 📱 Étape 6 — Installer l'APK sur ton téléphone

### Pour tester (APK debug)
1. Sur ton Android : **Paramètres** → **Sécurité** → **Sources inconnues** → Activer
2. Transfère `app-debug.apk` sur le téléphone
3. Ouvre le fichier et installe

### Pour le Play Store (APK release signé)
1. Va sur https://play.google.com/console
2. Crée une application → Upload l'APK release
3. Remplis la fiche (description, captures d'écran)
4. Soumets pour validation (~3 jours)

---

## 📁 Structure du projet

```
popcorn_apk/
├── .github/
│   └── workflows/
│       └── build.yml          ← Build automatique GitHub Actions
├── app/
│   ├── build.gradle           ← Config du module Android
│   ├── proguard-rules.pro
│   └── src/main/
│       ├── AndroidManifest.xml ← Cœur de l'app (URL, permissions)
│       └── res/
│           ├── values/
│           │   ├── colors.xml  ← #F5C518 jaune PopCorn
│           │   ├── strings.xml ← Nom app + SHA256
│           │   └── styles.xml  ← Thème plein écran
│           └── xml/
│               └── network_security_config.xml
├── gradle/wrapper/
│   └── gradle-wrapper.properties
├── assetlinks.json             ← À déployer sur Netlify (.well-known/)
├── build.gradle
├── gradlew / gradlew.bat
├── settings.gradle
└── README.md
```

---

## ❓ FAQ

**L'APK s'ouvre mais affiche la barre d'URL Chrome ?**
→ Le fichier `assetlinks.json` n'est pas encore déployé ou le SHA256 ne correspond pas.

**Le build GitHub Actions échoue ?**
→ Vérifie que `gradlew` a les droits d'exécution (`chmod +x gradlew`) et que le fichier est commité.

**Comment mettre à jour l'app ?**
→ Tu modifies ton site Netlify. L'app est automatiquement à jour au prochain chargement. Pas besoin de republier sur le Play Store.

**L'app demande-t-elle les permissions au démarrage ?**
→ Oui — toutes les permissions déclarées dans `AndroidManifest.xml` (micro, caméra, notifications, stockage) seront demandées par Android au moment où l'app en a besoin, et par la modale PWA au premier lancement.
