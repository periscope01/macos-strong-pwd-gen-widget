const REFRESH_INTERVAL_MS = 5 * 60 * 1000; // 5 minutes
let currentPasswords = [];
let mode = 'characters'; // 'characters' or 'words'
let timerInterval;
let startTime;

// Elements
const lengthSlider = document.getElementById('length-slider');
const lengthVal = document.getElementById('length-val');
const lengthLabel = document.getElementById('length-label');
const passwordList = document.getElementById('password-list');
const progressBar = document.getElementById('progress-bar');

const tabs = document.querySelectorAll('.tab');
const charSettings = document.getElementById('char-settings');
const wordSettings = document.getElementById('word-settings');
const wordLang = document.getElementById('word-lang');

// Checkboxes Character Mode
const chkUpper = document.getElementById('chk-upper');
const chkLower = document.getElementById('chk-lower');
const chkNum = document.getElementById('chk-num');
const chkSym = document.getElementById('chk-sym');
const chkCharRandomCase = document.getElementById('chk-char-random-case');

// Checkboxes Word Mode
const chkWordNum = document.getElementById('chk-word-num');
const chkWordSym = document.getElementById('chk-word-sym');
const chkWordCap = document.getElementById('chk-word-cap');
const chkWordRandomCase = document.getElementById('chk-word-random-case');

// Character sets
const upperSet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
const lowerSet = "abcdefghijklmnopqrstuvwxyz";
const numSet = "0123456789";
const symSet = "!@#$%^&*()_+~`|}{[]:;?><,./-=";

function generateCharPassword(length) {
    let pool = "";
    if (chkUpper.checked) pool += upperSet;
    if (chkLower.checked) pool += lowerSet;
    if (chkNum.checked) pool += numSet;
    if (chkSym.checked) pool += symSet;

    if (pool === "") {
        pool = lowerSet; // Fallback
        chkLower.checked = true;
    }

    let password = "";
    for (let i = 0; i < length; i++) {
        let char = pool.charAt(Math.floor(Math.random() * pool.length));
        if (chkCharRandomCase.checked) {
            char = Math.random() > 0.5 ? char.toUpperCase() : char.toLowerCase();
        }
        password += char;
    }
    return password;
}

function generateWordPassword(wordCount) {
    let words = [];
    const currentList = WORD_LISTS[wordLang.value] || WORD_LISTS['en'];
    for (let i = 0; i < wordCount; i++) {
        let word = currentList[Math.floor(Math.random() * currentList.length)];
        
        if (chkWordRandomCase.checked) {
            word = word.split('').map(c => Math.random() > 0.5 ? c.toUpperCase() : c.toLowerCase()).join('');
        } else if (chkWordCap.checked) {
            word = word.charAt(0).toUpperCase() + word.slice(1);
        }
        
        words.push(word);
    }
    
    let password = words.join('-');
    
    if (chkWordNum.checked) {
        password += Math.floor(Math.random() * 100);
    }
    if (chkWordSym.checked) {
        let sym = symSet.charAt(Math.floor(Math.random() * symSet.length));
        password += sym;
    }
    
    return password;
}

function calculateStrength(pwd) {
    let score = 0;
    if (pwd.length >= 8) score++;
    if (pwd.length >= 12) score++;
    if (pwd.length >= 16) score++;
    if (/[A-Z]/.test(pwd)) score++;
    if (/[0-9]/.test(pwd)) score++;
    if (/[^A-Za-z0-9]/.test(pwd)) score++;
    
    if (score < 3) return '#ef4444'; // Red
    if (score < 5) return '#f59e0b'; // Amber
    return '#10b981'; // Green
}

