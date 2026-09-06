import { Block } from "../entityBases/block";
import { Entity } from "../entityBases/entity";

const image = await Entity.image("./src/assets/grass.png", [{ x: 0, y: 0, width: 16, height: 16 }], 0, 0);
export class Grass extends Block {
    public static editorImages = [image];
    public static numKey = 1;
    public constructor(x: number, y: number, r: number, sx: number, sy: number, subType: number) {
        super(x, y, r, sx, sy, subType, image)
    }
}