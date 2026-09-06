import { camera, GAME_SIZE } from "../main";
import { Entity } from "./entity";

const image = await Entity.image("./src/assets/npc.png", [{ x: 0, y: 0, width: 16, height: 16 }], 0, 50);
// The npc baseclass.
export class Npc extends Entity {
    private leaveAgain: boolean;

    // Stacking is a literal hell to implement but this is prob a stable approach.
    private stacked: boolean;
    private stackedUp: Npc|null;

    private startX: number;
    private startY: number;
    private startRot: number;
    private startSx: number;
    private startSy: number;

    private spawned: boolean;

    public static editorImages = [image];
    public static numKey = 3;
    public constructor(x: number, y: number, r: number, sx: number, sy: number, subType: number) {
        super(Entity.transform(x, y, r, sx, sy), Entity.collisionBox(14, 14), image);

        this.spriteOffY = -1;

        this.leaveAgain = false;

        this.stacked = false;
        this.stackedUp = null;

        this.startX = x, this.startY = y;
        this.startRot = r;
        this.startSx = sx, this.startSy = sy;

        this.spawned = false;

        this.hitboxActive = false;
        this.enableHitbox(true);
    }

    protected override onLevelStart(): void {
        const bottom = this.getBounds().bottom;
        this.y += 8;
        for (const ent of this.getCollisions()) if (ent instanceof Npc) {
            if (bottom < ent.getBounds().top) {
                this.stacked = true;
                ent.stackedUp = this;
                break;
            }
        }
        this.y -= 8;
    }

    protected override onUpdate(): void {
        this.spriteOffX = 0;
        
        this.vx = 0.6 * this.sx;
        this.vy += 0.05;
        this.physicsTick();
        if (this.onWall != 0) this.sx = this.onWall*Math.abs(this.sx);

        for (const ent of this.getCollisions()) if (ent instanceof Npc) {
            if (ent.x == this.x) continue;
            this.sx = Math.sign(this.x-ent.x)*Math.abs(this.sx);
        }

        let i = 0;
        let stack: Npc = this;
        while (stack.stackedUp != null) {
            const stackedUp = stack.stackedUp;
            stackedUp.x = stack.x;
            stackedUp.y = stack.y-16;
            stackedUp.spriteOffX = Math.sin(stackedUp.lifeTime()*0.04+i*Math.PI/2)*2;
            stackedUp.updateHitbox();
            stackedUp.updateSprite();

            stack = stackedUp;
            i++;
        }

        if (Math.abs(this.x-camera.x) > (GAME_SIZE.width + 256)) this.despawn();
    }

    protected override onDestroyed(): void {
        if (!this.spawned) return;

        if (this.stackedUp != null) this.stackedUp.enableUpdate(true);
        this.stackedUp = null;
        this.stacked = false;
    }

    // Loading mechanics.
    protected override onScreenEnter(): void {
        if (this.stacked) return;
        if (this.leaveAgain) return;

        this.hitboxActive = true;
        this.enableUpdate(true);
        this.show();
        this.spawned = true;

        let stack: Npc = this;
        while (stack.stackedUp != null) {
            const stackedUp = stack.stackedUp;
            stackedUp.hitboxActive = true;
            stackedUp.show();
            stack = stackedUp;
            stackedUp.spawned = true;
        }
    }
    protected override onScreenLeave(): void {
        this.leaveAgain = false;
    }
    private despawn() {
        this.x = this.startX, this.y = this.startY;
        this.rotation = this.startRot;
        this.sx = this.startSx, this.sy = this.startSy;
        this.vx = 0, this.vy = 0;
        if (this.isOnScreen()) this.leaveAgain = true;
        let stack: Npc = this;
        while (stack.stackedUp != null) {
            const stackedUp = stack.stackedUp;
            stackedUp.hitboxActive = false;
            stackedUp.hide();
            stackedUp.spawned = false;
            stack = stackedUp;
        }
        this.hitboxActive = false;
        this.spawned = false;
        this.enableUpdate(false);
        this.hide();
    }
}