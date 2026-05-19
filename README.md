# AI Service Orchestrator for Informal Economy
**Team Name:** AiGineers

## Overview
This project is a hackathon-level MVP of an agentic AI system designed to bridge the gap between service providers in the informal economy and users in Pakistan. It supports English, Urdu, and Roman Urdu queries.

## Architecture
The system uses a **Multi-Agent Orchestration** architecture built with FastAPI and Groq Llama-3.

### Mobile Application Structure & Flow Diagram
```mermaid
graph TD
    A[Launch App] --> B[Portal Selection Screen]
    B -->|Select User Portal| C[User Registration / Login]
    B -->|Select Provider Portal| D[Provider Registration / Login]
    B -->|Select Admin Portal| E[Admin Stats Dashboard]
    
    C -->|Auth Success / Mock Gmail Login| F[Service at Home Dashboard]
    D -->|Auth Success| G[Provider Dashboard]
    
    subgraph Dashboard Screens [3-Tab Main Layout]
        F -->|Tab 1| H[Swarm Chatbot Tab]
        F -->|Tab 2| I[Services Directory Tab]
        F -->|Tab 3| J[User Profile Tab]
    end
    
    H -->|Input query / e.g. AC Repair in G-13| K[Spinning Antigravity Emblem]
    K -->|Triggers swarm| L[10-Agent swarming trace console]
    L -->|Final booking decision| M[Confirmed Booking Card & Reminder Alert]
    
    I -->|Browse Categories| N[Select Service Category]
    N -->|List candidate providers| O[View Provider Profile details]
    O -->|Manual Booking| P[Commit booking directly]
    
    J -->|Edit Information| Q[Update Name, Age, Location dropdown, Education]
    Q -->|Click Save| R[Update Local State & Sync DB]
    
    subgraph Backend Coordination [Orchestration & Database API]
        L & P & R -->|REST API calls| S[FastAPI Backend Server]
        S -->|Sync CRUD operations| T[Google Sheets Database]
        S -->|Fallback backup| U[Local JSON Database]
    end
```

### Agents
1. **Language Recognition Agent**: Identifies query language (Urdu, Roman Urdu, English).
2. **Intent Understanding Agent**: Parses multilingual queries into structured intent & budget constraints.
3. **Location Resolution Agent**: Maps sector/location names to target coordinate zones.
4. **Provider Discovery Agent**: Filters matching service providers from database resources.
5. **Behavioral Profiling Agent**: Calculates provider reliability metrics based on historical performance.
6. **Routing & ETA Agent**: Calculates distances and estimated travel times.
7. **Rate Negotiator Agent**: Analyzes budget limits against provider rate fees.
8. **Decision & Ranking Agent**: Ranks providers using unified scoring weights.
9. **Booking Agent**: Validates timeslot availability and creates bookings.
10. **Follow-Up & Reminder Agent**: Generates confirmation responses and schedules alarms.

## Tech Stack
- **Frontend:** Flutter
- **Backend:** FastAPI (Python)
- **AI:** Google Gemini API
- **Database:** Firebase (Simulation & Mock Data)

## Setup Instructions

### Backend Setup
1. Navigate to the `backend` directory.
2. Create a virtual environment:
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```
3. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
4. Configure environment variables in a `.env` file (see `.env.example`):
   ```env
   GEMINI_API_KEY=your_key
   ```
5. Run the server:
   ```bash
   python main.py
   ```

### Frontend Setup
1. Ensure Flutter is installed.
2. Navigate to the `frontend` directory.
3. Update `lib/services/api_service.dart` with your backend server's IP address.
4. Run the app:
   ```bash
   flutter run
   ```

## Example Queries
- **English**: "I need a plumber for my kitchen leak in Gulberg."
- **Roman Urdu**: "Mujhe electrician chahiye DHA phase 5 mein switch theek karne ke liye."
- **Urdu**: "مجھے لاہور میں صفائی کرنے والے کی ضرورت ہے۔"

## AI Reasoning Logs
The app features a transparency layer where users can see the "thought process" of each agent in real-time, enhancing trust in the AI orchestration.
