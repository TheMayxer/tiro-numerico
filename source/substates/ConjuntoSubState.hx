package substates;

import flixel.FlxSubState;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.math.FlxMath;
import flixel.group.FlxGroup;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.text.FlxText;
import states.*;
import backend.*;

class ConjuntoSubState extends FlxSubState
{
    var map:Array<Array<String>> = [
        ["irracional", "Irracionais\nTodo numero que tenha infinitas casas decimais não periodico, não podendo ser escrito em forma de fração"],
        ["natural", "Naturais\nNúmeros Inteiros não negativos (0, 1, 2, 3, ...)"],
        ["racional", "Racionais\nNúmeros que podem ser escritos em forma de fração (10 => 20/2, 5 => 10/2, 0,5 => 1/2, ...)"],
        ["inteiro", "Inteiros\nNúmeros naturais e seus negativos (3, 2, 1, 0, -1, -2, -3, ...)"]
    ];

    var continuar:FlxSprite;

    public function new() {
        super(FlxColor.fromRGBFloat(0, 0, 0, 0.54));

        for(me in Tutorial.conjGroup.members) FlxTween.tween(me, {alpha:0},1,{ease:FlxEase.quartOut});
        for(me in [Tutorial.box, Tutorial.text]) FlxTween.tween(me, {"scale.x":0,"scale.y":0,alpha:0},1,{ease:FlxEase.quartOut});

        cameras = [FlxG.cameras.list[FlxG.cameras.list.length-1]];

        var remember = new FlxText(0,30,0,"Lembre-se...",60);
        remember.setBorderStyle(OUTLINE, 0xFF000000, 2, 1);
        remember.screenCenter(X);
        remember.alpha = 0;
        FlxTween.tween(remember, {y: 50, alpha:1},1,{ease:FlxEase.circOut});
        add(remember);

        for(i in 0...map.length) {
            var img = new FlxSprite(0,150+(i*110), Paths.image('conjuntos/'+map[i][0]));
            img.screenCenter(X);
            img.x -= 380;
            add(img);

            var txt = new FlxText(img.x + img.width + 30, img.y, 760, map[i][1], 19);
            txt.y = img.y + img.height/2 - txt.height/2;
            txt.setBorderStyle(OUTLINE, 0xFF000000, 2, 1);
            add(txt);

            for(mem in [img, txt]) {
                mem.alpha = 0;
                FlxTween.tween(mem, {y: mem.y+20, alpha: 1},1,{ease:FlxEase.circOut, startDelay:0.1*i});
            }
        }

        continuar = new FlxSprite(0,0,Paths.image('continuar'));
        continuar.alpha = 0;
        continuar.setPosition(FlxG.width - continuar.width - 10, FlxG.height - continuar.height - 10);
        add(continuar);

        camera.antialiasing = true;
    }

    var timer:Float = 3.7;
    override function update(elapsed:Float) {
        super.update(elapsed);

        if(timer!=0) {
            timer -= elapsed;

            if(timer <= 0) {
                timer = 0;

                FlxTween.tween(continuar, {alpha: 1},1,{ease:FlxEase.quadOut});
            }
        }

        if(timer <= 0 && FlxG.keys.justPressed.ESCAPE) {
            close();
            for(me in Tutorial.conjGroup.members) FlxTween.tween(me, {alpha:0.85},1,{ease:FlxEase.quartOut});
            for(me in [Tutorial.box, Tutorial.text]) FlxTween.tween(me, {"scale.x":1,"scale.y":1,alpha:1},1,{ease:FlxEase.quartOut});
        } 

    }
}