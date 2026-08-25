//#region KeyboardKey union
export type KeyboardKey =
    | "AltLeft" | "AltRight" | "ControlLeft" | "ControlRight" | "MetaLeft" | "MetaRight" | "ShiftLeft" | "ShiftRight"
    | "Backquote"
    | "Backslash"
    | "BracketLeft"
    | "BracketRight"
    | "Comma"
    | "Digit0"
    | "Digit1"
    | "Digit2"
    | "Digit3"
    | "Digit4"
    | "Digit5"
    | "Digit6"
    | "Digit7"
    | "Digit8"
    | "Digit9"
    | "Equal"
    | "IntlBackslash"
    | "IntlRo"
    | "IntlYen"
    | "KeyA"
    | "KeyB"
    | "KeyC"
    | "KeyD"
    | "KeyE"
    | "KeyF"
    | "KeyG"
    | "KeyH"
    | "KeyI"
    | "KeyJ"
    | "KeyK"
    | "KeyL"
    | "KeyM"
    | "KeyN"
    | "KeyO"
    | "KeyP"
    | "KeyQ"
    | "KeyR"
    | "KeyS"
    | "KeyT"
    | "KeyU"
    | "KeyV"
    | "KeyW"
    | "KeyX"
    | "KeyY"
    | "KeyZ"
    | "Minus"
    | "Period"
    | "Quote"
    | "Semicolon"
    | "Slash"
    | "Backspace" | "CapsLock" | "ContextMenu" | "Enter" | "Space" | "Tab"
    | "Delete" | "End" | "Help" | "Home" | "Insert" | "PageDown" | "PageUp"
    | "ArrowDown" | "ArrowLeft" | "ArrowRight" | "ArrowUp"
    | "NumLock"
    | "Numpad0"
    | "Numpad1"
    | "Numpad2"
    | "Numpad3"
    | "Numpad4"
    | "Numpad5"
    | "Numpad6"
    | "Numpad7"
    | "Numpad8"
    | "Numpad9"
    | "NumpadAdd"
    | "NumpadBackspace"
    | "NumpadClear"
    | "NumpadClearEntry"
    | "NumpadComma"
    | "NumpadDecimal"
    | "NumpadDivide"
    | "NumpadEnter"
    | "NumpadEqual"
    | "NumpadHash"
    | "NumpadMemoryAdd"
    | "NumpadMemoryClear"
    | "NumpadMemoryRecall"
    | "NumpadMemoryStore"
    | "NumpadMemorySubtract"
    | "NumpadMultiply"
    | "NumpadParenLeft"
    | "NumpadParenRight"
    | "NumpadStar"
    | "NumpadSubtract"
    | "Escape"
    | "F1"
    | "F2"
    | "F3"
    | "F4"
    | "F5"
    | "F6"
    | "F7"
    | "F8"
    | "F9"
    | "F10"
    | "F11"
    | "F12"
    | "Fn"
    | "FnLock"
    | "PrintScreen"
    | "ScrollLock"
    | "Pause";
//#endregion

const keysPressed = new Set<KeyboardKey>();
const keysReleased = new Set<KeyboardKey>();
const keysDown = new Set<KeyboardKey>();

onkeydown = ev => {
    ev.preventDefault();
    if (ev.repeat) return;
    keysPressed.add(ev.code as KeyboardKey);
    keysDown.add(ev.code as KeyboardKey);
}
onkeyup = ev => {
    ev.preventDefault();
    keysReleased.add(ev.code as KeyboardKey);
    keysDown.delete(ev.code as KeyboardKey);
}

onmousedown = ev => {
    ev.preventDefault();
}
onmouseup = ev => {
    ev.preventDefault();
}

oncontextmenu = ev => ev.preventDefault();

export function updateInput() {
    keysPressed.clear();
    keysReleased.clear();
}
export function isKeyDown(key: KeyboardKey) { return keysDown.has(key); }
export function isKeyPressed(key: KeyboardKey) { return keysPressed.has(key); }
export function isKeyReleased(key: KeyboardKey) { return keysReleased.has(key); }
export function getKeyAxis(neg: KeyboardKey, pos: KeyboardKey) { return ((isKeyDown(pos)?1:0)-(isKeyDown(neg)?1:0)); }