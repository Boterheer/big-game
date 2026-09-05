import { Entity, type EntityImage } from "./entity";

// The bgo baseclass.
export class BGO extends Entity {
    protected constructor(x: number, y: number, r: number, sx: number, sy: number, subType: number, image: EntityImage) {
        super(Entity.transform(x, y, r, sx, sy), Entity.collisionBox(16, 16), image);

        this.enableHitbox(true);
    }

    protected override onScreenEnter(): void {
        this.show();
    }
    protected override onScreenLeave(): void {
        this.hide();
    }
}