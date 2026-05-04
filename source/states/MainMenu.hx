package states;

import flixel.FlxState;
import flixel.group.FlxSpriteGroup;
import flixel.FlxSprite;
import flixel.math.FlxMath;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.FlxG;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.util.FlxColor;
import flixel.util.typeLimit.NextState;
import backend.*;

class MainMenu extends FlxState
{
    var bgGroup:FlxSpriteGroup;
    var optionsGroup:FlxTypedGroup<FlxText>;
    var curBg:Int = 0;
    var logo:FlxSprite;

    var options = [
        "Jogar",
        "Tutorial",
        "Créditos",
        "Sair"
    ];

    var logoPos = {
        x: 0,
        y: 0
    };

    var newLogoPos = {
        x: 0,
        y: 0
    };

    override function create() {

        if(FlxG.sound.music == null || !FlxG.sound.music.playing) {
            FlxG.sound.playMusic(Paths.music('mainMenu'), 0.0, true);
            FlxG.sound.music.fadeIn(5, 0.0, 0.5);
        } 

        if(Tutorial.curFala > 0) Tutorial.curFala = 0;
        /*if(MapManager.curMapIndex > 0) MapManager.curMapIndex = 0; 
        if(MapManager.curMap != 'entrada') MapManager.curMap = 'entrada';*/ 

        FlxG.camera.zoom = 1.5;

        FlxG.camera.fade(FlxColor.BLACK, 1.1, true);
        FlxTween.tween(FlxG.camera, {zoom: 1}, 1.2, {ease:FlxEase.expoOut});

        //FlxG.switchState(Cutscene.new);

        bgGroup = new FlxSpriteGroup();
        add(bgGroup);

        optionsGroup = new FlxTypedGroup<FlxText>();
        add(optionsGroup);

        for(i in 0...12) {
            var bg = new FlxSprite(0,0, Paths.image('mainMenuImages/'+i));
            bg.ID = i;
            bg.screenCenter();
            //bg.screenCenter();
            bgGroup.add(bg);
            bg.alpha = i == 0 ? 1 : 0;
        }

        logo = new FlxSprite(0,0,Paths.image('logo'));
        logo.screenCenter();
        logo.y -= 220;
        //logo.x += 90;
        add(logo);

        logoPos = {
            x: Std.int(logo.x),
            y: Std.int(logo.y)
        };

        newLogoPos = logoPos;

        for(i => txt in options) {
            var text = new FlxText(0, 300+(i*80), 0, txt, 40);
            text.screenCenter(X);
            text.updateHitbox();
            text.setBorderStyle(OUTLINE, 0xFF000000, 2, 1);
            text.ID = i;
            optionsGroup.add(text);
        }

        FlxG.camera.antialiasing = true;

        super.create();
    }

    var changeBgTimer:Float = 8;
    var iTime:Float = 0;
    var shakeAmount:Float = 0;
    var selected:Bool = false;
    //var hadCutscene
    

    override function update(elapsed:Float) {
        super.update(elapsed);

        iTime += elapsed;

        if(changeBgTimer != 0) {
            changeBgTimer -= elapsed;

            if(changeBgTimer <= 0) {
                changeBgTimer = 5;
                curBg ++;
                curBg = FlxMath.wrap(curBg, 0, 11);
            }
        }

        bgGroup.forEachExists(function(img:FlxSprite){
            img.alpha = FlxMath.lerp(img.alpha, curBg == img.ID ? 1 : 0, elapsed*5);

            img.x = FlxG.width/2-img.width/2 + Math.cos(iTime)*15;
            img.y = FlxG.height/2-img.height/2 + Math.sin(iTime*2)*10;
        }); //obrigado TheZoroForce240

        optionsGroup.forEachExists(function(txt:FlxText) {
            txt.text = FlxG.mouse.overlaps(txt) ? "> "+options[txt.ID]+" <" : options[txt.ID];
            txt.screenCenter(X);
            txt.updateHitbox();

            if(FlxG.mouse.overlaps(txt)&&FlxG.mouse.justPressed&&!selected) {
                selected = true;

                if(options[txt.ID]!="Sair") {
                    var nextState:NextState = null;
                    switch(options[txt.ID]) {
                        case "Jogar": 
                        
                            FlxG.sound.play(Paths.sound('tiroMenu'), 1, false);
                            shakeAmount = 7;

                            for(img in bgGroup.members) img.destroy();
                            for(t in optionsGroup.members) t.destroy();

                            var flash = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.WHITE);
                            insert(members.indexOf(logo), flash);

                            FlxTween.tween(flash, {alpha: 0}, 0.7);
                            //FlxTween.tween(logo, {x: FlxG.width/2 - logo.width/2, y: FlxG.height/2 - logo.height/2},1,{ease:FlxEase.circOut});

                            newLogoPos = {
                                x: Std.int(FlxG.width/2 - logo.width/2),
                                y: Std.int(FlxG.height/2 - logo.height/2)
                            };

                            nextState = () -> new Cutscene(0);

                        case "Tutorial":
                            nextState = Tutorial.new;
                        case "Créditos":
                            nextState = CreditsMenu.new;
                    }    
                    switchScene(nextState);                
                } else {
                    lime.app.Application.current.window.close();
                }
            }
        });

        logoPos = {
            x: Std.int(FlxMath.lerp(logoPos.x, newLogoPos.x, elapsed*6)),
            y: Std.int(FlxMath.lerp(logoPos.y, newLogoPos.y, elapsed*6))
        };

        //logo.setPosition(logoPos.x, logoPos.y);

        if(shakeAmount > 0.0) shakeAmount -= elapsed*6;

        logo.angle = FlxG.random.float(-shakeAmount, shakeAmount);
        logo.setPosition(
            logoPos.x + FlxG.random.float(-shakeAmount, shakeAmount), 
            logoPos.y + FlxG.random.float(-shakeAmount, shakeAmount)
        );


    }

    function switchScene(nextState:NextState) {
        FlxG.camera.stopFade();
        FlxG.camera.fade(FlxColor.BLACK, 1.1, false);
        FlxTween.cancelTweensOf(FlxG.camera);
        FlxTween.tween(FlxG.camera, {zoom: 1.5}, 1.2, {ease:FlxEase.expoIn, onComplete:(_)-> FlxG.switchState(nextState)});
    }
}