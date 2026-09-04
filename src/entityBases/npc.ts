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

        this.isSolid = {
            left: [Npc],
            right: [Npc],
            top: [Npc],
            bottom: []
        }

        this.leaveAgain = false;

        this.startX = x, this.startY = y;
        this.sx = -1;

        this.hitboxActive = false;
        this.enableHitbox(true);
    }

    protected override onUpdate(): void {
        this.vx = 0.8 * this.sx;
        this.vy += 0.05;
        this.physicsTick();
        if (this.onWall != 0) this.sx = this.onWall;

        if (Math.abs(this.x-camera.x) > (GAME_SIZE.width + 512)) this.despawn();
    }

    // Loading mechanics.
    protected override onScreenEnter(): void {
        this.show();

        if (this.leaveAgain) return;

        this.hitboxActive = true;
        this.enableUpdate(true);
    }
    protected override onScreenLeave(): void {
        this.leaveAgain = false;
        this.hide();
    }
    private despawn() {
        this.x = this.startX, this.y = this.startY;
        this.vx = 0, this.vy = 0;
        this.sx = -1;
        if (this.isOnScreen()) this.leaveAgain = true;
        this.hitboxActive = false;
        this.enableUpdate(false);
    }
}