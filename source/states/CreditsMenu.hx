package states;

import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.FlxObject;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import flixel.math.FlxMath;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import substates.*;
import backend.*;

class CreditsMenu extends FlxState
{
    var names = [
        ['enzo', 'Compositor\nProgramador (GameMaker)\nDesigner original do protagonista'],
        ['pedro', 'Roteirista\nEscreveu a história do jogo\nDeu ideias'],
        ['marcos', 'Programador (HaxeFlixel) - esse jogo :D\nDesenhista\nDesigner'],
        ['carlos', 'Deu ideias\nÉ o Carlos']
    ];

    var bgs = [
        'cidade',
        'janky',
        'logan',
        'minion',
        'nine',
        'spinner',
        'war',
        'vex',
        'primeira',
        'chicobento',
        'religious',
        'caramba'
    ];

    var namesGroup:FlxTypedGroup<FlxText>;
    
    var camFollow:FlxObject;
    var descBack:FlxSprite;
    var eita:FlxSprite;
    var seta:FlxSprite;

    
    var descText:FlxText;

    var curSelected:Int = 0;

    var isOnLeft:Bool = true;
    var selected:Bool = false;
    var selectedBACK:Bool = false;
    var canClick:Bool = true;

    override function create() {

        // if(FlxG.sound.music == null) {
        //     FlxG.sound.playMusic(Paths.music('mainMenu'), 0.0, true);
        //     FlxG.sound.music.fadeIn(5, 0.0, 0.5);
        // } else {
        //     FlxG.sound.music.stop();
        //     FlxG.sound.playMusic(Paths.music('mainMenu'), 0.0, true);
        //     FlxG.sound.music.fadeIn(5, 0.0, 0.5);
        // }

        FlxG.camera.zoom = 1.5;
		FlxTween.tween(FlxG.camera, {zoom: 1},1,{ease:FlxEase.expoOut});
		FlxG.camera.fade(FlxColor.BLACK, 1, true);

        var cidade = new FlxSprite();
        cidade.loadGraphic(Paths.image('creditsMenu/'+bgs[FlxG.random.int(0, bgs.length-1)]));
        cidade.setGraphicSize(FlxG.width, FlxG.height);
        cidade.updateHitbox();
        cidade.color = FlxColor.MAGENTA;
        cidade.alpha = 0.12;
        cidade.scrollFactor.set();
        add(cidade);

        namesGroup = new FlxTypedGroup<FlxText>();
        add(namesGroup);

        for(i => tex in names) {
            var txt = new FlxText(0, 100+(i*120), 0, tex[0], 100);
            txt.screenCenter(X);
            txt.ID = i;
            namesGroup.add(txt);
        }

        descBack = new FlxSprite();
        descBack.makeGraphic(Math.floor(FlxG.width*0.85), Math.floor(FlxG.height*0.85), FlxColor.BLACK);
        descBack.screenCenter(Y);
        descBack.x = (FlxG.width + FlxG.width*2)/2 - descBack.width/2;
        descBack.alpha = 0.85;
        //des
        add(descBack);

        descText = new FlxText(0,0,0,'send me hi hi hi', 40);
        descText.setPosition(descBack.x + descBack.width / 2 - descText.width / 2, descBack.y + 30);
        descText.alignment = "center";
        add(descText);

        eita = new FlxSprite();
        eita.loadGraphic(Paths.image('eita'));
        eita.setPosition(descBack.x + descBack.width / 2 - eita.width/2, descBack.y + descBack.height/2 - eita.height/2 + 10);
        eita.visible = false;
        add(eita);

        seta = new FlxSprite();
        seta.loadGraphic(Paths.image('seta'));
        seta.setPosition(10, FlxG.height - seta.height - 10);
        seta.visible = false;
        seta.scrollFactor.set();
        add(seta);

        camFollow = new FlxObject(FlxG.width/2,FlxG.height/2,1,1);
        add(camFollow);

        FlxG.camera.follow(camFollow, NO_DEAD_ZONE, 0.1);

        super.create();
    }

    override function update(elapsed:Float) {
        super.update(elapsed);

        if(canClick) {
            for(txt in namesGroup.members) {
                txt.scale.set(
                    FlxMath.lerp(txt.scale.x, FlxG.mouse.overlaps(txt) ? 1.15: 1, elapsed*8),
                    FlxMath.lerp(txt.scale.y, FlxG.mouse.overlaps(txt) ? 1.15: 1, elapsed*8)
                );

                if(FlxG.mouse.overlaps(txt)&&FlxG.mouse.justPressed&&!selected) {

                    selected = true;

                    FlxTween.cancelTweensOf(camFollow);
                    FlxTween.tween(camFollow, {x: (FlxG.width + FlxG.width*2)/2},0.5,{ease:FlxEase.backInOut, onComplete: function(twn:FlxTween) {
                        selected = isOnLeft = false;
                    }});

                    var isCarlos = names[txt.ID][0].toLowerCase() == 'carlos';

                    eita.visible = isCarlos;
                    descText.text = names[txt.ID][1];
                    descText.x = descBack.x + descBack.width / 2 - descText.width / 2;

                    descText.y = isCarlos ? descBack.y + 30 : descBack.y+descBack.height/2-descText.height/2;
                }
            }

            seta.visible = !isOnLeft;

            if(seta.visible&&FlxG.mouse.overlaps(seta)&&FlxG.mouse.justPressed&&!selectedBACK) {

                selectedBACK = true;

                FlxTween.cancelTweensOf(camFollow);
                FlxTween.tween(camFollow, {x: FlxG.width / 2},0.5,{ease:FlxEase.backInOut, onComplete: function(twn:FlxTween) {
                    selectedBACK = false;
                    isOnLeft = true;
                }});
            }
        }

        if(FlxG.keys.justPressed.ESCAPE) {
            openSubState(new VoltarSubState(this, new MainMenu(), function() {
                canClick = false;
            }));
        }
           
    }
}