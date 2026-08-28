import { Entity } from "./entity";
import * as Input from "./input";

const image = await Entity.image("./src/assets/player.png", [{ x: 0, y: 0, width: 16, height: 16 }], 0);
export class Player extends Entity {
    private readonly startX: number;
    private readonly startY: number;

    public constructor(x: number, y: number) {
        super(Entity.transform(x, y, 0, 1, 1), Entity.collisionBox(16, 16), image);

        this.startX = x; this.startY = y;

        this.enableHitbox(true);
        this.enableUpdate(true);
        this.show();
    }

    protected override onUpdate(): void {
        if (Input.isKeyPressed("KeyR")) {
            this.x = this.startX, this.y = this.startY;
            this.vx = 0, this.vy = 0;
        }

        const ax = Input.getKeyAxis("ArrowLeft", "ArrowRight");
        if ((ax == 0) && this.onGround) {
            const sign = Math.sign(this.vx);
            this.vx -= sign * 0.15;
            if (Math.sign(this.vx) != sign) this.vx = 0;
        } else {
            this.vx += ax * 0.05;
            if (Math.sign(this.vx) == -Math.sign(ax)) this.vx += ax * 0.04;
            if (this.vx > 1.5) { this.vx -= 0.1; if (this.vx < 1.5) this.vx = 1.5; }
            if (this.vx < -1.5) { this.vx += 0.1; if (this.vx > -1.5) this.vx = -1.5; }
        }

        this.vy += 0.06;
        if (Input.isKeyDown("KeyZ") && (this.airTime < 20)) {
            this.airTime = Number.MAX_SAFE_INTEGER;
            this.vy = -1.6;
        }

        this.physicsTick();
    }
}