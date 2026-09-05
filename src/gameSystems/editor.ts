import { Sprite } from "pixi.js";
import { Entity, type IPlaceable } from "../entityBases/entity";
import { Player } from "../entityBases/player";
import { Npc } from "../entityBases/npc";
import { camera, container, GAME_SIZE, GLOBAL_SPRITE_SCALE } from "../main";
import * as Input from "./input";
import { Flower } from "../entities/flower";
import { Vine } from "../entities/vine";
import { Grass } from "../entities/grass";
import { Dirt } from "../entities/dirt";

const brushes: Record<number, IPlaceable[]> = {
    0: [Player],
    1: [Grass, Dirt],
    2: [Npc],
    3: [Flower, Vine]
};

type PlacedEnt = { x: number, y: number, r: number, sx: number, sy: number, brush: [number, number, number] };
const ents: PlacedEnt[] = [];
const sprites = new Map<PlacedEnt, Sprite>();

// This is still vibe-coded but it's actually coded really well and doesn't seem to have bugs, it's also coded in my "coding style" which is nice.
// I feel bad for how simple this system actually is but I was kinda stuck. I'm happy with the result so I'll just keep the copilot code.
const HASH_CELL_SIZE = 64;
const spatialHash = new Map<string, Set<PlacedEnt>>();
const visibleEnts = new Set<PlacedEnt>();

function getKey(x: number, y: number) {
    return `${Math.floor(x/HASH_CELL_SIZE)},${Math.floor(y/HASH_CELL_SIZE)}`;
}
function addHash(ent: PlacedEnt) {
    const key = getKey(ent.x, ent.y);
    let cell = spatialHash.get(key);
    if (!cell) {
        cell = new Set<PlacedEnt>();
        spatialHash.set(key, cell);
    }
    cell.add(ent);
}
function removeHash(ent: PlacedEnt) {
    const key = getKey(ent.x, ent.y);
    const cell = spatialHash.get(key);
    if (!cell) return;
    cell.delete(ent);
    if (cell.size == 0) spatialHash.delete(key);
}
export function queryPlacedRect(x: number, y: number, width: number, height: number): Set<PlacedEnt> {
    const result = new Set<PlacedEnt>();

    const left = Math.floor((x-width/2)/HASH_CELL_SIZE);
    const right = Math.floor((x+width/2)/HASH_CELL_SIZE);
    const top = Math.floor((y-height/2)/HASH_CELL_SIZE);
    const bottom = Math.floor((y+height/2)/HASH_CELL_SIZE);
    for (let cellY = top; cellY <= bottom; cellY++) for (let cellX = left; cellX <= right; cellX++) {
        for (const ent of spatialHash.get(`${cellX},${cellY}`) ?? []) {
            if (Math.abs(ent.x-x)*2 < width && Math.abs(ent.y-y)*2 < height) result.add(ent);
        }
    }
    return result;
}

function updateVisible() {
    const visibleNow = queryPlacedRect(camera.x, camera.y, GAME_SIZE.width+HASH_CELL_SIZE, GAME_SIZE.height+HASH_CELL_SIZE);
    for (const ent of visibleNow) {
        if (visibleEnts.has(ent)) continue;
        container.addChild(sprites.get(ent)!);
        visibleEnts.add(ent);
    }
    for (const ent of visibleEnts) if (!visibleNow.has(ent)) {
        container.removeChild(sprites.get(ent)!);
        visibleEnts.delete(ent);
    }
    container.sortChildren();
}

// Omg the subtype code is so bad :sob:
// But it works lol
let brush: [number, number, number] = [0, 0, 0];

let active = true;

export function isActive() { return active; }

