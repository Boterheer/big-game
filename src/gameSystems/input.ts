import { scale, GLOBAL_SPRITE_SCALE, camera } from "../main";
import * as Editor from "./editor";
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

// Very simple keyboard detection
const keysPressed = new Set<KeyboardKey>();
const keysReleased = new Set<KeyboardKey>();
const keysDown = new Set<KeyboardKey>();

const numKeys: Partial<Record<KeyboardKey, number>> = {
    Digit0: 0,
    Digit1: 1,
    Digit2: 2,
    Digit3: 3,
    Digit4: 4,
    Digit5: 5,
    Digit6: 6,
    Digit7: 7,
    Digit8: 8,
    Digit9: 9
}

window.onkeydown = ev => {
    ev.preventDefault();
    if (ev.repeat) return;
    keysPressed.add(ev.code as KeyboardKey);
    keysDown.add(ev.code as KeyboardKey);
    if (Editor.isActive() && (numKeys[ev.code as KeyboardKey] != undefined))
        Editor.brushSwitch(numKeys[ev.code as KeyboardKey]!);
    if (ev.code == "KeyE")
        Editor.switchActive();
};
window.onkeyup = ev => {
    ev.preventDefault();
    keysReleased.add(ev.code as KeyboardKey);
    keysDown.delete(ev.code as KeyboardKey);
};
window.onwheel = ev => {
    ev.preventDefault();
    if (Editor.isActive()) Editor.cycleEntity(Math.sign(ev.deltaY));
};

// Very simple mouse detection
export type MouseButton = 0 | 1 | 2;
const mousePressed = new Set<MouseButton>();
const mouseReleased = new Set<MouseButton>();
const mouseDown = new Set<MouseButton>();

const mousePosition = { x: 0, y: 0 };
window.onmousedown = ev => {
    ev.preventDefault();
    mousePressed.add(ev.button as MouseButton);
    mouseDown.add(ev.button as MouseButton);
};
window.onmouseup = ev => {
    ev.preventDefault();
    mouseReleased.add(ev.button as MouseButton);
    mouseDown.delete(ev.button as MouseButton);
};
window.onmousemove = ev => {
    ev.preventDefault();
    mousePosition.x = ((ev.clientX-window.innerWidth/2)/scale)/GLOBAL_SPRITE_SCALE, mousePosition.y = ((ev.clientY-window.innerHeight/2)/scale)/GLOBAL_SPRITE_SCALE;
};

window.oncontextmenu = ev => ev.preventDefault();

// Very simple communication
export function updateInput() {
    keysPressed.clear();
    keysReleased.clear();
    mousePressed.clear();
    mouseReleased.clear();
}
export function isKeyDown(key: KeyboardKey) { return keysDown.has(key); }
export function isKeyPressed(key: KeyboardKey) { return keysPressed.has(key); }
export function isKeyReleased(key: KeyboardKey) { return keysReleased.has(key); }
export function getKeyAxis(neg: KeyboardKey, pos: KeyboardKey) { return ((isKeyDown(pos)?1:0)-(isKeyDown(neg)?1:0)); }

export function isMouseDown(button: MouseButton) { return mouseDown.has(button); }
export function isMousePressed(button: MouseButton) { return mousePressed.has(button); }
export function isMouseReleased(button: MouseButton) { return mouseReleased.has(button); }
export function getMousePos(): { readonly x: number, readonly y: number, readonly xy: [number, number] } { return { x: mousePosition.x, y: mousePosition.y, xy: [mousePosition.x, mousePosition.y] } }
export function getMousePosWorld(): { readonly x: number, readonly y: number, readonly xy: [number, number] } { return { x: mousePosition.x+camera.x, y: mousePosition.y+camera.y, xy: [mousePosition.x+camera.x, mousePosition.y+camera.y] } }