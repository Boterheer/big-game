import { Application, Container } from "pixi.js";
import { Player } from "./player";
import { Entity } from "./entity";
import { Block } from "./block";
import * as Input from "./input";

export let container: Container;
export let scale: number;

export const GAME_SIZE: { readonly width: number, readonly height: number } = { width: 1920, height: 1080 };
export const GLOBAL_SPRITE_SCALE = 4;

(async () => {
    // Just some PixiJS setup
    const app = new Application();

    await app.init({ width: GAME_SIZE.width, height: GAME_SIZE.height, antialias: false });
    document.body.appendChild(app.canvas);

    container = new Container();
    app.stage.addChild(container);

    new Player(100, 100);

    function resize() {
        scale = Math.min(
            window.innerWidth / GAME_SIZE.width,
            window.innerHeight / GAME_SIZE.height
        );

        app.canvas.style.width = `${GAME_SIZE.width * scale}px`;
        app.canvas.style.height = `${GAME_SIZE.height * scale}px`;
    }

    window.onresize = resize;
    resize();

    app.ticker.maxFPS = 60;
    app.ticker.add(() => {
        if (Input.isMousePressed(0)) {
            new Block(...Input.getMousePos().xy);
        }

        Entity.updateAll();
        Input.updateInput();
    });
})();