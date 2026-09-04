import { Sprite } from "pixi.js";
import { Block } from "../entityBases/block";
import { Entity, type IPlaceable } from "../entityBases/entity";
import { Player } from "../entityBases/player";
import { Npc } from "../entityBases/npc";
import { camera, container, GLOBAL_SPRITE_SCALE } from "../main";
import * as Input from "./input";

type PlacedEnt = { x: number, y: number, brush: IPlaceable, sprite: Sprite };
const ents: PlacedEnt[] = [];

const brushes: Record<number, IPlaceable[]> = {
    0: [Player],
    1: [Block],
    2: [Npc]
};
let brush: [number, number] = [0, 0];

let active = false;

export function isActive() { return active; }

let placing = false;
let gmx = 0, gmy = 0;
export function update() {
    const speed = Input.isKeyDown("KeyX") ? 8.0 : 2.4;
    camera.x += Input.getKeyAxis("ArrowLeft", "ArrowRight") * speed, camera.y += Input.getKeyAxis("ArrowUp", "ArrowDown") * speed;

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
            ents.push({ x: gmx, y: gmy, brush: br, sprite: spr });
            placing = true;
        }
    }
    if (Input.isMouseDown(2)) {
        for (const obj of ents) if ((gmx == obj.x) && (gmy == obj.y)) {
            container.removeChild(obj.sprite);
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
    active = !active;
    if (active) {
        Entity.clear();
        camera.x = 0, camera.y = 0;
        for (const obj of ents) {
            container.addChild(obj.sprite);
        }
    } else {
        for (const obj of ents) {
            new obj.brush(obj.x, obj.y);
            container.removeChild(obj.sprite);
        }
    }
}