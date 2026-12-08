# Structured JSON Output, Tool Calling & Mobile AI Agents

## Topics Covered

```txt
Why plain text breaks mobile UIs
Structured JSON Output (responseSchema & responseMimeType)
Parsing AI JSON into strongly typed Dart models
Function / Tool Calling architecture
Handling the Tool-Call execution loop in Flutter/Backend
Generative & Actionable UI Cards (Order Cards, Booking Confirmations)
Human-in-the-loop safety confirmations
Multi-step Mobile AI Agent state machine
Schema validation, retries & hallucination handling
Common mistakes & practice tasks
```

---

# 1. Introduction

Chat bubbles are only the beginning. Truly useful **AI-powered mobile apps** turn messy natural language into **structured data** and **real app actions**—such as filling a form automatically, searching your product database, or booking an appointment with a confirmation card.

```txt
Plain Text LLM   ──▶ Paragraph of text (hard for Dart code to parse reliably)
Structured JSON  ──▶ Validated JSON matching your Dart `fromJson()` model
Tool Calling     ──▶ AI invokes your Dart/backend functions & renders interactive UI cards
```

---

# 2. Structured JSON Output (`responseSchema`)

Instead of begging an LLM *"Please reply only in JSON"* (which still fails occasionally with extra markdown fences), enforce a **JSON Schema** at the API level (`responseMimeType: 'application/json'` + `responseSchema`).

## 2.1 Example Use Case: Natural-Language Expense Extractor

User types: `"Spent 450 rupees on biryani at Paradise yesterday"`  
Model returns guaranteed JSON:

```json
{
  "title": "Biryani at Paradise",
  "amount": 450.0,
  "currency": "INR",
  "category": "Food"
}
```

## 2.2 Defining Schema with `firebase_ai` / Gemini

```dart
import 'dart:convert';
import 'package:firebase_ai/firebase_ai.dart';

class ParsedExpense {
  final String title;
  final double amount;
  final String category;

  const ParsedExpense({
    required this.title,
    required this.amount,
    required this.category,
  });

  factory ParsedExpense.fromJson(Map<String, dynamic> json) => ParsedExpense(
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        category: json['category'] as String,
      );
}

Future<ParsedExpense> extractExpense(String note) async {
  final expenseSchema = Schema.object(
    properties: {
      'title': Schema.string(description: 'Short merchant or item description'),
      'amount': Schema.number(description: 'Numeric expense amount'),
      'category': Schema.enumString(
        enumValues: ['Food', 'Travel', 'Shopping', 'Bills', 'Other'],
      ),
    },
  );

  final model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-2.5-flash',
    generationConfig: GenerationConfig(
      temperature: 0.1, // Low temperature for accurate extraction
      responseMimeType: 'application/json',
      responseSchema: expenseSchema,
    ),
  );

  final response = await model.generateContent([Content.text(note)]);
  final map = jsonDecode(response.text!) as Map<String, dynamic>;
  return ParsedExpense.fromJson(map);
}
```

Now your Flutter screen can immediately pre-fill an `ExpenseFormScreen` or save directly to `drift` SQLite!

---

# 3. Function / Tool Calling

**Tool Calling** lets an LLM say: *"I need live data from your app/database before I can answer"* or *"Run this action on the user's behalf."*

```txt
1. User: "Where is my order #104?"
2. LLM sees declared tool `getOrderStatus(orderId)` -> responds with FunctionCall('getOrderStatus', {'orderId': '104'})
3. App/Backend runs real DB/API query -> gets {status: "Out for delivery", eta: "15 mins"}
4. App sends FunctionResponse back to LLM (and/or renders an interactive OrderStatusCard!)
5. LLM replies naturally: "Your order #104 is out for delivery and arrives in 15 mins."
```

## 3.1 Declaring Tools in Dart (`FunctionDeclaration`)

```dart
final getOrderTool = FunctionDeclaration(
  'getOrderStatus',
  'Fetches live delivery status and ETA for a customer order ID.',
  parameters: {
    'orderId': Schema.string(description: 'Order ID such as 104 or ORD-104'),
  },
);

final addToCartTool = FunctionDeclaration(
  'addToCart',
  'Adds a menu item to the user shopping cart.',
  parameters: {
    'itemName': Schema.string(),
    'quantity': Schema.integer(),
  },
);
```

## 3.2 Executing the Tool-Call Loop Safely

