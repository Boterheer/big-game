import { Assets, Rectangle, Sprite, Texture } from "pixi.js";
import { camera, container, GAME_SIZE, GLOBAL_SPRITE_SCALE, time } from "../main";

//#region Constructor types
type EntityTransform = {
    x: number, y: number,
    rotation: number,
    sx: number, sy: number
}
type EntityCollisionBox = {
    width: number,
    height: number
}
type EntityImageQuad = {
    x: number, y: number,
    width: number, height: number
}
export type EntityImage = {
    readonly textures: Texture[],
    startQuad: number,
    order: number
}
//#endregion
//#region Misc types
type EntityBounds = {
    left: number, right: number,
    top: number, bottom: number
};
type EntityConstructor = new (...args: any[]) => Entity;
type EntitySolid = {
    left: EntityConstructor[], right: EntityConstructor[], top: EntityConstructor[], bottom: EntityConstructor[]
};
//#endregion
//#region Editor types
export type IPlaceable = {
    new (x: number, y: number, r: number, sx: number, sy: number, subType: number): Entity,
    editorImages: EntityImage[],
    numKey: number
}
//#endregion

export class Entity {
    //#region Constructor
    // I don't want a trillion constructor parameters so I js split them up in types
    public static transform(x: number, y: number, rotation: number, sx: number, sy: number): EntityTransform {
        return {
            x: x, y: y,
            rotation: rotation,
            sx: sx, sy: sy
        };
    }
    public static collisionBox(width: number, height: number): EntityCollisionBox {
        return {
            width: width,
            height: height
        };
    }
    public static async image(path: string, quads: EntityImageQuad[], startQuad: number, order: number): Promise<EntityImage> {
        const texture: Texture = await Assets.load(path);
        texture.source.scaleMode = "nearest";
        const textures: Texture[] = [];
        // Create a new texture for each quad
        for (let i = 0; i < quads.length; i++) {
            const quad = quads[i]!;
            textures.push(new Texture({
                source: texture.source,
                frame: new Rectangle(quad.x, quad.y, quad.width, quad.height),
                defaultAnchor: { x: 0.5, y: 0.5 }
            }));
        }
        return {
            textures: textures,
            startQuad: startQuad,
            order: order
        };
    }

    private static entities = new Set<Entity>();
    public constructor(transform: EntityTransform, box: EntityCollisionBox, image: EntityImage) {
        this.x = transform.x;
        this.y = transform.y;
        this.spriteOffX = 0;
        this.spriteOffY = 0;
        this.rotation = transform.rotation;
        this.sx = transform.sx;
        this.sy = transform.sy;

        this.vx = 0;
        this.vy = 0;

        this.width = box.width;
        this.height = box.height;

        this.spawnTime = time;

        this.onGround = false;
        this.airTime = Number.MAX_SAFE_INTEGER;
        this.onWall = 0;
        this.onCeiling = false;

        this.isSolid = { left: [], right: [], top: [], bottom: [] };
        this.hitboxActive = true;

        this.textures = [...image.textures];
        this.sprite = new Sprite(this.textures[image.startQuad]);
        this.sprite.zIndex = image.order;
        this.updateSprite();

        this.updateEnabled = false;
        this.hitboxEnabled = false;

        this.overlapsQuads = [];

        Entity.entities.add(this);
    }
    //#endregion
    //#region Fields
    public x: number;
    public y: number;
    public spriteOffX: number;
    public spriteOffY: number;
    public rotation: number;
    public sx: number;
    public sy: number;

    public vx: number;
    public vy: number;

    public width: number;
    public height: number;

    private spawnTime: number;

    public onGround: boolean;
    public airTime: number;
    public onWall: number;
    public onCeiling: boolean;

    public isSolid: EntitySolid;
    public hitboxActive: boolean;

    private readonly textures: Texture[];
    private readonly sprite: Sprite;
    //#endregion
    //#region Graphics stuff
    public setFrame(index: number) {
        const tex = this.textures[index];
        if (!tex) return;
        this.sprite.texture = tex;
    }
    public show() {
        // Don't show destroyed entities
        if (this.isDestroyed()) return;
        container.addChild(this.sprite);
    }
    public hide() {
        container.removeChild(this.sprite);
    }
    public updateSprite() {
        this.sprite.position.set((this.x+this.spriteOffX)*GLOBAL_SPRITE_SCALE, (this.y+this.spriteOffY)*GLOBAL_SPRITE_SCALE);
        this.sprite.rotation = this.rotation;
        this.sprite.scale.set(this.sx*GLOBAL_SPRITE_SCALE, this.sy*GLOBAL_SPRITE_SCALE);
    }
    //#endregion
    //#region Lifecycle stuff
    public lifeTime() { return time-this.spawnTime; }

