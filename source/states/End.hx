package states;

import flixel.FlxG;
import flixel.util.FlxColor;
import backend.*;
import flixel.FlxState;
import flixel.FlxSprite;
import flixel.graphics.frames.FlxAtlasFrames;

class End extends FlxState
{
    override function create() {
        super.create();

        var isso = new FlxSprite();
        isso.frames = FlxAtlasFrames.fromSparrow(Paths.image('fim/ganhou'), 'assets/images/fim/ganhou.xml');
        isso.animation.addByPrefix('idle', 'ganhou0', 24, true);
        isso.animation.play('idle');
        isso.screenCenter();
        isso.antialiasing = true;
        add(isso);
    }

    var timeToClose:Float = 3;
    override function update(elapsed:Float) {
        super.update(elapsed);

        //if(FlxG.keys.justPressed.ESCAPE) openSubState(new substates.VoltarSubState(this, new MainMenu()));

        if(timeToClose > 0) {
            timeToClose -= elapsed;

            if(timeToClose <= 0) {
                timeToClose = 0;
                FlxG.camera.fade(FlxColor.BLACK, 2, false, ()-> lime.app.Application.current.window.close());
            }
        }

    }
}