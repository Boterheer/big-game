import { Entity } from "./entity";
import * as Input from "./input";

const image = await Entity.image("./src/assets/player.png", [{ x: 0, y: 0, width: 16, height: 16 }], 0);
export class Player extends Entity {
    public constructor(x: number, y: number) {
        super(Entity.transform(x, y, 0, 1, 1), Entity.collisionBox(16, 16), image);

        this.enableHitbox(true);
        this.enableUpdate(true);
        this.show();
    }

    protected override onUpdate(): void {
        this.vx = Input.getKeyAxis("ArrowLeft", "ArrowRight") * 4;
        this.vy += 0.2;
        if (Input.isKeyDown("ArrowUp")) this.vy = -4;

        this.physicsTick();
    }
}