    private static readonly updateEntities: Entity[] = [];

    private updateEnabled: boolean;
    public enableUpdate(enable: boolean) {
        // Don't enable update on destroyed entities
        if (this.isDestroyed()) return;

        if (this.updateEnabled == enable) return;
        this.updateEnabled = enable;

        if (enable) { Entity.updateEntities.push(this); return; }
        // Js brute force and find the index I'm too lazy to do a more performant method
        const i = Entity.updateEntities.indexOf(this);
        // What if i == -1!? That can't happen cuz of how this func works
        Entity.updateEntities.splice(i, 1);
    }

    protected onDestroyed() { }
    public isDestroyed(): boolean {
        return !Entity.entities.has(this);
    }
    public destroy() {
        this.enableUpdate(false);
        this.hide();
        this.enableHitbox(false);
        Entity.onScreen.delete(this);
        Entity.entities.delete(this);
        this.onDestroyed();
    }

    protected onUpdate() { }
    public static updateAll() {
        for (let i = 0; i < this.updateEntities.length; i++) {
            const ent = this.updateEntities[i]!;
            if (!ent.updateEnabled) continue;
            ent.onUpdate();
            ent.updateHitbox();
            ent.updateSprite();
        }
        this.CheckOnScreen();
    }
    public static clear() {
        const arr = Array.from(this.entities);
        for (const ent of arr) {
            ent.destroy();
        }
    }

    protected onLevelStart() { }
    public static levelStart() {
        this.forceActiveHitbox = true;
        for (const ent of this.entities) ent.onLevelStart();
        this.forceActiveHitbox = false;
    }
    //#endregion
    //#region Collision detection and allat
    private static collidingEntities: Record<string, Entity[]> = {};

    private static worldToQuad(x: number, y: number): [number, number] {
        return [Math.floor(x/64), Math.floor(y/64)];
    }
    private static getQuad(x: number, y: number): Entity[] {
        // Convert x and y ints to one string.
        const idx = `${x},${y}`;
        let quad = this.collidingEntities[idx];
        if (!quad) {
            quad = [];
            this.collidingEntities[idx] = quad;
        }
        return quad;
    }
    private static worldRectToQuad(x: number, y: number, width: number, height: number): [number, number, number, number] {
        const hWidth = width/2, hHeight = height/2;
        const qX = Math.floor((x-hWidth)/64), qY = Math.floor((y-hHeight)/64);
        return [qX, qY, Math.ceil((x+hWidth)/64)-qX, Math.ceil((y+hHeight)/64)-qY];
    }
    private static getQuadsInRect(x: number, y: number, width: number, height: number): [number, number][] {
        const result: [number, number][] = [];
        // Really clean 2D loop syntax
        for (let addY = 0; addY < height; addY++) for (let addX = 0; addX < width; addX++) {
            result.push([x+addX, y+addY]);
        }
        return result;
    }

    private overlapsQuads: [number, number][];
    public updateHitbox() {
        // We don't need the destroyed check cuz we can't enable the hitbox if the entity is destroyed in the first place
        // We don't want anything to happen when the hitbox is disabled
        if (!this.hitboxEnabled) return;

        // Remove from old quads
        while (this.overlapsQuads.length > 0) {
            const qCoords = this.overlapsQuads.pop()!;
            const q = Entity.getQuad(...qCoords);
            const qI = q.indexOf(this);
            // We know qI != -1 so no need to check
            q.splice(qI, 1);
        }
        // Add to new ones
        const overlap = Entity.getQuadsInRect(...Entity.worldRectToQuad(this.x, this.y, this.width+4, this.height+4));
        for (let i = 0; i < overlap.length; i++) {
            const qCoords = overlap[i]!;
            this.overlapsQuads.push(qCoords);
            const q = Entity.getQuad(...qCoords);
            q.push(this);
        }
    }

    private hitboxEnabled: boolean;
    public enableHitbox(enable: boolean) {
        // Don't enable hitbox on destroyed entities
        if (this.isDestroyed()) return;

        if (enable == this.hitboxEnabled) return;
        this.hitboxEnabled = enable;

        if (enable) { this.updateHitbox(); return; }
        // Remove from all quads
        while (this.overlapsQuads.length > 0) {
            const qCoords = this.overlapsQuads.pop()!;
            const q = Entity.getQuad(...qCoords);
            const qI = q.indexOf(this);
            q.splice(qI, 1);
        }
    }