let placing = false;
let gmx = 0, gmy = 0;
let rot = 0;
let sx = 1, sy = 1;
const selection = new Sprite(brushes[0]![0]!.editorImages[0]!.textures[0]!);
selection.zIndex = 100_000;
export function update() {
    const speed = Input.isKeyDown("KeyX") ? 8.0 : 2.4;
    camera.x += Input.getKeyAxis("ArrowLeft", "ArrowRight") * speed, camera.y += Input.getKeyAxis("ArrowUp", "ArrowDown") * speed;

    // Get mouse grid location
    const [mx, my] = Input.getMousePosWorld().xy;
    const newGmx = Input.isKeyDown("AltLeft") ? mx : Math.floor(mx/16)*16+8, newGmy = Input.isKeyDown("AltLeft") ? my : Math.floor(my/16)*16+8;
    const mMoveX = newGmx-gmx, mMoveY = newGmy-gmy;
    if (Input.isKeyDown("KeyR")) {
        rot += mMoveX*0.02;
    }
    if (Input.isKeyDown("KeyF")) {
        sx += mMoveX/16;
        sy += mMoveY/16;
    }
    if (Input.isKeyPressed("KeyG")) {
        sx = 1, sy = 1;
        rot = 0;
    }
    selection.position.set(gmx*GLOBAL_SPRITE_SCALE, gmy*GLOBAL_SPRITE_SCALE);
    selection.rotation = rot;
    selection.scale.set(sx*GLOBAL_SPRITE_SCALE, sy*GLOBAL_SPRITE_SCALE);
    // Stop placing
    if (!Input.isMouseDown(0)) placing = false;
    // Check if the mouse moved
    if (((!Input.isKeyDown("AltLeft")) && ((gmx != newGmx) || (gmy != newGmy))) || (!placing)) {
        gmx = newGmx, gmy = newGmy;
        if (Input.isMouseDown(0)) {
            const br = brushes[brush[0]]![brush[1]]!
            const spr = new Sprite(br.editorImages[brush[2]]!.textures[0]);
            spr.position.set(gmx*GLOBAL_SPRITE_SCALE, gmy*GLOBAL_SPRITE_SCALE);
            spr.rotation = rot;
            spr.scale.set(sx*GLOBAL_SPRITE_SCALE, sy*GLOBAL_SPRITE_SCALE);
            spr.zIndex = br.editorImages[brush[2]]!.order;
            container.addChild(spr);
            const newEnt = { x: gmx, y: gmy, r: rot, sx: sx, sy: sy, brush: [...brush] as [number, number, number] };
            ents.push(newEnt);
            sprites.set(newEnt, spr);
            addHash(newEnt);
            placing = true;
        }
    }
    if (Input.isMouseDown(2)) {
        for (const obj of queryPlacedRect(gmx, gmy, 16, 16)) {
            const spr = sprites.get(obj)!;
            container.removeChild(spr);
            sprites.delete(obj);
            visibleEnts.delete(obj);
            removeHash(obj);
            const idx = ents.indexOf(obj);
            ents.splice(idx, 1);
        }
    }

    updateVisible();
}
export function brushSwitch(n: number) {
    if (brushes[n] != undefined) brush[0] = n;
    brush[1] = 0;
    brush[2] = 0;
    selection.texture = brushes[n]![brush[1]]!.editorImages[brush[2]]!.textures[0]!;
}
export function cycleEntity(upOrDown: number) {
    if (Input.isKeyDown("ShiftLeft")) {
        brush[2] += upOrDown;
        if (brush[2] < 0) brush[2] = brushes[brush[0]]![brush[1]]!.editorImages.length-1;
        brush[2] %= brushes[brush[0]]![brush[1]]!.editorImages.length;
        selection.texture = brushes[brush[0]]![brush[1]]!.editorImages[brush[2]]!.textures[0]!;
        return;
    }

    brush[1] += upOrDown;
    if (brush[1] < 0) brush[1] = brushes[brush[0]]!.length-1;
    brush[1] %= brushes[brush[0]]!.length;
    selection.texture = brushes[brush[0]]![brush[1]]!.editorImages[brush[2]]!.textures[0]!;
}
export function switchActive() {
    localStorage.setItem("level", JSON.stringify(ents));
    active = !active;
    if (active) {
        Entity.clear();
        updateVisible();
        container.addChild(selection);
    } else {
        container.removeChild(selection);
        visibleEnts.clear();
        for (const obj of ents) {
            container.removeChild(sprites.get(obj)!);
            new brushes[obj.brush[0]]![obj.brush[1]]!(obj.x, obj.y, obj.r, obj.sx, obj.sy, obj.brush[2]);
        }
        Entity.levelStart();
    }
}
export function loadLevel() {
    container.addChild(selection);
    const dataStr = localStorage.getItem("level");
    if (dataStr == null) return;
    const data: PlacedEnt[] = JSON.parse(dataStr);
    if (data == null) return;
    for (const obj of data) {
        const br = brushes[obj.brush[0]]![obj.brush[1]]!
        const spr = new Sprite(br.editorImages[obj.brush[2]]!.textures[0]);
        spr.position.set(obj.x*GLOBAL_SPRITE_SCALE, obj.y*GLOBAL_SPRITE_SCALE);
        spr.rotation = obj.r;
        spr.scale.set(obj.sx*GLOBAL_SPRITE_SCALE, obj.sy*GLOBAL_SPRITE_SCALE);
        spr.zIndex = br.editorImages[obj.brush[2]]!.order;
        ents.push(obj);
        sprites.set(obj, spr);
        addHash(obj);
    }
    updateVisible();
}