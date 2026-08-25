import { Entity } from "./entity";

const image = await Entity.image("./src/assets/block.png", [{ x: 0, y: 0, width: 16, height: 16 }], 0);
export class Block extends Entity {
    public constructor(x: number, y: number) {
        super(Entity.transform(x, y, 0, 1, 1), Entity.collisionBox(16, 16), image);

        this.enableHitbox(true);
        this.show();
    }
}