```dart
Future<({String reply, Map<String, dynamic>? uiCard})> runToolAgent({
  required GenerativeModel model,
  required String userPrompt,
}) async {
  final chat = model.startChat();
  var response = await chat.sendMessage(Content.text(userPrompt));

  Map<String, dynamic>? cardData;

  while (response.functionCalls.isNotEmpty) {
    final call = response.functionCalls.first;

    if (call.name == 'getOrderStatus') {
      final orderId = call.args['orderId'] as String;
      // Call your real backend repository here
      final orderResult = {
        'orderId': orderId,
        'status': 'Out for delivery',
        'eta': '15 mins',
      };
      cardData = {'type': 'order_card', ...orderResult};

      response = await chat.sendMessage(
        Content.functionResponse(call.name, orderResult),
      );
    } else {
      response = await chat.sendMessage(
        Content.functionResponse(call.name, {'error': 'Unknown tool'}),
      );
    }
  }

  return (reply: response.text ?? '', uiCard: cardData);
}
```

---

# 4. Generative & Actionable UI Cards in Flutter

Don't force mobile users to read plain text when a native Flutter widget is 10x clearer! Map structured tool payloads to rich Flutter cards inside your chat `ListView`:

```dart
Widget buildAiMessageCard(Map<String, dynamic> payload) {
  return switch (payload['type']) {
    'order_card' => Card(
        child: ListTile(
          leading: const Icon(Icons.local_shipping, color: Colors.green),
          title: Text('Order #${payload['orderId']}'),
          subtitle: Text('${payload['status']} • ETA ${payload['eta']}'),
          trailing: TextButton(onPressed: () {}, child: const Text('Track')),
        ),
      ),
    _ => const SizedBox.shrink(),
  };
}
```

---

# 5. Human-in-the-Loop Safety Confirmations

> [!IMPORTANT]
> Never let an AI agent execute **destructive or financial actions** (deleting records, transferring money, placing paid orders, sending emails) automatically!

Always pause the agent loop and present a confirmation sheet:

```dart
Future<bool> confirmAiAction(BuildContext context, String actionSummary) async {
  final approved = await showModalBottomSheet<bool>(
    context: context,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_user, size: 40, color: Colors.orange),
          const SizedBox(height: 12),
          const Text('Confirm AI Action', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(actionSummary, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Approve'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
  return approved == true;
}
```

---

# 6. Mobile AI Agent State Machine

Model agent progress explicitly with a `sealed class AgentStep` so users always know what the AI is doing:

```dart
sealed class AgentStep {}
class AgentIdle extends AgentStep {}
class AgentThinking extends AgentStep {}
class AgentRunningTool extends AgentStep {
  final String toolName;
  AgentRunningTool(this.toolName);
}
class AgentAwaitingApproval extends AgentStep {
  final String summary;
  AgentAwaitingApproval(this.summary);
}
class AgentDone extends AgentStep {
  final String reply;
  AgentDone(this.reply);
}
```

---

# 6A. Agent Tool-Calling Loop & Runnable Expense Parser Demo

```mermaid
flowchart TD
    User["User Prompt ('Where is my order #102?')"] --> Model["LLM + Declared Tools"]
    Model -->|"Returns text"| Final["Display Reply in Chat"]
    Model -->|"Requests FunctionCall + Args"| Guard{"Destructive or Financial Action?"}
    Guard -->|"Yes (e.g., placeOrder)"| HITL["Show Confirmation BottomSheet"]
    HITL -->|"Rejected"| Abort["Send Cancelled Status to LLM"]
    HITL -->|"Approved"| Exec["Execute Dart / Backend Tool"]
    Guard -->|"No (Read-only)"| Exec
    Exec --> Loop{"steps < 5?"}
    Loop -->|"Yes"| Model
    Loop -->|"No"| Cap["Stop & Show Fallback"]
```

Complete dependency-free Flutter UI demonstrating **Smart Form Auto-Fill** from structured JSON parsing:

```dart
import 'dart:convert';
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: SmartExpenseDemo()));

class ParsedExpense {
  const ParsedExpense({required this.title, required this.amount, required this.category});
  final String title;
  final double amount;
  final String category;

  factory ParsedExpense.fromAiJson(String raw) {
    final cleaned = raw.replaceAll('```json', '').replaceAll('```', '').trim();
    final map = jsonDecode(cleaned) as Map<String, dynamic>;
    final amount = (map['amount'] as num?)?.toDouble() ?? 0;
    if (amount <= 0) throw const FormatException('Amount must be positive');
    return ParsedExpense(
      title: (map['title'] as String?) ?? 'Expense',
      amount: amount,
      category: (map['category'] as String?) ?? 'Other',
    );
  }
}

class SmartExpenseDemo extends StatefulWidget {
  const SmartExpenseDemo({super.key});
  @override
  State<SmartExpenseDemo> createState() => _SmartExpenseDemoState();
}

class _SmartExpenseDemoState extends State<SmartExpenseDemo> {
  final _inputCtrl = TextEditingController(text: 'Uber ride to airport 420');
  ParsedExpense? _parsed;
  String? _error;

  void _simulateAiExtract() {
    // Simulates validated JSON returned by Gemini responseSchema / OpenAI Structured Outputs
    const simulatedJson = '{"title": "Uber to Airport", "amount": 420, "category": "Transport"}';
    try {
      setState(() {
        _parsed = ParsedExpense.fromAiJson(simulatedJson);
        _error = null;
      });
    } catch (e) {
      setState(() => _error = 'Invalid AI output: $e');
    }
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Structured JSON Expense Card')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _inputCtrl, decoration: const InputDecoration(labelText: 'Natural Input')),
            const SizedBox(height: 12),
            FilledButton(onPressed: _simulateAiExtract, child: const Text('Parse with AI Schema')),
            const SizedBox(height: 16),
            if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
            if (_parsed != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.receipt_long),
                  title: Text(_parsed!.title),
                  subtitle: Text('Category: ${_parsed!.category}'),
                  trailing: Text('\$${_parsed!.amount.toStringAsFixed(0)}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
```

