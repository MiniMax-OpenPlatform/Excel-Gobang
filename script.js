const BOARD_SIZE = 15;
const EMPTY = 0;
const BLACK = 1; // Player
const WHITE = 2; // Computer

let board = [];
let moveHistory = []; // Stack to store moves for Undo: {x, y, player, value}
let currentPlayer = BLACK;
let gameActive = true;
let selectedCell = null; // {x, y}

// Expose for debugging
window.board = board;
window.currentPlayer = currentPlayer;
window.gameActive = gameActive;

const gridElement = document.getElementById('grid');
const colHeadersElement = document.getElementById('column-headers');
const rowHeadersElement = document.getElementById('row-headers');
const nameBox = document.getElementById('name-box');
const formulaInput = document.getElementById('formula-input');
const statusText = document.getElementById('status-text');

// Tabs
const undoTab = document.getElementById('undo-tab');
const clearTab = document.getElementById('clear-tab');

function initGame() {
    board = Array(BOARD_SIZE).fill().map(() => Array(BOARD_SIZE).fill(EMPTY));
    moveHistory = [];
    currentPlayer = BLACK;
    gameActive = true;
    selectedCell = null;

    renderGridStructure();
    updateStatus();

    // Select A1 by default
    selectCell(0, 0);
}

function renderGridStructure() {
    gridElement.innerHTML = '';
    colHeadersElement.innerHTML = '';
    rowHeadersElement.innerHTML = '';

    // Column Headers (A-O)
    for (let i = 0; i < BOARD_SIZE; i++) {
        const char = String.fromCharCode(65 + i); // A, B, C...
        const header = document.createElement('div');
        header.classList.add('col-header');
        header.textContent = char;
        colHeadersElement.appendChild(header);
    }

    // Row Headers (1-15)
    for (let i = 0; i < BOARD_SIZE; i++) {
        const header = document.createElement('div');
        header.classList.add('row-header');
        header.textContent = i + 1;
        rowHeadersElement.appendChild(header);
    }

    // Grid Cells
    for (let y = 0; y < BOARD_SIZE; y++) {
        for (let x = 0; x < BOARD_SIZE; x++) {
            const cell = document.createElement('div');
            cell.classList.add('cell');
            cell.dataset.x = x;
            cell.dataset.y = y;
            cell.addEventListener('click', handleCellClick);
            gridElement.appendChild(cell);
        }
    }
}

function handleCellClick(e) {
    const x = parseInt(e.target.dataset.x);
    const y = parseInt(e.target.dataset.y);

    selectCell(x, y);

    if (!gameActive || currentPlayer !== BLACK) return;

    makeMove(x, y);
}

function selectCell(x, y) {
    // Remove previous selection
    const prevSelected = document.querySelector('.cell.selected');
    if (prevSelected) prevSelected.classList.remove('selected');

    // Add new selection
    const index = y * BOARD_SIZE + x;
    const cell = gridElement.children[index];
    cell.classList.add('selected');
    selectedCell = { x, y };

    // Update Name Box (e.g., A1)
    const colChar = String.fromCharCode(65 + x);
    nameBox.textContent = `${colChar}${y + 1}`;

    // Update Formula Bar
    const cellValue = board[y][x] === EMPTY ? '' : cell.textContent;
    formulaInput.textContent = cellValue;
}

function makeMove(x, y) {
    if (board[y][x] !== EMPTY) return;

    // Generate random number 0.01 - 999.99
    const randomVal = (Math.random() * 999.98 + 0.01).toFixed(2);

    board[y][x] = currentPlayer;

    // Update UI
    const index = y * BOARD_SIZE + x;
    const cell = gridElement.children[index];
    cell.textContent = randomVal;
    cell.classList.add(currentPlayer === BLACK ? 'black' : 'white');

    // Update Formula Bar if selected
    if (selectedCell && selectedCell.x === x && selectedCell.y === y) {
        formulaInput.textContent = randomVal;
    }

    // Record History
    moveHistory.push({ x, y, player: currentPlayer, value: randomVal });

    if (checkWin(x, y, currentPlayer)) {
        gameActive = false;
        statusText.textContent = `${currentPlayer === BLACK ? 'Player' : 'Computer'} Wins!`;
        // Delay alert slightly to allow the last move to render
        setTimeout(() => {
            showModal(`${currentPlayer === BLACK ? 'Player' : 'Computer'} Wins!`);
        }, 50);
        return;
    }

    currentPlayer = currentPlayer === BLACK ? WHITE : BLACK;
    updateStatus();

    if (currentPlayer === WHITE) {
        setTimeout(computerMove, 500);
    }
}

function undoLastRound() {
    if (!gameActive && moveHistory.length > 0) {
        // Allow undo even if game over to continue playing? 
        // Let's allow it.
        gameActive = true;
    }

    if (moveHistory.length === 0) return;

    // We need to undo until it's player's turn again.
    // If it's currently White's turn (computer thinking), we shouldn't undo probably, or just undo player's last move.
    // But usually computer moves instantly.
    // If it's Black's turn, it means Computer just moved. So we undo Computer + Player.

    // Undo Computer Move
    if (currentPlayer === BLACK && moveHistory.length > 0) {
        const last = moveHistory.pop();
        clearCell(last.x, last.y);
    }

    // Undo Player Move
    if (moveHistory.length > 0) {
        const last = moveHistory.pop();
        clearCell(last.x, last.y);
    }

    currentPlayer = BLACK;
    updateStatus();
}

