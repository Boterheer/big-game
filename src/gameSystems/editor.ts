import { Sprite } from "pixi.js";
import { Block } from "../entityBases/block";
import { Entity, type IPlaceable } from "../entityBases/entity";
import { Player } from "../entityBases/player";
import { Npc } from "../entityBases/npc";
import { camera, container, GAME_SIZE, GLOBAL_SPRITE_SCALE } from "../main";
import * as Input from "./input";

const brushes: Record<number, IPlaceable[]> = {
    0: [Player],
    1: [Block],
    2: [Npc]
};

type PlacedEnt = { x: number, y: number, brush: [number, number] };
const ents: PlacedEnt[] = [];
const sprites = new Map<PlacedEnt, Sprite>();

// TODO: spatialHash here is vibe-coded. Fix bugs and recode.
const HASH_CELL_SIZE = 64;
const spatialHash = new Map<string, Set<PlacedEnt>>();
const visibleEnts = new Set<PlacedEnt>();

function hashKey(x: number, y: number) {
    return `${Math.floor(x/HASH_CELL_SIZE)},${Math.floor(y/HASH_CELL_SIZE)}`;
}
function addToSpatialHash(ent: PlacedEnt) {
    const key = hashKey(ent.x, ent.y);
    let cell = spatialHash.get(key);
    if (!cell) {
        cell = new Set<PlacedEnt>();
        spatialHash.set(key, cell);
    }
    cell.add(ent);
}
function removeFromSpatialHash(ent: PlacedEnt) {
    const key = hashKey(ent.x, ent.y);
    const cell = spatialHash.get(key);
    if (!cell) return;
    cell.delete(ent);
    if (cell.size == 0) spatialHash.delete(key);
}
export function queryPlacedRect(x: number, y: number, width: number, height: number) {
    const result = new Set<PlacedEnt>();
    const minX = Math.floor((x-width/2)/HASH_CELL_SIZE);
    const maxX = Math.floor((x+width/2)/HASH_CELL_SIZE);
    const minY = Math.floor((y-height/2)/HASH_CELL_SIZE);
    const maxY = Math.floor((y+height/2)/HASH_CELL_SIZE);
    for (let cellY = minY; cellY <= maxY; cellY++) for (let cellX = minX; cellX <= maxX; cellX++) {
        for (const ent of spatialHash.get(`${cellX},${cellY}`) ?? []) {
            if (Math.abs(ent.x-x)*2 < width && Math.abs(ent.y-y)*2 < height) result.add(ent);
        }
    }
    return result;
}

function updateVisibleEntities() {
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
}

let brush: [number, number] = [0, 0];

let active = true;

export function isActive() { return active; }

let placing = false;
let gmx = 0, gmy = 0;
export function update() {
    const speed = Input.isKeyDown("KeyX") ? 8.0 : 2.4;
    camera.x += Input.getKeyAxis("ArrowLeft", "ArrowRight") * speed, camera.y += Input.getKeyAxis("ArrowUp", "ArrowDown") * speed;
    updateVisibleEntities();

    // Get mouse grid location
    const [mx, my] = Input.getMousePosWorld().xy;
    const newGmx = Math.floor(mx/16)*16+8, newGmy = Math.floor(my/16)*16+8;
    // Stop placing
    if (!Input.isMouseDown(0)) placing = false;
    // Check if the mouse moved
    if (((gmx != newGmx) || (gmy != newGmy)) || (!placing)) {
        gmx = newGmx, gmy = newGmy;
        if (Input.isMouseDown(0)) {
            const br = brushes[brush[0]]![brush[1]]!
            const spr = new Sprite(br.editorImage.textures[0]);
            spr.position.set(gmx*GLOBAL_SPRITE_SCALE, gmy*GLOBAL_SPRITE_SCALE);
            spr.scale.set(GLOBAL_SPRITE_SCALE);
            container.addChild(spr);
            const newEnt = { x: gmx, y: gmy, brush: [...brush] as [number, number] };
            ents.push(newEnt);
            sprites.set(newEnt, spr);
            addToSpatialHash(newEnt);
            updateVisibleEntities();
            placing = true;
        }
    }
    if (Input.isMouseDown(2)) {
        for (const obj of queryPlacedRect(gmx, gmy, 16, 16)) {
            const spr = sprites.get(obj)!;
            container.removeChild(spr);
            sprites.delete(obj);
            visibleEnts.delete(obj);
            removeFromSpatialHash(obj);
            const idx = ents.indexOf(obj);
            ents.splice(idx, 1);
        }
    }
}
export function brushSwitch(n: number) {
    if (brushes[n] != undefined) brush[0] = n;
    brush[1] %= brushes[brush[0]]!.length;
}
export function cycleEntity(upOrDown: number) {
    brush[1] += upOrDown;
    brush[1] %= brushes[brush[0]]!.length;
}
export function switchActive() {
    localStorage.setItem("level", JSON.stringify(ents));
    active = !active;
    if (active) {
        Entity.clear();
        camera.x = 0, camera.y = 0;
        updateVisibleEntities();
    } else {
        visibleEnts.clear();
        for (const obj of ents) {
            container.removeChild(sprites.get(obj)!);
            new brushes[obj.brush[0]]![obj.brush[1]]!(obj.x, obj.y);
        }
    }
}
export function loadLevel() {
    const dataStr = localStorage.getItem("level");
    if (dataStr == null) return;
    const data: PlacedEnt[] = JSON.parse(dataStr);
    for (const obj of data) {
        const br = brushes[obj.brush[0]]![obj.brush[1]]!
        const spr = new Sprite(br.editorImage.textures[0]);
        spr.position.set(obj.x*GLOBAL_SPRITE_SCALE, obj.y*GLOBAL_SPRITE_SCALE);
        spr.scale.set(GLOBAL_SPRITE_SCALE);
        container.addChild(spr);
        ents.push(obj);
        sprites.set(obj, spr);
        addToSpatialHash(obj);
    }
}