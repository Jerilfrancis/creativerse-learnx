// LearnX Chatbot Component
// Migrated from: src/components/Chatbot.tsx (React + TypeScript)
// Migrated to:   src/components/Chatbot.js  (Vanilla JS)
// AI calls go through Flask /api/ai/* — API key stays server-side only

function renderChatbot() {
  const user = Auth.getUser();
  if (!user) return;

  const container = document.getElementById('chatbot-root');
  if (!container) return;

  container.innerHTML = `
    <button class="chatbot-trigger" id="chatbot-trigger" title="Open AI Tutor">
      <span style="display:block;width:28px;height:28px;">${Icons.MessageCircle}</span>
    </button>
    <div class="chatbot-window hidden" id="chatbot-window">
      <div class="chatbot-header">
        <div class="chatbot-header-info">
          <div class="chatbot-avatar">
            <span style="display:block;width:24px;height:24px;">${Icons.Sparkles}</span>
          </div>
          <div>
            <div class="chatbot-name">LearnX AI Tutor</div>
            <div class="chatbot-status">
              <div class="chatbot-dot"></div>
              <span class="chatbot-status-text">Online</span>
            </div>
          </div>
        </div>
        <button class="chatbot-close" id="chatbot-close">
          <span style="display:block;width:20px;height:20px;">${Icons.X}</span>
        </button>
      </div>
      <div class="chatbot-messages" id="chatbot-messages">
        <div class="chat-msg bot">
          <div class="chat-msg-avatar bot">
            <span style="display:block;width:18px;height:18px;">${Icons.Bot}</span>
          </div>
          <div class="chat-bubble bot">Hello! I am your LearnX AI Tutor. How can I help you today?</div>
        </div>
      </div>
      <div class="chatbot-input">
        <input type="text" id="chatbot-input-field" placeholder="Ask me anything..." autocomplete="off"/>
        <button class="chatbot-send" id="chatbot-send">
          <span style="display:block;width:20px;height:20px;">${Icons.Send}</span>
        </button>
      </div>
    </div>
  `;

  const trigger  = document.getElementById('chatbot-trigger');
  const win      = document.getElementById('chatbot-window');
  const closeBtn = document.getElementById('chatbot-close');
  const inputEl  = document.getElementById('chatbot-input-field');
  const sendBtn  = document.getElementById('chatbot-send');
  const messages = document.getElementById('chatbot-messages');
  const history  = [];

  trigger.addEventListener('click', () => {
    win.classList.toggle('hidden');
    if (!win.classList.contains('hidden')) inputEl.focus();
  });
  closeBtn.addEventListener('click', () => win.classList.add('hidden'));

  function appendMessage(text, sender) {
    const isBot = sender === 'bot';
    const div = document.createElement('div');
    div.className = `chat-msg ${sender}`;
    div.innerHTML = `
      <div class="chat-msg-avatar ${sender}">
        <span style="display:block;width:18px;height:18px;">${isBot ? Icons.Bot : Icons.User}</span>
      </div>
      <div class="chat-bubble ${sender}">${escapeHtml(text).replace(/\n/g, '<br>')}</div>`;
    messages.appendChild(div);
    messages.scrollTop = messages.scrollHeight;
  }

  function showTyping() {
    const div = document.createElement('div');
    div.className = 'chat-msg bot';
    div.id = 'typing-indicator';
    div.innerHTML = `
      <div class="chat-msg-avatar bot">
        <span style="display:block;width:18px;height:18px;">${Icons.Bot}</span>
      </div>
      <div class="chat-typing"><span></span><span></span><span></span></div>`;
    messages.appendChild(div);
    messages.scrollTop = messages.scrollHeight;
  }

  async function sendMessage() {
    const text = inputEl.value.trim();
    if (!text) return;
    appendMessage(text, 'user');
    history.push({ role: 'user', content: text });
    inputEl.value = '';
    inputEl.disabled = true;
    sendBtn.disabled = true;
    showTyping();
    try {
      const res = await fetch('/api/ai/chat', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          messages: history,
          systemPrompt: `You are a helpful AI tutor for LearnX. The user is a ${user.role}. Be concise and encouraging.`
        }),
        credentials: 'include'
      });
      document.getElementById('typing-indicator')?.remove();
      if (res.ok) {
        const data = await res.json();
        const reply = data.reply || 'Sorry, no response received.';
        history.push({ role: 'assistant', content: reply });
        appendMessage(reply, 'bot');
      } else {
        appendMessage('Sorry, an error occurred. Please try again.', 'bot');
      }
    } catch {
      document.getElementById('typing-indicator')?.remove();
      appendMessage('Unable to connect. Please check your connection.', 'bot');
    } finally {
      inputEl.disabled = false;
      sendBtn.disabled = false;
      inputEl.focus();
    }
  }

  sendBtn.addEventListener('click', sendMessage);
  inputEl.addEventListener('keydown', e => {
    if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); sendMessage(); }
  });
}

window.addEventListener('auth-change', () => {
  const root = document.getElementById('chatbot-root');
  if (!root) return;
  const user = Auth.getUser();
  if (user) renderChatbot();
  else root.innerHTML = '';
});
