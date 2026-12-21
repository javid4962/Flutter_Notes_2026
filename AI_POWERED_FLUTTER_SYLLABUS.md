# Course Teaching Syllabus: AI-Powered Mobile Application Development Using Flutter

Use the [eight-level student path](docs/roadmap/README.md) alongside the ten teaching stages below. Demonstrate [integer division](dart_programming/01-Dart_Fundamentals/lessons/09-arithmetic-division-and-modulo.md) before asking learners to explain [cart prices](projects/shopping_cart/README.md).

A complete teaching roadmap for instructors and learners delivering or studying **"AI-powered Mobile Application Development using Flutter"** using the notes in this repository.

---

## Course Overview

- **Goal**: Train students to develop modern cross-platform mobile applications using **Flutter and Dart** while integrating **AI technologies** (Streaming Chat, Structured JSON Extraction, Tool-Calling Agents, Multimodal Vision & Voice, RAG, On-Device ML, and CI/CD).
- **10-Stage Course Roadmap**:
  1. Programming Fundamentals ([00](00-Course_Introduction_AI_Mobile_and_Flutter/Readme.md))
  2. Dart Programming Language ([Complete 12-Module Dart Track](dart_programming/README.md), [27](27-Dart_Essentials_for_Flutter/Readme.md))
  3. Flutter Fundamentals ([01](01-Flutter_SDK_Setup/Readme.md)–[26](26-Internationalization/Readme.md))
  4. State Management and Application Architecture ([28](28-Navigation_and_Deep_Linking/Readme.md), [29](29-State_Management/Readme.md), [33](33-Architecture_and_Monorepos/Readme.md))
  5. Back-end and API Integration ([30](30-Networking_and_APIs/Readme.md), [32](32-Backend_Integration_Firebase_Supabase_Custom/Readme.md))
  6. Database and Cloud Integration ([31](31-Local_Storage_and_Offline_Sync/Readme.md), [32](32-Backend_Integration_Firebase_Supabase_Custom/Readme.md))
  7. Advanced Mobile Application Development ([34](34-Device_Hardware_and_Platform_Channels/Readme.md), [35](35-Payments_Analytics_and_Auth_Flows/Readme.md), [37](37-Performance_Isolates_and_Rendering/Readme.md), [39](39-Web_Desktop_and_Embedded/Readme.md))
  8. Artificial Intelligence and Machine Learning Fundamentals ([00](00-Course_Introduction_AI_Mobile_and_Flutter/Readme.md), [41](41-AI_Foundations_and_LLM_Integration/Readme.md), [44](44-OnDevice_AI_and_ML_in_Flutter/Readme.md))
  9. AI Integration with Flutter ([41](41-AI_Foundations_and_LLM_Integration/Readme.md)–[45](45-AI_Production_Guardrails_and_Capstone/Readme.md))
  10. Deployment and Professional Development ([36](36-Testing_and_QA/Readme.md), [38](38-App_Security_and_Hardening/Readme.md), [40](40-Flavors_CICD_and_Deployment/Readme.md))

---

## Module-by-Module Teaching Schedule

| Unit | Session Focus | Notes Module | Live Classroom Demo | Student Lab / Deliverable |
| --- | --- | --- | --- | --- |
| **Unit 0** | Course Intro: AI, Mobile Approaches, Frameworks & Flutter Architecture | [00](00-Course_Introduction_AI_Mobile_and_Flutter/Readme.md) | Visual walkthrough of Flutter 3-layer architecture & AI mobile stack | Compare Native vs Flutter vs RN + draw AI app architecture |
| **Unit 1** | Flutter Setup, Widgets, Layouts & Forms | [01](01-Flutter_SDK_Setup/Readme.md)–[26](26-Internationalization/Readme.md) | Build responsive Material 3 shell with Navigation & Forms | Multi-screen starter app shell |
| **Unit 2** | Dart 3 Async, Routing, State & Networking | [27](27-Dart_Essentials_for_Flutter/Readme.md)–[32](32-Backend_Integration_Firebase_Supabase_Custom/Readme.md) | Riverpod/Bloc + `go_router` + `Dio` + Firebase/Supabase auth | Authenticated app reading/writing cloud DB |
| **Unit 3** | AI Foundations, Security & Streaming Chat | [41](41-AI_Foundations_and_LLM_Integration/Readme.md) | Proxy LLM via Firebase AI Logic / FastAPI + SSE `CancelToken` chat | Streaming Markdown Chat UI with Stop & Copy |
| **Unit 4** | Structured Output, Tool Calling & Agents | [42](42-Structured_Output_Tools_and_Agents/Readme.md) | Natural text → `ParsedExpense` JSON + `getOrderStatus` interactive card | Smart Expense Adder + Tool Confirmation Sheet |
| **Unit 5** | Multimodal Vision, Voice & RAG | [43](43-Multimodal_Vision_Voice_and_RAG/Readme.md) | Camera receipt scan + `speech_to_text` / `flutter_tts` + `pgvector` RAG | Voice & Photo AI Assistant with source citation chips |
| **Unit 6** | On-Device ML & Hybrid AI Routing | [44](44-OnDevice_AI_and_ML_in_Flutter/Readme.md) | Offline ML Kit OCR + Barcode + Isolate TFLite classifier | Hybrid Scanner (ML Kit offline → Cloud summary online) |
| **Unit 7** | Guardrails, Eval, Security & CI/CD Release | [36](36-Testing_and_QA/Readme.md)–[40](40-Flavors_CICD_and_Deployment/Readme.md), [45](45-AI_Production_Guardrails_and_Capstone/Readme.md) | Mocked AI stream widget test + GitHub Actions `--obfuscate` build | Passing test suite + signed `.aab` / Capstone demo |

---

## Teaching Tips for Instructors

1. **Always demonstrate the security rule early (Unit 3)**: Show how easy it is to extract hardcoded strings from an `.apk`, then show why **Firebase AI Logic + App Check** or a **Backend Proxy** is mandatory.
2. **Teach "Deterministic UI + Probabilistic AI"**: Emphasize `responseSchema` (Module `42`) and `sealed class Result<T>` (Module `33`) so students never trust raw unvalidated text from an LLM inside app logic.
3. **Show the Cost Difference in Unit 6**: Compare uploading a 4 MB raw photo to a cloud vision API vs running **ML Kit OCR on-device first** and sending 300 bytes of text to the LLM.
4. **Test Offline & Mocked Streams**: Require students to mock `AiAssistantService` in `flutter test` (Module `45`) so grading/CI runs without burning API keys.

---

## Capstone Project Rubric ("AI Smart Assistant App")

| Criteria | Weight | Expected Implementation |
| --- | --- | --- |
| **Clean Architecture & State** | 20% | Feature-first folders, Riverpod/Bloc, `go_router`, Material 3 theme |
| **Core AI Streaming & UX** | 20% | Token-by-token streaming, Markdown rendering, Stop Generating, error/retry states |
| **Structured Output / Tools / Multimodal** | 25% | At least 2 of: `responseSchema` JSON parsing, Tool Calling cards with confirmation, Vision/OCR, Voice (`STT`+`TTS`), or RAG citations |
| **Security & Backend Proxy** | 15% | Zero API keys in Flutter code; authenticated backend proxy or Firebase App Check + PII redaction |
| **Offline Cache & Testing** | 20% | Local history/cache (`drift`/`shared_preferences`) + mocked unit & widget tests passing `flutter test` |
