import { camera, GAME_SIZE } from "../main";
import { Entity } from "./entity";

const image = await Entity.image("./src/assets/npc.png", [{ x: 0, y: 0, width: 16, height: 16 }], 0, 50);
// The npc baseclass.
export class Npc extends Entity {
    private leaveAgain: boolean;

    private startX: number;
    private startY: number;

    public static editorImage = image;
    public constructor(x: number, y: number) {
        super(Entity.transform(x, y, 0, 1, 1), Entity.collisionBox(14, 14), image);

        this.spriteOffY = -1;

        this.leaveAgain = false;

        this.startX = x, this.startY = y;
        this.sx = -1;

        this.hitboxActive = false;
        this.enableHitbox(true);
    }

    protected override onUpdate(): void {
        this.vx = 0.6 * this.sx;
        this.vy += 0.05;
        this.physicsTick();
        if (this.onWall != 0) this.sx = this.onWall;

        for (const ent of this.getCollisions()) if (ent instanceof Npc) {
            if (ent.x == this.x) continue;
            this.sx = Math.sign(this.x-ent.x)
        }

        if (Math.abs(this.x-camera.x) > (GAME_SIZE.width + 512)) this.despawn();
    }

    // Loading mechanics.
    protected override onScreenEnter(): void {
        if (this.leaveAgain) return;

        this.hitboxActive = true;
        this.enableUpdate(true);
        this.show();
    }
    protected override onScreenLeave(): void {
        this.leaveAgain = false;
    }
    private despawn() {
        this.x = this.startX, this.y = this.startY;
        this.vx = 0, this.vy = 0;
        this.sx = -1;
        if (this.isOnScreen()) this.leaveAgain = true;
        this.hitboxActive = false;
        this.enableUpdate(false);
        this.hide();
    }
}