import { Entity } from "./entity";
import * as Input from "./input";
import { camera } from "./main";

type PlayerStats = {
    baseAcceleration: number,
    airAcceleration: number,
    turnAccelerationAdd: number,
    airTurnAccelerationAdd: number,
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
    coyoteTime: number,
    jumpBuffer: number
}

const image = await Entity.image("./src/assets/player.png", [
    { x: 18*0, y: 0, width: 16, height: 16 },
    { x: 18*1, y: 0, width: 16, height: 16 },
    { x: 18*2, y: 0, width: 16, height: 16 },
    { x: 18*3, y: 0, width: 16, height: 16 },
], 0);
export class Player extends Entity {
    private readonly startX: number;
    private readonly startY: number;

    private falling: boolean;
    private jumpBuffer: number;
    private walkFrame: number;

    public constructor(x: number, y: number) {
        super(Entity.transform(x, y, 0, 1, 1), Entity.collisionBox(16, 16), image);

        this.startX = x; this.startY = y;
        this.falling = false;
        this.jumpBuffer = 0;
        this.walkFrame = 0;

        this.enableHitbox(true);
        this.enableUpdate(true);
        this.show();
    }

    // I'll improve the stats later.
    public stats: PlayerStats = {
        baseAcceleration: 0.03,
        airAcceleration: 0.04,
        turnAccelerationAdd: 0.04,
        airTurnAccelerationAdd: 0.06,
        jumpPeakAccelerationAdd: 0.04,
        friction: 0.15,
        walkSpeed: 1.0,
        runSpeed: 1.7,
        deceleration: 0.06,

        baseGravity: 0.04,
        fallGravityAdd: 0.05,
        stopJumpGravityAdd: 0.12,
        jumpPeakGravityDecrease: 0.02,
        maxFallSpeed: 8.0,

        jumpForce: 2.0,
        jumpPeakWindow: 0.6,
        coyoteTime: 20,
        jumpBuffer: 60
    }
    protected override onUpdate(): void {
        const stats = this.stats;

        // Reset to start position
        if (Input.isKeyPressed("KeyR")) {
            this.x = this.startX, this.y = this.startY;
            this.vx = 0, this.vy = 0;
        }

        //#region Horizontal movement

        // Get the arrow keys
        const ax = Input.getKeyAxis("ArrowLeft", "ArrowRight");
        // Turn
        if (ax != 0) this.sx = ax;
        // Standing still? Slow down until you come to a full stop
        if ((ax == 0) && (this.airTime < stats.coyoteTime)) {
            const sign = Math.sign(this.vx);
            this.vx -= sign * stats.friction;
            if (Math.sign(this.vx) != sign) this.vx = 0;
        } else {
            const speed = Input.isKeyDown("KeyX") ? stats.runSpeed : stats.walkSpeed;
            if ((this.vx * ax) < speed) {
                // If you want to move, add the base acceleration.
                this.vx += ax * (this.onGround ? stats.baseAcceleration : stats.airAcceleration);
                if (Math.sign(this.vx) == -Math.sign(ax)) this.vx += ax * (this.onGround ? stats.turnAccelerationAdd : stats.airTurnAccelerationAdd); // Turn around? Add the turning modifier!
            }

            if (this.airTime < stats.coyoteTime) {
                // Limit the player's speed so you can't just go infinitely fast.
                if (this.vx > speed) { this.vx -= stats.deceleration; if (this.vx < speed) this.vx = speed; }
                if (this.vx < -speed) { this.vx += stats.deceleration; if (this.vx > -speed) this.vx = -speed; }
                this.walkFrame += Math.abs(this.vx)*0.08;
                this.walkFrame %= 2;
            }
        }

        //#endregion
        //#region Gravity

        // Add gravity with modifiers
        this.vy += stats.baseGravity;
        if (this.vy > 0) this.vy += stats.fallGravityAdd; // Moving down modifier.
        if ((!Input.isKeyDown("KeyZ")) || (this.vy > 0)) this.falling = true; // Releasing Z or moving down enables 'falling'
        if (this.falling && (this.vy < 0)) this.vy += stats.stopJumpGravityAdd; // Falling and moving up adds the stop-jump modifier.
        // Limit falling speed
        if (this.vy > stats.maxFallSpeed) this.vy = stats.maxFallSpeed;

        //#endregion
        //#region Jumping and jump peak

        this.jumpBuffer -= 1;
        // Reset buffer
        if (Input.isKeyPressed("KeyZ")) this.jumpBuffer = stats.jumpBuffer;
        // Check for jumping using coyotetime
        if (this.airTime < stats.coyoteTime) {
            if (Input.isKeyDown("KeyZ") && (this.jumpBuffer > 0)) {
                // Airtime turns huge, consume buffer, move up and disable falling.
                this.airTime = Number.MAX_SAFE_INTEGER;
                this.vy = -stats.jumpForce;
                this.falling = false;
                this.jumpBuffer = 0;
            }
        } else if (Math.abs(this.vy) < stats.jumpPeakWindow) // At your jump peak,
            { this.vx += ax * stats.jumpPeakAccelerationAdd; this.vy -= stats.jumpPeakGravityDecrease; } // Give a speed boost and lower gravity
        
        //#endregion

        if (this.airTime < stats.coyoteTime) {
            if (this.vx != 0) this.setFrame(Math.floor(this.walkFrame)+1); else this.setFrame(0);
        } else this.setFrame(3);

        this.physicsTick(); // Move the player with arcadey physics

        camera.x = this.x, camera.y = this.y;
    }
}