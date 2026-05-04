package characters;

import flixel.FlxSprite;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.FlxG;
import backend.*;
import states.*;

class Boss extends FlxSprite
{

    public var health:Float = 100;
    var lastAnim:String = '';

    var positions:Map<String, Array<Float>> = [];

    public function new(x:Float, y:Float) {
        super(x,y);

        positions = [
            "idle" => [x,y],
            "irritado" => [x - 42, y + 44.7],
            "rindo" => [x - 25.6, y + 15.45],
            "morrendo" => [x, y - 35]
        ];

        frames = FlxAtlasFrames.fromSparrow(Paths.image('maps/diretor/boss'), 'assets/images/maps/diretor/boss.xml');
        animation.addByPrefix('idle', 'parado0', 24, true);
        animation.addByPrefix('irritado', 'irritado0', 24, false);
        animation.addByPrefix('rindo', 'rindo0', 24, false);
        animation.addByPrefix('morrendo', 'morrendo0', 24, true);
        animation.play('idle');

        animation.onFinish.add(function(animName:String){
            if(animName!='idle') animation.play('idle');

            if(!PlayState.battleStarted&&animName=='rindo') PlayState.battleStarted = true;
        });
    }

    override function draw() {
        this.setPosition(positions[animation.name][0], positions[animation.name][1]);

        super.draw();
    }
}