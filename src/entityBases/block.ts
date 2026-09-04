import { Entity } from "./entity";

const image = await Entity.image("./src/assets/block.png", [{ x: 0, y: 0, width: 16, height: 16 }], 0, 0);
// The block baseclass.
export class Block extends Entity {
    public static editorImage = image;
    public constructor(x: number, y: number) {
        super(Entity.transform(x, y, 0, 1, 1), Entity.collisionBox(16, 16), image);

        this.isSolid = {
            left: [Entity],
            right: [Entity],
            top: [Entity],
            bottom: [Entity]
        };

        this.enableHitbox(true);
    }

    protected override onScreenEnter(): void {
        this.show();
    }
    protected override onScreenLeave(): void {
        this.hide();
    }
}