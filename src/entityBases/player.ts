import { Entity } from "./entity";
import * as Input from "../gameSystems/input";
import { camera } from "../main";
import { Npc } from "./npc";
import * as Editor from "../gameSystems/editor";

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
    stompForce: number,
    stompBoost: number,
    jumpPeakWindow: number,
    coyoteTime: number,
    jumpBuffer: number,

    wallSlideGravityDecrease: number,
    downwardsWallSlideGravityDecrease: number,
    wallSlideSpeed: number,
    wallSlideDeceleration: number,
    wallRunForce: number,

    wallJumpForce: number,
    wallJumpAwayForce: number,
    wallClimbForce: number,
    wallClimbForceAddFall: number,

    wallStick: number,
    wallBoost: number,

    wallJumpMargin: number
}

const image = await Entity.image("./src/assets/player.png", [
    { x: 18*0, y: 0, width: 16, height: 16 },
    { x: 18*1, y: 0, width: 16, height: 16 },
    { x: 18*2, y: 0, width: 16, height: 16 },
    { x: 18*3, y: 0, width: 16, height: 16 },
    { x: 18*4, y: 0, width: 16, height: 16 },
    { x: 18*5, y: 0, width: 16, height: 16 },
], 0, 100);
// The player baseclass.
export class Player extends Entity {
    private falling: boolean;
    private jumpBuffer: number;
    private walkFrame: number;
    private lastWallJump: number;
    private rotVel: number;
    private onWallBef: number;
    private wallClimbed: boolean;

    public static editorImages = [image];
    public static numKey = 0;
    public constructor(x: number, y: number) {
        super(Entity.transform(x, y, 0, 1, 1), Entity.collisionBox(14, 14), image);

        this.spriteOffY = -1;
        
        this.falling = false;
        this.jumpBuffer = 0;
        this.walkFrame = 0;
        this.lastWallJump = 0;
        this.rotVel = 0;
        this.onWallBef = 0;
        this.wallClimbed = false;

        this.enableHitbox(true);
        this.enableUpdate(true);
        this.show();
    }

    // I'll improve the stats later.
    public stats: PlayerStats = {
        baseAcceleration: 0.02,
        airAcceleration: 0.04,
        turnAccelerationAdd: 0.04,
        airTurnAccelerationAdd: 0.02,
        jumpPeakAccelerationAdd: 0.02,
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
        stompForce: 2.6,
        stompBoost: 0.6,
        jumpPeakWindow: 0.6,
        coyoteTime: 20,
        jumpBuffer: 20,

        wallSlideGravityDecrease: 0.01,
        downwardsWallSlideGravityDecrease: 0.04,
        wallSlideSpeed: 0.6,
        wallSlideDeceleration: 0.2,
        wallRunForce: 0.4,

        wallJumpForce: 1.6,
        wallJumpAwayForce: 1.4,
        wallClimbForce: 1.2,
        wallClimbForceAddFall: 0.2,

        wallStick: 0.5,
        wallBoost: 1.5,

        wallJumpMargin: 1
    }
    protected override onUpdate(): void {
        const stats = this.stats;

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
            this.lastWallJump = Number.MAX_VALUE; // Reset last wallJump
            this.rotation = 0; // Stand upright
            this.wallClimbed = false; // Stop wallclimbing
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
        //#region WallJumping

        // If your're on a wall, wallslide
        if (this.onWall != 0) {
            this.falling = false;
            this.sx = -this.onWall;
            // Gravity stuff
            this.vy -= stats.wallSlideGravityDecrease;
            const onSameWall = Math.abs(this.x-this.lastWallJump) < stats.wallJumpMargin;
            if ((this.airTime >= stats.coyoteTime) && (this.onWall != this.onWallBef) && (!onSameWall)) this.vy -= stats.wallRunForce;

            const rot = (90 * -this.sx) *(Math.PI/180);
            this.rotVel = 0;
            if (this.vy > 0) {
                this.vy -= stats.downwardsWallSlideGravityDecrease;
                this.rotation *= 0.9;
            } else {
                if (this.wallClimbed) this.rotation = 0; else {
                    this.rotation += (rot-this.rotation) * 0.1;
                    this.walkFrame += Math.abs(this.vy)*0.08;
                    this.walkFrame %= 2;
                }
            }
            if (this.vy > stats.wallSlideSpeed) {
                this.vy -= stats.wallSlideDeceleration;
                if (this.vy < stats.wallSlideSpeed) this.vy = stats.wallSlideSpeed;
            }
            // Stick
            this.vx = -this.onWall * stats.wallStick;
            // Don't walljump twice on the same wall.
            if (((!onSameWall) || this.wallClimbed) && (Input.isKeyDown("KeyZ") && (this.jumpBuffer > 0))) {
                if ((ax == -this.onWall) && (!(this.wallClimbed && onSameWall))) {
                    // Climb
                    this.jumpBuffer = 0;
                    this.vy = -stats.wallClimbForce - ((this.vy > 0) ? (this.vy * stats.wallClimbForceAddFall) : 0);
                    this.falling = false;
                    this.rotation = 0;
                    this.lastWallJump = this.x;
                    this.wallClimbed = true;
                } else {
                    // Jump
                    this.jumpBuffer = 0;
                    this.vy = -stats.wallJumpForce;
                    this.falling = false;
                    this.vx = this.onWall * stats.wallJumpAwayForce;
                    this.sx *= -1;
                    this.lastWallJump = this.x;
                    this.rotation = rot * 0.75;
                    this.wallClimbed = false;
                }
            }
            if (ax == this.onWall) { this.vx += this.onWall * stats.wallBoost; this.lastWallJump = this.x; this.wallClimbed = false; } // Wallboost
        } else {
            this.rotVel -= this.rotation * 0.01;
            this.rotVel *= 0.9;
            this.rotation += this.rotVel;
        }

        //#endregion
        //#region Animation

        if ((this.onWall != 0) && (this.vy <= 0)) { if (this.wallClimbed) this.setFrame(5); else this.setFrame(Math.floor(this.walkFrame)+1); }
        else if (this.airTime < stats.coyoteTime) {
            if ((this.vx == 0) || (this.onWall != 0)) this.setFrame(0); else this.setFrame(Math.floor(this.walkFrame)+1);
        } else if (this.onWall == 0) this.setFrame(3); else this.setFrame(4);

        //#endregion

        this.onWallBef = this.onWall;
        if (this.airTime < stats.coyoteTime) this.onWallBef = 0; // So you can wallrun from the ground
        this.physicsTick(); // Move the player with arcadey physics

        const myBounds = this.getBounds();
        for (const col of this.getCollisions()) if (col instanceof Npc) {
            const oBounds = col.getBounds();
            const overlap = oBounds.top-myBounds.bottom;
            if (Math.abs(overlap) > (Math.abs(this.vy)+4)) { Editor.switchActive(); return; }
            this.vx = (Math.abs(this.vx)+stats.stompBoost)*ax;
            this.vy = -stats.stompForce;
            this.jumpBuffer = 0;
            this.falling = false;
            col.destroy();
        }

        camera.x = this.x, camera.y = this.y;
    }
}