// LearnX Gemini Service
// FIXED: All AI calls now route through Flask backend (/api/ai/*)
// API key stays server-side only — no client-side key needed

const GeminiService = (() => {

  async function summarizeText(text) {
    const res = await fetch('/api/ai/summarize', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ text }),
      credentials: 'include'
    });
    if (!res.ok) throw new Error('Summarize failed');
    const data = await res.json();
    if (data.error) throw new Error(data.error);
    return data.summary || '';
  }

  async function getCodeHelp(snippet, question) {
    const res = await fetch('/api/ai/code-help', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ code: snippet, question }),
      credentials: 'include'
    });
    if (!res.ok) throw new Error('Code help failed');
    const data = await res.json();
    if (data.error) throw new Error(data.error);
    return data.help || '';
  }

  // FIX #5: generateMCQs now calls backend instead of direct Gemini API
  async function generateMCQs(content, count = 3) {
    const res = await fetch('/api/ai/generate-mcqs', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ content, numQuestions: count }),
      credentials: 'include'
    });
    if (!res.ok) throw new Error('MCQ generation failed');
    const data = await res.json();
    if (data.error) throw new Error(data.error);
    return data.questions || [];
  }

  async function aiChat(messages, systemPrompt) {
    const res = await fetch('/api/ai/chat', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ messages, systemPrompt }),
      credentials: 'include'
    });
    if (!res.ok) throw new Error('Chat failed');
    const data = await res.json();
    if (data.error) throw new Error(data.error);
    return data.reply || '';
  }

  return { summarizeText, getCodeHelp, generateMCQs, aiChat };
})();
