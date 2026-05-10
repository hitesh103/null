# null

A minimalist, high-signal productivity dashboard designed to be used as a live wallpaper. It features real-time progress tracking for the Day, Month, and Year, alongside a simple task management system.

## Features
- **Minimalist Aesthetic:** Deep black background with high-contrast white typography.
- **Live Progress:** Visual percentage bars for Day, Month, and Year.
- **Task Management:** Categorized tasks for "Today", "This Week", and "This Month".
- **Responsive Design:** Works as a desktop app, web dashboard, or live wallpaper.

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- A web browser (Chrome/Edge/Safari)
- **macOS:** [Plash](https://sindresorhus.com/plash) (for live wallpaper)
- **Windows:** [Lively Wallpaper](https://rocksdanister.github.io/lively/) (for live wallpaper)

### Installation
1. Clone the repository:
   ```bash
   git clone git@github.com:hitesh103/null.git
   cd null
   ```
2. Get dependencies:
   ```bash
   flutter pub get
   ```

---

## 🖥️ Usage as Live Wallpaper

### 1. Build the Web App
The wallpaper functionality works by serving the project as a local web app.
```bash
flutter build web --release
```

### 2. Serve Locally
You need to keep a local server running for the wallpaper to update.

**Option A: Using Python (Built-in on Mac/Linux)**
```bash
python3 -m http.server --directory build/web 8080
```

**Option B: Using Node.js**
```bash
npx serve build/web
```

---

### 🍏 Setup on macOS (using Plash)
1. Install **Plash** from the Mac App Store.
2. Click the Plash icon in the Menu Bar -> **Add Website...**
3. Enter your local URL: `http://localhost:8080` (or the port you used).
4. To interact with your tasks: Click the Plash icon -> **Browsing Mode**.

### 🪟 Setup on Windows (using Lively Wallpaper)
1. Install **Lively Wallpaper** from the Microsoft Store or GitHub.
2. Open Lively and click **Add Wallpaper (+ icon)**.
3. Under "Select File", click **Browse** and navigate to `build/web/index.html`.
4. *Note:* If the page appears blank, use the "URL" option in Lively and point it to your local server (`http://localhost:8080`).

---

## 🛠️ Development
To run the app in debug mode:
```bash
flutter run -d chrome
```

## License
MIT