### Code Explanation

| Line / Symbol | What It Does |
| --- | --- |
| `cleaned = raw.replaceAll(...)` | Defensively strips markdown backticks in case an LLM ignores strict JSON mode |
| `(map['amount'] as num?)?.toDouble()` | Safely handles both JSON integers (`420`) and decimals (`420.5`) |
| `if (amount <= 0) throw ...` | Enforces Dart domain invariants *after* JSON parsing before saving or rendering |

---

# 7. Handling Schema Errors & Hallucinations

1. **Always validate parsed fields in Dart** (e.g. `amount > 0`, `category` in allowed list) even when using `responseSchema`.
2. **Limit max tool-loop iterations** (e.g., `int steps = 0; while (... && steps < 5)`) so a confused model cannot loop forever and burn tokens.
3. **Strip accidental markdown fences** if using a provider without strict schema mode (`raw.replaceAll('```json', '').replaceAll('```', '').trim()`).

---

# 8. Common Beginner Mistakes

1. **Letting AI call `deleteAccount` or `placeOrder` without user confirmation**: Always require Human-in-the-Loop approval.
2. **Infinite `while (functionCalls.isNotEmpty)` loops**: Always enforce a max step counter.
3. **Using `temperature: 0.9` for JSON extraction**: Keep temperature low (`0.0–0.2`) for structured outputs.

---

# 9. Practice Tasks

1. Build a "Smart Expense Adder" where a single `TextField` parses natural text (`"Uber 240"` → `ParsedExpense`) into a pre-filled form.
2. Declare two tools (`searchMenu` and `getOrderStatus`) and render custom Flutter `Card` widgets when those tools fire.
3. Add a `showModalBottomSheet` confirmation gate before `addToCart` executes.

<details>
<summary>View Sample Solution (Task 2 — Bounded Agent Loop with Max Step Cap)</summary>

```dart
Future<String> runAgentLoop(AiClient client, String prompt) async {
  var steps = 0;
  var response = await client.sendPrompt(prompt);
  while (response.toolCall != null && steps < 5) {
    steps++;
    final toolResult = await executeToolSafely(response.toolCall!);
    response = await client.sendToolResult(response.toolCall!.id, toolResult);
  }
  return response.text ?? 'Completed after $steps tool steps.';
}
```

</details>

---

# 9A. Quick Check & Interview Questions

<details>
<summary>1. Why should temperature be near 0.0 when extracting structured JSON?</summary>

Lower temperature makes token sampling deterministic and strictly follows your JSON schema keys/enums, whereas higher temperature increases creative paraphrasing and invalid key names.

</details>

<details>
<summary>2. What is Human-in-the-Loop (HITL) and when is it mandatory?</summary>

HITL pauses an agent before executing irreversible or financial side effects (payments, deleting records, sending emails) so the user can inspect exact parameters inside a bottom sheet or dialog and tap **Approve** or **Cancel**.

</details>

<details>
<summary>3. Why cap tool-calling loops with a step counter like steps &lt; 5?</summary>

If a tool returns an error or empty search result repeatedly, an uncapped agent can enter an infinite retry loop, burning API quota and freezing the chat indicator.

</details>

---

# 10. Quick Revision & Final Summary

```txt
responseSchema     → guarantees structured JSON matching your Dart models
Tool Calling       → lets the LLM query your DB/APIs dynamically
Actionable Cards   → render rich Flutter widgets from tool results
Human-in-the-Loop  → always confirm financial/destructive actions in UI
Max step guard     → cap agent loops (e.g., <= 5) to prevent runaway costs
```

---

⬅️ [Previous: Module 41](../41-AI_Foundations_and_LLM_Integration/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 43](../43-Multimodal_Vision_Voice_and_RAG/Readme.md) ➡️
