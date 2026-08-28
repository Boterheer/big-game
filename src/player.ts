import { Entity } from "./entity";
import * as Input from "./input";

type PlayerStats = {
    baseAcceleration: number,
    turnAccelerationAdd: number,
    jumpPeakAccelerationAdd: number,
    friction: number,
    walkSpeed: number,
    runSpeed: number,
    deceleration: number,

    baseGravity: number,
    fallGravityAdd: number,
    stopJumpGravityAdd: number,
    jumpPeakGravityDecrease: number,
    maxFallSpeed: number,

    jumpForce: number,
    jumpPeakWindow: number,
    coyoteTime: number
}

const image = await Entity.image("./src/assets/player.png", [{ x: 0, y: 0, width: 16, height: 16 }], 0);
export class Player extends Entity {
    private readonly startX: number;
    private readonly startY: number;

    private falling: boolean;

    public constructor(x: number, y: number) {
        super(Entity.transform(x, y, 0, 1, 1), Entity.collisionBox(16, 16), image);

        this.startX = x; this.startY = y;
        this.falling = false;

        this.enableHitbox(true);
        this.enableUpdate(true);
        this.show();
    }

    public stats: PlayerStats = {
        baseAcceleration: 0.05,
        turnAccelerationAdd: 0.04,
        jumpPeakAccelerationAdd: 0.04,
        friction: 0.15,
        walkSpeed: 1.0,
        runSpeed: 1.7,
        deceleration: 0.07,

        baseGravity: 0.06,
        fallGravityAdd: 0.04,
        stopJumpGravityAdd: 0.1,
        jumpPeakGravityDecrease: 0.03,
        maxFallSpeed: 8.0,

        jumpForce: 2.4,
        jumpPeakWindow: 0.4,
        coyoteTime: 20
    }
    protected override onUpdate(): void {
        const stats = this.stats;

        if (Input.isKeyPressed("KeyR")) {
            this.x = this.startX, this.y = this.startY;
            this.vx = 0, this.vy = 0;
        }

        const ax = Input.getKeyAxis("ArrowLeft", "ArrowRight");
        if ((ax == 0) && this.onGround) {
            const sign = Math.sign(this.vx);
            this.vx -= sign * stats.friction;
            if (Math.sign(this.vx) != sign) this.vx = 0;
        } else {
            this.vx += ax * stats.baseAcceleration;
            if (Math.sign(this.vx) == -Math.sign(ax)) this.vx += ax * stats.turnAccelerationAdd;
            const speed = Input.isKeyDown("KeyX") ? stats.runSpeed : stats.walkSpeed;
            if (this.vx > speed) { this.vx -= stats.deceleration; if (this.vx < speed) this.vx = speed; }
            if (this.vx < -speed) { this.vx += stats.deceleration; if (this.vx > -speed) this.vx = -speed; }
        }

        this.vy += stats.baseGravity;
        if (this.vy > 0) this.vy += stats.fallGravityAdd;
        if (!Input.isKeyDown("KeyZ")) this.falling = true;
        if (this.falling && (this.vy < 0)) this.vy += stats.stopJumpGravityAdd;
        if (this.vy > stats.maxFallSpeed) this.vy = stats.maxFallSpeed;

        if (this.airTime < stats.coyoteTime) {
            if (Input.isKeyDown("KeyZ")) {
                this.airTime = Number.MAX_SAFE_INTEGER;
                this.vy = -stats.jumpForce;
                this.falling = false;
            }
        } else if (Math.abs(this.vy) < stats.jumpPeakWindow) { this.vx += ax * stats.jumpPeakAccelerationAdd; this.vy -= stats.jumpPeakGravityDecrease; }

        this.physicsTick();
    }
}