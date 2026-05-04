package characters;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.graphics.frames.FlxAtlasFrames;
import backend.*;
import flixel.group.FlxSpriteGroup;

class Player extends FlxSpriteGroup 
{
    public var canBeHit:Bool = true;
    public var canWalk:Bool = true;
    public var health:Float = 100;

    public var char:FlxSprite;
    public var collisor:FlxSprite;

    var lastAnim:String = '';
    var actualAnim:String = 'idle';

    //public var collisor:FlxSprite;

    public function new(x:Float, y:Float) {
        super();

        collisor = new FlxSprite(x,y);
        collisor.makeGraphic(70,70,FlxColor.TRANSPARENT);
        add(collisor);

        char = new FlxSprite(x,y);
        char.frames = FlxAtlasFrames.fromSparrow(Paths.image('player/texture'), 'assets/images/player/texture.xml');
        char.animation.addByPrefix('idle','idle0000',24,false);
        char.animation.addByIndices('walk', 'walking', [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], "", 24, true);
        char.animation.play('idle');
        char.setPosition(collisor.x + collisor.width/ - char.width/2, collisor.y  - char.height/2 + 5);
        add(char);
        
    }    

    final vel:Float = 300;
    var timer:Float = 1;
    override function update(elapsed:Float) {
        super.update(elapsed);

        //movimentacao
        if(canWalk) {
            if(FlxG.keys.pressed.W||FlxG.keys.pressed.S) {
                var val = FlxG.keys.pressed.A||FlxG.keys.pressed.D ? vel/2 : vel;
                collisor.velocity.y = FlxG.keys.pressed.W ? -val : val;
            } else collisor.velocity.y = 0;

            if(FlxG.keys.pressed.W&&FlxG.keys.pressed.S) collisor.velocity.y = 0;

            if(FlxG.keys.pressed.A||FlxG.keys.pressed.D) {
                collisor.velocity.x = FlxG.keys.pressed.A ? -vel : vel;
            } else collisor.velocity.x = 0;

            if(FlxG.keys.pressed.A&&FlxG.keys.pressed.D) collisor.velocity.x = 0;
        } else collisor.velocity.set(0,0);

        char.setPosition(
            collisor.x + collisor.width/ - char.width/2, 
            collisor.y  - char.height/2 + 5
        );

        if(collisor.velocity.x != 0 || collisor.velocity.y != 0) {
            actualAnim = 'walk';
        } else actualAnim = 'idle';

        if(lastAnim != actualAnim) {
            char.animation.play(actualAnim);
            lastAnim = actualAnim;
        }

        var worstGame:Bool = FlxG.mouse.x < char.x + char.width/2;

        char.flipX = worstGame;

        //timer
        if(!canBeHit) {
            timer -= elapsed;

            if(timer <= 0) {
                timer = 2;
                canBeHit = true;
            }
        }
    }
}