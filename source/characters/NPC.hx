package characters;

import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.math.FlxPoint;
import flixel.math.FlxMath;
import flixel.FlxState;
import flixel.FlxG;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import backend.*;
import states.*;
import substates.*;

class NPC extends FlxSpriteGroup
{
    public var np:FlxSprite;
    public var ballon:FlxSprite;
    public var instance:FlxState;
    public var dialogueID:Int = 0;
    public var canTalk:Bool = true;

    var player:Player;

    public function new(x:Float, y:Float, chr:String, dialogueId:Int, player:Player, state:FlxState) {
        super();

        this.player = player;
        this.instance = state;
        this.dialogueID = dialogueId;

        np = new FlxSprite(x,y,Paths.image('characters/'+chr));
        add(np);

        ballon = new FlxSprite(x,y,Paths.image('ballon'));
        ballon.setPosition(np.x + np.width/2 - ballon.width/2, np.y+10);
        ballon.alpha = 0;
        ballon.scale.set(0,0);
        add(ballon);
    }

    //https://youtu.be/rtBCVe3j_24?si=D60xgte4JnEMxkdY
    var playerRadium = 100;
    var npRadium = 0;
    var dx = 0;
    var dy = 0;
    var distance = 0;
    var sumOfRadium = 0;
    
    override function update(elapsed:Float) {
        super.update(elapsed);

        npRadium = Math.floor((np.width/2)*1.3);

        dx = Math.floor((this.np.x + this.np.width/2) - (this.player.collisor.x + this.player.collisor.width/2));
        dy = Math.floor((this.np.y + this.np.height/2) - (this.player.collisor.y + this.player.collisor.height/2));
        distance = Math.floor(Math.sqrt(dx * dx + dy * dy));
        sumOfRadium = playerRadium + npRadium;

        if(canTalk) {

            ballon.alpha = FlxMath.lerp(ballon.alpha, distance < sumOfRadium ? 1 : 0, elapsed*8);
            ballon.scale.set(
                FlxMath.lerp(ballon.scale.x, distance < sumOfRadium ? 1 : 0, elapsed*8),
                FlxMath.lerp(ballon.scale.y, distance < sumOfRadium ? 1 : 0, elapsed*8)
            );

            if(distance < sumOfRadium && FlxG.keys.justPressed.SPACE) {
                var machine = Tutorial.curFala == 9 && DialogueSubState.curDialogue == 0;
                var foid:Void -> Void = function() {
                    for(me in [Tutorial.box, Tutorial.text]) {
                        FlxTween.cancelTweensOf(me);
                        FlxTween.tween(me, {"scale.x":1,"scale.y":1,alpha:1},1,{ease:FlxEase.quartOut});
                        }   
                    Tutorial.curFala = 10;
                }
                instance.openSubState(new DialogueSubState(this.dialogueID, machine ? foid: null));
            }

        }
        

        

        //ballon.visible = distance < sumOfRadium;
        
    }
}