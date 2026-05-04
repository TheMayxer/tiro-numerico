package substates;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.FlxSubState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.group.FlxSpriteGroup;
import flixel.input.keyboard.FlxKey;
import flixel.input.keyboard.FlxKeyboard;
import flixel.math.FlxMath;
import flixel.math.FlxVelocity;
import flixel.ui.FlxBar;
import flixel.util.FlxColor;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.util.FlxColor;
import flixel.util.typeLimit.NextState;
import characters.*;
import flixel.util.FlxStringUtil;
import backend.*;
import substates.*;

class VoltarSubState extends FlxSubState
{
    var instance:FlxState;
    var exitCallBack:Void -> Void;
    var desejaSair:FlxText;
    var optionsGroup:FlxTypedGroup<FlxText>;
    final options = ['sim', 'não'];
    var pastState:NextState;
    var sairY = 0;

    public function new(instance:FlxState, pastState:NextState, ?exitCallBack:Void -> Void) {
        super(FlxColor.fromRGBFloat(0, 0, 0, 0.54));
        this.instance = instance;
        this.pastState = pastState;
        this.exitCallBack = exitCallBack;

        var lastCamera = FlxG.cameras.list[FlxG.cameras.list.length-1];

        cameras = [lastCamera];

        desejaSair = new FlxText(0,0,0,'Deseja Sair?',90);
        desejaSair.scrollFactor.set();
        desejaSair.screenCenter(XY);
        desejaSair.y -= 50;
        add(desejaSair);

        sairY = Math.floor(desejaSair.y);

        optionsGroup = new FlxTypedGroup<FlxText>();
        add(optionsGroup);

        for(i => op in options) {
            var txt = new FlxText(430+(i*260), desejaSair.y + desejaSair.height + 70, 0, op, 60);
            txt.scrollFactor.set();
            txt.color = op == "sim" ? FlxColor.GREEN : FlxColor.RED;
            txt.ID = i;
            optionsGroup.add(txt);
        }

    }

    var iTime:Float = 0;
    override function update(elapsed:Float) {
        super.update(elapsed);

        iTime += elapsed;

        desejaSair.y = sairY + Math.sin(iTime*2)*3;

        for(txt in optionsGroup.members) {
            if(FlxG.mouse.justPressed&&FlxG.mouse.overlaps(txt)) {
                switch(options[txt.ID]) {
                    case 'sim' : 
                        close();

                        if(exitCallBack!=null) exitCallBack();

                        var biCamera = FlxG.cameras.list[FlxG.cameras.list.length-2] != null ? FlxG.cameras.list[FlxG.cameras.list.length-2] : FlxG.cameras.list[FlxG.cameras.list.length-1];
                        var lastCamera = FlxG.cameras.list[FlxG.cameras.list.length-1];
                        
                        biCamera.fade(FlxColor.BLACK, 1.1, false);
                        FlxTween.cancelTweensOf(lastCamera);
                        FlxTween.tween(lastCamera, {zoom: 1.5}, 1.2, {ease:FlxEase.expoIn, onComplete:function(twn:FlxTween){
                            FlxG.switchState(pastState);
                            if(FlxG.sound.music != null && FlxStringUtil.getClassName(instance, true) != "CreditsMenu") FlxG.sound.music.stop();
                        }});
                        

                        //FlxG.cameras.list[FlxG.cameras.list.length-2].fade()
                        //FlxG.switchState(pastState);
                    case 'não' : close();
                }
            }
        }
    }
}