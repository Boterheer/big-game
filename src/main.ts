import { Application, Container } from "pixi.js";
import { Entity } from "./entityBases/entity";
import * as Editor from "./gameSystems/editor";
import * as Input from "./gameSystems/input";

export let container: Container;
export let scale: number;
export let time: number = 0;

export const GAME_RESOLUTION: { readonly width: number, readonly height: number } = { width: 1920, height: 1080 };
export const GLOBAL_SPRITE_SCALE = 4;
export const GAME_SIZE: { readonly width: number, readonly height: number } = { width: GAME_RESOLUTION.width/GLOBAL_SPRITE_SCALE, height: GAME_RESOLUTION.height/GLOBAL_SPRITE_SCALE };
export const camera: { x: number, y: number } = { x: 0, y: 0 };

(async () => {
    // Just some PixiJS setup
    const app = new Application();

    await app.init({ width: GAME_RESOLUTION.width, height: GAME_RESOLUTION.height, antialias: false, backgroundColor: "#248df0" });
    document.body.appendChild(app.canvas);

    container = new Container();
    container.sortableChildren = true;
    app.stage.addChild(container);

    function resize() {
        scale = Math.min(
            window.innerWidth / GAME_RESOLUTION.width,
            window.innerHeight / GAME_RESOLUTION.height
        );

        app.canvas.style.width = `${GAME_RESOLUTION.width * scale}px`;
        app.canvas.style.height = `${GAME_RESOLUTION.height * scale}px`;
    }

    window.onresize = resize;
    resize();

    // Fixed 120 ticks per second for high precision movement and gameplay
    const FIXED_DT = 1000 / 120;

    let accum = 0;
    let lastTick = performance.now();


    Editor.loadLevel();

    app.ticker.add(() => {
        const now = performance.now();
        let dt = now - lastTick;
        lastTick = now;

        // Prevent huge catchups
        dt = Math.min(dt, 250);
        accum += dt;

        while (accum >= FIXED_DT) {
            // Update editor or entities.
            if (Editor.isActive()) Editor.update(); else Entity.updateAll();
            Input.updateInput();

            time++;

            container.pivot.set(camera.x*GLOBAL_SPRITE_SCALE-GAME_RESOLUTION.width/2, camera.y*GLOBAL_SPRITE_SCALE-GAME_RESOLUTION.height/2);

            accum -= FIXED_DT;
        }
    });
})();