function clearCell(x, y) {
    board[y][x] = EMPTY;
    const index = y * BOARD_SIZE + x;
    const cell = gridElement.children[index];
    cell.textContent = '';
    cell.classList.remove('black', 'white');

    if (selectedCell && selectedCell.x === x && selectedCell.y === y) {
        formulaInput.textContent = '';
    }
}

function updateStatus() {
    if (!gameActive) return;
    statusText.textContent = currentPlayer === BLACK ? "Ready" : "Calculating...";
}

// --- AI Logic (Same as before) ---
function computerMove() {
    if (!gameActive) return;

    let bestScore = -Infinity;
    let bestMoves = [];

    for (let y = 0; y < BOARD_SIZE; y++) {
        for (let x = 0; x < BOARD_SIZE; x++) {
            if (board[y][x] === EMPTY) {
                const score = evaluatePosition(x, y);
                if (score > bestScore) {
                    bestScore = score;
                    bestMoves = [{ x, y }];
                } else if (score === bestScore) {
                    bestMoves.push({ x, y });
                }
            }
        }
    }

    if (bestMoves.length > 0) {
        const move = bestMoves[Math.floor(Math.random() * bestMoves.length)];
        makeMove(move.x, move.y);
    }
}

function evaluatePosition(x, y) {
    const attackScore = evaluateLine(x, y, WHITE);
    const defenseScore = evaluateLine(x, y, BLACK);
    return attackScore + defenseScore;
}

function evaluateLine(x, y, player) {
    let totalScore = 0;
    const directions = [[1, 0], [0, 1], [1, 1], [1, -1]];

    for (let [dx, dy] of directions) {
        let count = 1;
        let openEnds = 0;

        // Forward
        let i = 1;
        let blockedForward = false;
        while (true) {
            const nx = x + dx * i;
            const ny = y + dy * i;
            if (nx < 0 || nx >= BOARD_SIZE || ny < 0 || ny >= BOARD_SIZE) {
                blockedForward = true; break;
            }
            if (board[ny][nx] === player) count++;
            else if (board[ny][nx] === EMPTY) break;
            else { blockedForward = true; break; }
            i++;
        }

        // Backward
        i = 1;
        let blockedBackward = false;
        while (true) {
            const nx = x - dx * i;
            const ny = y - dy * i;
            if (nx < 0 || nx >= BOARD_SIZE || ny < 0 || ny >= BOARD_SIZE) {
                blockedBackward = true; break;
            }
            if (board[ny][nx] === player) count++;
            else if (board[ny][nx] === EMPTY) break;
            else { blockedBackward = true; break; }
            i++;
        }

        if (!blockedForward) openEnds++;
        if (!blockedBackward) openEnds++;

        if (count >= 5) totalScore += 100000;
        else if (count === 4) {
            if (openEnds === 2) totalScore += 10000;
            else if (openEnds === 1) totalScore += 1000;
        } else if (count === 3) {
            if (openEnds === 2) totalScore += 500;
            else if (openEnds === 1) totalScore += 100;
        } else if (count === 2) {
            if (openEnds === 2) totalScore += 50;
            else if (openEnds === 1) totalScore += 10;
        }
    }
    return totalScore;
}

function checkWin(x, y, player) {
    const directions = [[1, 0], [0, 1], [1, 1], [1, -1]];
    for (let [dx, dy] of directions) {
        let count = 1;
        let i = 1;
        while (true) {
            const nx = x + dx * i; const ny = y + dy * i;
            if (nx < 0 || nx >= BOARD_SIZE || ny < 0 || ny >= BOARD_SIZE || board[ny][nx] !== player) break;
            count++; i++;
        }
        i = 1;
        while (true) {
            const nx = x - dx * i; const ny = y - dy * i;
            if (nx < 0 || nx >= BOARD_SIZE || ny < 0 || ny >= BOARD_SIZE || board[ny][nx] !== player) break;
            count++; i++;
        }
        if (count >= 5) return true;
    }
    return false;
}

// Custom Modal Logic
const modalOverlay = document.getElementById('custom-modal');
const modalMessage = document.getElementById('modal-message');
const modalOkBtn = document.getElementById('modal-ok');
const modalCancelBtn = document.getElementById('modal-cancel');
const modalCloseBtn = document.querySelector('.modal-close');

let modalCallback = null;

function showModal(message, isConfirm = false, callback = null) {
    modalMessage.textContent = message;
    modalOverlay.classList.remove('hidden');
    modalCallback = callback;

    if (isConfirm) {
        modalCancelBtn.classList.remove('hidden');
        modalOkBtn.focus();
    } else {
        modalCancelBtn.classList.add('hidden');
        modalOkBtn.focus();
    }
}

function closeModal() {
    modalOverlay.classList.add('hidden');
    modalCallback = null;
}

modalOkBtn.addEventListener('click', () => {
    if (modalCallback) modalCallback(true);
    closeModal();
});

modalCancelBtn.addEventListener('click', () => {
    if (modalCallback) modalCallback(false);
    closeModal();
});

modalCloseBtn.addEventListener('click', () => {
    if (modalCallback) modalCallback(false);
    closeModal();
});

// Event Listeners for Tabs
undoTab.addEventListener('click', () => {
    undoLastRound();
});

clearTab.addEventListener('click', () => {
    showModal("Clear board and restart?", true, (confirmed) => {
        if (confirmed) {
            initGame();
        }
    });
});

// Start game
initGame();
