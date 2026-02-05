# Design Document for Monica Chrome Extension

## 1. Architecture Overview
The extension is built on the **Chrome Manifest V3** architecture. It employs a centralized Service Worker for background orchestration, Content Scripts for page interaction, and React-based UI views for user interaction.

### High-Level Diagram
```mermaid
graph TD
    User[User Interaction]
    subgraph "Chrome Extension"
        Popup[Popup (React)]
        SidePanel[Side Panel (React)]
        CS[Content Script]
        SW[Service Worker (Background.js)]
    end
    subgraph "External World"
        WebPage[Target Web Page]
        MonicaServer[Monica Backend API]
    end

    User -->|Clicks Icon| Popup
    User -->|Key Command| SidePanel
    User -->|Selects Text| CS
    
    CS -->|DOM Manipulation| WebPage
    CS -->|Messages| SW
    
    SidePanel -->|Messages| SW
    Popup -->|Messages| SW
    
    SW -->|API Calls (Fetch)| MonicaServer
    SW -->|State Updates| Storage
```

## 2. Component Design

### 2.1 Background Service (`background.js`)
- **Role:** The central controller.
- **Responsibilities:**
  - Handles extension lifecycle events (install, update).
  - Manages context menus creation.
  - Listens for keyboard commands (`Ctrl+M`).
  - Proxies network requests to `monica.im` servers to overcome CORS or handle authentication securely.
  - Manages the `sidePanel` state (opening/closing).

### 2.2 Content Scripts (`content.js` + `content.css`)
- **Role:** The bridge to the web page.
- **Responsibilities:**
  - Injected into all pages (`<all_urls>`).
  - Detects text selection and rendering floating action buttons.
  - Reads page content for "Summarize Page" context.
  - Communicates with the Service Worker via `chrome.runtime.sendMessage`.
  - Renders overlay UI (e.g., small tooltips or inline rewrites) if applicable.

### 2.3 UI Components (Views)
The UI is likely built with a modern framework (React/Preact) bundled into the output files.
- **Popup (`monicaPopup.html`):**
  - Lightweight entry point.
  - Shows quick actions or recent chat history.
- **Side Panel (`sidePanel.html`):**
  - The primary persistent interface.
  - Allows multitasking alongside the web page.
  - Reuses the main chat application logic.
- **Chat Tab (`chatTab.html`):**
  - A full-screen immersive view.
  - Useful for long-form content generation or complex tasks.

### 2.4 Data Storage
- **`chrome.storage.local / sync`:** Used to persist user settings (e.g., preferred language, model selection) and temporary conversation states.

## 3. Communication Flow

1.  **User Trigger:** User selects text on a page.
2.  **Detection:** `content.js` detects the `mouseup` event and checks if text is selected.
3.  **Action:** User clicks the floating Monica icon.
4.  **Message Passing:** `content.js` sends a message `open_sidebar_with_context` to `background.js`.
5.  **Execution:** `background.js` executes `chrome.sidePanel.open` (or sends a message to the open side panel) and passes the selected text.
6.  **Processing:** The Side Panel UI receives the text and initiates a chat completion request via `background.js` (or directly if allowed) to the Monica Server.
7.  **Response:** The server streams the response back, which is displayed in the Side Panel.

## 4. Security & Permissions
- **`<all_urls>`:** Strictly required to read page content for summarization.
- **`externally_connectable`:** Whitelists `https://monica.im/*` to allow the web app to trigger extension actions (e.g., "Install Successful" login handshake).
