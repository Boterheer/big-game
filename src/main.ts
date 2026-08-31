import { Application, Container } from "pixi.js";
import { Player } from "./player";
import { Entity } from "./entity";
import { Block } from "./block";
import * as Input from "./input";

export let container: Container;
export let scale: number;

export const GAME_SIZE: { readonly width: number, readonly height: number } = { width: 1920, height: 1080 };
export const GLOBAL_SPRITE_SCALE = 4;
export const camera: { x: number, y: number } = { x: 0, y: 0 };

(async () => {
    // Just some PixiJS setup
    const app = new Application();

    await app.init({ width: GAME_SIZE.width, height: GAME_SIZE.height, antialias: false, backgroundColor: "blue" });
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

    // Fixed 120 ticks per second for high precision movement and gameplay
    const FIXED_DT = 1000 / 120;

    let accum = 0;
    let lastTick = performance.now();
    app.ticker.add(() => {
        const now = performance.now();
        let dt = now - lastTick;
        lastTick = now;

        // Prevent huge catchups
        dt = Math.min(dt, 250);
        accum += dt;

        while (accum >= FIXED_DT) {
            if (Input.isMouseDown(0)) {
                const [x, y] = Input.getMousePosWorld().xy;
                new Block(Math.floor(x/16)*16+8, Math.floor(y/16)*16+8);
            }
            if (Input.isMouseDown(2)) {
                for (const ent of Entity.queryPoint(...Input.getMousePosWorld().xy)) if (ent instanceof Block)
                    ent.destroy();
            }

            Entity.updateAll();
            Input.updateInput();

            container.pivot.set(camera.x*GLOBAL_SPRITE_SCALE-GAME_SIZE.width/2, camera.y*GLOBAL_SPRITE_SCALE-GAME_SIZE.height/2);

            accum -= FIXED_DT;
        }
    });
})();