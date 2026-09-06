import { BGO } from "../entityBases/bgo";
import { Entity } from "../entityBases/entity";

const images = [
    await Entity.image("./src/assets/vine.png", [{ x: 0, y: 0, width: 16, height: 16 }], 0, -10)
]
export class Vine extends BGO {
    public static editorImages = images;
    public static numKey = 2;
    public constructor(x: number, y: number, r: number, sx: number, sy: number, subType: number) {
        super(x, y, r, sx, sy, subType, images[subType]!);
    }
}