    public getBounds(): EntityBounds {
        // Cache these cuz that's two divisions saved (really doesn't matter lol)
        const hWidth = this.width/2, hHeight = this.height/2;
        return {
            left: this.x-hWidth, right: this.x+hWidth,
            top: this.y-hHeight, bottom: this.y+hHeight
        }
    }

    public intersectsBounds(bounds: EntityBounds): boolean {
        const myBounds = this.getBounds();
        // Simple AABB vs AABB check
        return (
            (myBounds.left < bounds.right) && (myBounds.right > bounds.left) &&
            (myBounds.top < bounds.bottom) && (myBounds.bottom > bounds.top) );
    }
    public intersectsPoint(x: number, y: number): boolean {
        const myBounds = this.getBounds();
        // Easy AABB vs point check
        return (
            (myBounds.left < x) && (myBounds.right > x) &&
            (myBounds.top < y) && (myBounds.bottom > y) );
    }
    public collidesWith(ent: Entity): boolean {
        return this.intersectsBounds(ent.getBounds());
    }

    public static queryPoint(x: number, y: number): Set<Entity> {
        const result = new Set<Entity>();
        for (const ent of this.getQuad(...this.worldToQuad(x, y))) {
            if (ent.intersectsPoint(x, y)) result.add(ent);
        }
        return result;
    }
    public static queryRect(x: number, y: number, width: number, height: number): Set<Entity> {
        const result = new Set<Entity>();
        const hWidth = width/2, hHeight = height/2;
        const bounds: EntityBounds = { left: x-hWidth, right: x+hWidth, top: y-hHeight, bottom: y+hHeight };
        for (const q of this.getQuadsInRect(...this.worldRectToQuad(x, y, width, height))) for (const ent of this.getQuad(...q))
            if (ent.intersectsBounds(bounds)) result.add(ent);
        return result;
    }

