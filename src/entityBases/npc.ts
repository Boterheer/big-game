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

        this.isSolid.top = [Npc];

        this.leaveAgain = false;

        this.startX = x, this.startY = y;
        this.sx = -1;

        this.enableHitbox(true);
    }

    protected override onUpdate(): void {
        this.vx = 0.8 * this.sx;
        this.vy += 0.05;
        this.physicsTick();
        if (this.onWall != 0) this.sx = this.onWall;
    }

    // Loading mechanics.
    protected override onScreenEnter(): void {
        if (this.leaveAgain) return;

        this.show();
        this.enableUpdate(true);
    }
    protected override onScreenLeave(): void {
        this.leaveAgain = false;
        this.x = this.startX, this.y = this.startY;
        this.vx = 0, this.vy = 0;
        this.sx = -1;
        if (this.isOnScreen()) this.leaveAgain = true;
        this.hide();
        this.enableUpdate(false);
    }
}