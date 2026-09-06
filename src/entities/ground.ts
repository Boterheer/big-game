import { Block } from "../entityBases/block";
import { Entity } from "../entityBases/entity";

const images = [
    await Entity.image("./src/assets/grass.png", [{ x: 0, y: 0, width: 16, height: 16 }], 0, 0),
    await Entity.image("./src/assets/dirt.png", [{ x: 0, y: 0, width: 16, height: 16 }], 0, 0)
];
export class Ground extends Block {
    public static editorImages = images;
    public static numKey = 1;
    public constructor(x: number, y: number, r: number, sx: number, sy: number, subType: number) {
        super(x, y, r, sx, sy, subType, images[subType]!)
    }
}