function generatePasswords() {
    currentPasswords = [];
    passwordList.innerHTML = '';
    
    const length = parseInt(lengthSlider.value);
    
    while (currentPasswords.length < 5) {
        let pwd = mode === 'characters' ? generateCharPassword(length) : generateWordPassword(length);
        if (currentPasswords.includes(pwd)) continue;
        
        let i = currentPasswords.length;
        currentPasswords.push(pwd);
        
        const item = document.createElement('div');
        item.className = 'password-item';
        item.style.animationDelay = `${i * 0.03}s`;
        
        const textContainer = document.createElement('div');
        textContainer.className = 'pwd-text-container';
        
        const strengthIndicator = document.createElement('div');
        strengthIndicator.className = 'strength-dot';
        strengthIndicator.style.backgroundColor = calculateStrength(pwd);
        
        const text = document.createElement('span');
        text.className = 'pwd-text';
        text.textContent = pwd;
        
        textContainer.appendChild(strengthIndicator);
        textContainer.appendChild(text);
        
        const badge = document.createElement('span');
        badge.className = 'copy-badge';
        badge.textContent = 'Copied!';
        
        item.appendChild(textContainer);
        item.appendChild(badge);
        
        item.addEventListener('click', () => copyToClipboard(pwd, item));
        
        passwordList.appendChild(item);
    }
    resetTimer();
}

function copyToClipboard(text, element) {
    // Try to use Swift native bridge, fallback to web clipboard
    if (window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.widgetAction) {
        window.webkit.messageHandlers.widgetAction.postMessage({action: 'copy', text: text});
    } else {
        navigator.clipboard.writeText(text).catch(err => console.log('Clipboard error:', err));
    }
    
    if (element) {
        element.classList.add('copied');
        setTimeout(() => element.classList.remove('copied'), 1500);
    }
}

function resetTimer() {
    startTime = Date.now();
    clearInterval(timerInterval);
    timerInterval = setInterval(updateTimer, 1000);
    updateTimer(); // Initial call
}

function updateTimer() {
    const elapsed = Date.now() - startTime;
    let remaining = Math.max(0, REFRESH_INTERVAL_MS - elapsed);
    
    const percentage = (remaining / REFRESH_INTERVAL_MS) * 100;
    progressBar.style.width = `${percentage}%`;
    
    if (remaining === 0) {
        generatePasswords();
    }
}

function setMode(newMode) {
    mode = newMode;
    tabs.forEach(tab => {
        if (tab.dataset.mode === mode) {
            tab.classList.add('active');
        } else {
            tab.classList.remove('active');
        }
    });
    
    if (mode === 'characters') {
        charSettings.classList.add('active');
        wordSettings.classList.remove('active');
        lengthSlider.min = 6;
        lengthSlider.max = 64;
        lengthSlider.value = 16;
        lengthLabel.innerHTML = `Length: <span id="length-val">16</span>`;
    } else {
        charSettings.classList.remove('active');
        wordSettings.classList.add('active');
        lengthSlider.min = 2;
        lengthSlider.max = 8;
        lengthSlider.value = 4;
        lengthLabel.innerHTML = `Words: <span id="length-val">4</span>`;
    }
    document.getElementById('length-val').textContent = lengthSlider.value;
    generatePasswords();
}

// Global function called by Swift Menu Bar Item
window.forceRefresh = function() {
    generatePasswords();
};

// Event Listeners
tabs.forEach(tab => {
    tab.addEventListener('click', () => setMode(tab.dataset.mode));
});

lengthSlider.addEventListener('input', (e) => {
    document.getElementById('length-val').textContent = e.target.value;
    generatePasswords();
});

document.getElementById('btn-refresh').addEventListener('click', generatePasswords);

document.getElementById('btn-copy-random').addEventListener('click', () => {
    const randomIdx = Math.floor(Math.random() * currentPasswords.length);
    const pwd = currentPasswords[randomIdx];
    const items = document.querySelectorAll('.password-item');
    if (items[randomIdx]) {
        items[randomIdx].scrollIntoView({ behavior: 'smooth', block: 'center' });
        copyToClipboard(pwd, items[randomIdx]);
    }
});

const toggles = document.querySelectorAll('input[type="checkbox"]');
toggles.forEach(t => t.addEventListener('change', generatePasswords));

wordLang.addEventListener('change', generatePasswords);

// Init
generatePasswords();