    private static forceActiveHitbox = false;
    public getCollisions(): Set<Entity> {
        // Auto-update hitbox cuz why not
        this.updateHitbox();
        const collisions = new Set<Entity>();
        // Loop over our current overlapping quads
        for (let i = 0; i < this.overlapsQuads.length; i++) {
            const qCoords = this.overlapsQuads[i]!;
            // Get the quad and loop over it to find the relevant entities
            const q = Entity.getQuad(...qCoords);
            for (let entI = 0; entI < q.length; entI++) {
                const ent = q[entI]!;
                // We're not allowed to touch ourselves lol ayoo sus
                if (ent == this) continue;
                // If we collide then add it to the list
                if ((ent.hitboxActive || Entity.forceActiveHitbox) && this.collidesWith(ent)) collisions.add(ent);
            }
        }
        return collisions;
    }
    //#endregion
    //#region Physics!
    private solidCollisionWith(ent: Entity, side: keyof EntitySolid): boolean {
        const solid = ent.isSolid[side];
        for (const constr of solid)
            if (this instanceof constr) return true;
        return false;
    }
    public physicsTick() {
        // Move and loop over collisions
        if (this.vx != 0) {
        
        this.onWall = 0;

        const startVel = this.vx;
        const target = this.x + startVel;
        this.x = target;
        const collisions = this.getCollisions();
        for (const col of collisions) {
            // Check solid
            if (((startVel > 0) && (!this.solidCollisionWith(col, "left"))) || ((startVel < 0) && (!this.solidCollisionWith(col, "right")))) continue;

            // Check overlap
            const myBounds = this.getBounds();
            const bounds = col.getBounds();
            let overlap: number;
            if (startVel > 0) overlap = bounds.left-0.01-myBounds.right;
            else overlap = bounds.right+0.01-myBounds.left;

            // Don't fix too deep collisions
            if (Math.abs(overlap) > (Math.abs(startVel)+4)) continue;

            if (startVel > 0) this.x = Math.min(this.x, this.x+overlap);
            else this.x = Math.max(this.x, this.x+overlap);

            this.vx = 0;
            this.onWall = -Math.sign(startVel);
            const diffY = (bounds.top-0.01)-myBounds.bottom;
            if (diffY >= -8) {
                const colX = this.x;
                this.x = target;
                this.y += diffY;
                // Check if we're colliding now in this very not clean and bad way but if it works it works, right?
                const myUpdBounds = this.getBounds();
                const cols = this.getCollisions();
                let stop = false;
                for (const movedCol of cols) {
                    // Repeat same solid check instead of using a function cuz this physics code isn't clean
                    if (((startVel > 0) && (!this.solidCollisionWith(movedCol, "left"))) || ((startVel < 0) && (!this.solidCollisionWith(movedCol, "right")))) continue;

                    const movedBounds = movedCol.getBounds();
                    if (startVel > 0) overlap = movedBounds.left-0.01-myUpdBounds.right;
                    else overlap = movedBounds.right+0.01-myUpdBounds.left;

                    if (Math.abs(overlap) <= (Math.abs(startVel)+4)) { stop = true; break; }
                }
                if (stop) { this.y -= diffY; this.x = colX; } else {
                    this.vx = startVel;
                    this.onWall = 0;
                    break;
                }
            }
        };

        }
        if (this.vy != 0) {
        
        this.onGround = false;
        this.onCeiling = false;
        this.airTime += 1;

        const startVel = this.vy;
        const target = this.y + startVel;
        this.y = target;
        const collisions = this.getCollisions();
        for (const col of collisions) {
            if (((startVel > 0) && (!this.solidCollisionWith(col, "top"))) || ((startVel < 0) && (!this.solidCollisionWith(col, "bottom")))) continue;

            const myBounds = this.getBounds();
            const bounds = col.getBounds();
            let overlap: number;
            if (startVel > 0) overlap = bounds.top-0.01-myBounds.bottom;
            else overlap = bounds.bottom+0.01-myBounds.top;

            if (Math.abs(overlap) > (Math.abs(startVel)+4)) continue;

            if (startVel > 0) this.y = Math.min(this.y, this.y+overlap);
            else this.y = Math.max(this.y, this.y+overlap);

            this.vy = 0;
            // Absolutely HORRIBLE code but it works
            if (startVel < 0) {
                this.onCeiling = true;
                const diffXL = bounds.left-0.01-myBounds.right, diffXR = bounds.right+0.01-myBounds.left;
                if (Math.abs(diffXL) < 8) {
                    const colY = this.y;
                    this.x += diffXL;
                    this.y = target;

                    // First check if there's anything in the way
                    const myUpdBounds = this.getBounds();
                    const cols = this.getCollisions();
                    let stop = false;
                    for (const movedCol of cols) {
                        if (!this.solidCollisionWith(movedCol, "bottom")) continue;

                        const movedBounds = movedCol.getBounds();
                        overlap = movedBounds.bottom+0.01-myUpdBounds.top;
                        if (Math.abs(overlap) <= (Math.abs(startVel)+4)) { stop = true; break; }
                    }
                    // If so, move back, else, update position
                    if (stop) { this.x -= diffXL; this.y = colY; } else {
                        this.vy = startVel;
                        this.onCeiling = false;
                        if (this.vx >= 0) this.onWall = -1;
                        break;
                    }
                }
                if (Math.abs(diffXR) < 8) {
                    const colY = this.y;
                    this.x += diffXR;
                    this.y = target;

                    const myUpdBounds = this.getBounds();
                    const cols = this.getCollisions();
                    let stop = false;
                    for (const movedCol of cols) {
                        if (!this.solidCollisionWith(movedCol, "bottom")) continue;

                        const movedBounds = movedCol.getBounds();
                        overlap = movedBounds.bottom+0.01-myUpdBounds.top;
                        if (Math.abs(overlap) <= (Math.abs(startVel)+4)) { stop = true; break; }
                    }
                    if (stop) { this.x -= diffXR; this.y = colY; } else {
                        this.vy = startVel;
                        this.onCeiling = false;
                        if (this.vx <= 0) this.onWall = 1;
                        break;
                    }
                }
            } else {
                this.onGround = true;
                this.airTime = 0;
            }
        };

        }
    }
    //#endregion
    //#region On-screen detection

    private static readonly EXPAND_X = 128;
    private static readonly EXPAND_Y = 512;

    protected onScreenEnter() { }
    protected onScreenLeave() { }

    public static GetOnScreen(): Entity[] {
        return Array.from(this.onScreen);
    }
    public isOnScreen(): boolean {
        this.updateHitbox();
        return Entity.queryRect(camera.x, camera.y, GAME_SIZE.width+Entity.EXPAND_X, GAME_SIZE.height+Entity.EXPAND_Y).has(this);
    }

    private static onScreen = new Set<Entity>();
    private static CheckOnScreen() {
        const onScreenNow = this.queryRect(camera.x, camera.y, GAME_SIZE.width+this.EXPAND_X, GAME_SIZE.height+this.EXPAND_Y);
        for (const ent of onScreenNow) {
            if (!this.onScreen.has(ent)) {
                this.onScreen.add(ent);
                ent.onScreenEnter();
            }
        }
        for (const ent of this.onScreen) if (!onScreenNow.has(ent)) {
            this.onScreen.delete(ent);
            ent.onScreenLeave();
        }
    }

    //#endregion
}