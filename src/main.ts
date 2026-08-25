import { Application, Container } from "pixi.js";
import { Player } from "./player";
import { Entity } from "./entity";
import { Block } from "./block";
import * as Input from "./input";

export let container: Container;

(async () => {
    // Just do some simple PixiJS shenanigans
    const app = new Application();
    await app.init({ antialias: false, resizeTo: window });
    document.body.appendChild(app.canvas);

    container = new Container();
    app.stage.addChild(container);
    
    new Player(100, 100);

    app.ticker.maxFPS = 60;
    app.ticker.add(() => {
        if (Input.isMousePressed(0)) {
            new Block(...Input.getMousePos().xy);
        }

        Entity.updateAll();
        Input.updateInput();
    });
})();