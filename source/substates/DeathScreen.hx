package substates;

import flixel.FlxSubState;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.math.FlxMath;
import states.*;
import backend.*;
import flixel.text.FlxText;

class DeathScreen extends FlxSubState
{
    //var optionsGroup:FlxTypedGroup<FlxText>;

    var restart:FlxText;
    var callback:Void -> Void;

    public function new(callback:Void -> Void) {
        super(FlxColor.fromRGBFloat(0, 0, 0, 0.54));

        this.callback = callback;

        trace('voce morreu para um numero: '+ PlayState.whichConj);

        cameras = [FlxG.cameras.list[FlxG.cameras.list.length-1]];

        var vish = new FlxSprite(0,100,Paths.image('vish'));
        vish.screenCenter(X);
        vish.scrollFactor.set();
        add(vish);

        restart = new FlxText(0,0,0,'ESC para recomeçar', 50);
        restart.scrollFactor.set();
        restart.screenCenter();
        add(restart);
    }

    override function update(elapsed:Float) {
        super.update(elapsed);

        if(FlxG.sound.music!=null) {
            FlxG.sound.music.pitch = FlxMath.lerp(FlxG.sound.music.pitch, 0.5, elapsed*5);
            FlxG.sound.music.volume = FlxMath.lerp(FlxG.sound.music.pitch, 0.5, elapsed*5);
        }

        if (FlxG.keys.justPressed.ESCAPE) {
            close();
            callback();
        }
    }
}