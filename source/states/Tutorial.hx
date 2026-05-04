package states;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.group.FlxSpriteGroup;
import flixel.input.keyboard.FlxKey;
import flixel.input.keyboard.FlxKeyboard;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.math.FlxMath;
import flixel.math.FlxVelocity;
import flixel.ui.FlxBar;
import flixel.util.FlxColor;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.util.FlxColor;
import flixel.addons.text.FlxTypeText;
import characters.*;
import backend.*;
import substates.*;

class Tutorial extends FlxState
{
    var player:Player;
    var camFollow:FlxObject;

    var camGame:FlxCamera;
	var camHUD:FlxCamera;

    public static var box:FlxSprite;
    var gun:FlxSprite;
    var npc:NPC;

    var falas:Array<String> = [];

    var balasGroup:FlxSpriteGroup;
    var enemyGroup:FlxTypedGroup<OtherEnemy>;
    public static var conjGroup:FlxSpriteGroup;
    public static var text:FlxTypeText;
    
    public static var curFala:Int = 0;
    var lastCurFala:Int;
    
    var curSHIT:Int = 0;
    var curConj:Int = 0;
    var lastConj:Int;

    var canChange:Bool = true;
    var canShoot:Bool = false;
    var shouldLookAtMouse:Bool = true;

    var lengthEnemies:Int = 0;

    var ChangeConjKeys:Array<FlxKey> = [
        FlxKey.ONE,
        FlxKey.TWO,
        FlxKey.THREE,
        FlxKey.FOUR
    ];

    override function create() {

        falas = setupFalas();

        if(FlxG.sound.music == null) {
            FlxG.sound.playMusic(Paths.music('loucura'), 0.8, true);
        } else {
            FlxG.sound.music.stop();
            FlxG.sound.playMusic(Paths.music('loucura'), 0.8, true);
        }

        camGame = new FlxCamera();
		FlxG.cameras.reset(camGame);
		FlxG.cameras.setDefaultDrawTarget(camGame, true);
        camGame.bgColor = 0xFFFFFFFF;

		camHUD = new FlxCamera();
		camHUD.bgColor = FlxColor.TRANSPARENT;
		FlxG.cameras.add(camHUD, false);
        

		camGame.zoom = 1.5;
		FlxTween.tween(camGame, {zoom: 1},1,{ease:FlxEase.expoOut});
		camHUD.fade(FlxColor.BLACK, 1, true);

        camFollow = new FlxObject(0,0,1,1);
        add(camFollow);

        camGame.follow(camFollow, NO_DEAD_ZONE, 0.08);

        player = new Player(0,0);
        player.canWalk = false;
        add(player);

        enemyGroup = new FlxTypedGroup<OtherEnemy>();
        add(enemyGroup);

        balasGroup = new FlxSpriteGroup();
        add(balasGroup);

        box = new FlxSprite();
        box.loadGraphic(Paths.image('tutorialBox'));
        box.cameras = [camHUD];
        box.screenCenter(X);
        box.y = FlxG.height - box.height - 10;
        add(box);

        text = new FlxTypeText(box.x + 100, box.y + 60, Std.int(box.width - 120), falas[curFala], 30);
        text.start(0.05);
        text.sounds = getClickSounds();
        text.cameras = [camHUD];
        add(text);

        conjGroup = new FlxSpriteGroup();
        conjGroup.cameras = [camHUD];
        add(conjGroup);

        super.create();

        
    }

    var shouldFollowPlayer:Bool = true;
    var PlayerCollisor = null;
    var playerPos = {
        x: 0,
        y: 0
    };

    override function update(elapsed:Float) {
        super.update(elapsed);

        PlayerCollisor = player.collisor;

        playerPos = {
            x: Math.floor(PlayerCollisor.getPosition().x),
            y: Math.floor(PlayerCollisor.getPosition().y)
        };

        if(FlxG.keys.justPressed.ENTER) {
            if(canChange) {
                curFala ++;
                curFala = Std.int(FlxMath.bound(curFala, 0, falas.length-1));
            }
        }

        if(lastCurFala!=curFala) {

            switch(curFala) {
                case 3:
                    player.canWalk = true;

                case 4:
                    if(gun == null) {
                        FlxG.sound.play(Paths.sound('reload'), 0.8, false);
                        gun = new FlxSprite(playerPos.x, playerPos.y, Paths.image('armas maneiras/'+PlayState.conjuntos[curConj]));
                        gun.setPosition(playerPos.x ,playerPos.y + PlayerCollisor.height/2 - gun.height/2);
                        insert(members.indexOf(player)+1, gun);
                    }
                case 5:
                    canShoot = true;                    
                case 6:
                    for (i in 0...PlayState.conjuntos.length) {
			            var op = new FlxSprite(0,70+(110*i), Paths.image('conjuntos/'+PlayState.conjuntos[i]));
			            op.x = FlxG.width - op.width - 10;
			            op.ID = i;
			            op.alpha = 0.85;
			            conjGroup.add(op);
		            }

                case 7: openSubState(new ConjuntoSubState());

                case 8:
                    player.canWalk = false;
                    shouldFollowPlayer = false;

                    if(npc == null) {
                        npc = new NPC(playerPos.x,playerPos.y,'neymar-fan',0 ,player,this);
                        npc.np.setPosition(playerPos.x + player.width + 100, playerPos.y - npc.np.height/2);
                        npc.ballon.setPosition(npc.np.x + npc.np.width/2 - npc.ballon.width/2, npc.np.y+10);
                        npc.canTalk = false;
                        add(npc);
                    }
                    
                    camFollow.setPosition(
                        ((playerPos.x + PlayerCollisor.width) + (npc.np.x + npc.np.width))/2 ,
                        playerPos.y + PlayerCollisor.height/2
                    );
                case 9: 
                    player.canWalk = true;
                    shouldFollowPlayer = true;
                    npc.canTalk = true;
                    canChange = false;
    
                case 10:
                    player.canWalk = false;
                    canChange = true;

                    var morreu = new FlxSprite(npc.np.getPosition().x,npc.np.getPosition().y, Paths.image('morreu'));
                    morreu.velocity.y = -500;
			        morreu.acceleration.y = 1700;
			        morreu.velocity.x = FlxG.random.float(-90,90);
			        morreu.angularVelocity = FlxG.random.float(-200,200);
                    add(morreu);
                    FlxTween.tween(morreu, {alpha: 0}, 1, {onComplete: (_)-> morreu.destroy()});
                    
                    FlxG.sound.play(Paths.sound('eita'), 0.5, false);

                    npc.destroy();
                    
                    var list = setupEnemiesPosition();

                    for(i in 0...list.length) {
                        var enemie = new OtherEnemy(list[i].x,list[i].y);
                        enemyGroup.add(enemie);
                    }

                    lengthEnemies = 1;
                case 13,16:
                    player.canWalk = !player.canWalk;
                    canChange = false;
                    for(me in [box, text]) {
                        FlxTween.cancelTweensOf(me);
                        FlxTween.tween(me, {"scale.x":0,"scale.y":0,alpha:0},1,{ease:FlxEase.quartOut});
                    }
               case 14:
                    canChange = true;
                    for(me in [box, text]) {
                        FlxTween.cancelTweensOf(me);
                        FlxTween.tween(me, {"scale.x":1,"scale.y":1,alpha:1},1,{ease:FlxEase.quartOut});
                    } 
            }

            if(curFala == 16) {
                camHUD.fade(FlxColor.BLACK, 3, false, ()->FlxG.switchState(MainMenu.new));
            }

            lastCurFala = curFala;

            text.resetText(falas[curFala]);
            text.start(0.05);
        }

        if(lengthEnemies == 1 && enemyGroup.length == 0) {
            lengthEnemies = 0;
            curFala = 14;
        }

        if(gun!=null) {

            for(key in ChangeConjKeys){
			    if(FlxG.keys.anyJustPressed([key])) curConj = ChangeConjKeys.indexOf(key);
		    }

            if(lastConj!= curConj) {

                gun.loadGraphic(Paths.image('armas maneiras/'+PlayState.conjuntos[curConj]));
                gun.updateHitbox();
                lastConj = curConj;
            }

            gun.setPosition(playerPos.x - 15,(playerPos.y + PlayerCollisor.height/2 - gun.height/2) - 10);
            if(shouldLookAtMouse) {
                gun.angle = Math.atan2(FlxG.mouse.y - gun.y, FlxG.mouse.x - gun.x)*180/Math.PI; 
                gun.updateHitbox();
            }
		        
		    gun.flipY = gun.angle >= 90.0 || gun.angle <= -90;

            if(FlxG.mouse.justPressed && canShoot) {

			    FlxG.sound.play(Paths.sound('tiro'), 0.2, false);

			    var sigmasBasics = new FlxSprite(playerPos.x + PlayerCollisor.width/2, playerPos.y + PlayerCollisor.height/2 - 15,Paths.image('balinha'));
			    sigmasBasics.velocity.y = -500;
			    sigmasBasics.acceleration.y = 1700;
			    sigmasBasics.velocity.x = FlxG.random.float(-90,90);
			    sigmasBasics.angularVelocity = FlxG.random.float(-200,200);
			    add(sigmasBasics);
			    FlxTween.tween(sigmasBasics, {alpha: 0}, 1, {onComplete: (_)-> sigmasBasics.destroy()});

			    var bl = new FlxSprite(playerPos.x + PlayerCollisor.width/2, playerPos.y + PlayerCollisor.height/2 - 25);
			    bl.velocity.add(FlxVelocity.velocityFromAngle(gun.angle, 4900));
			    balasGroup.add(bl);
		    }

        }

        balasGroup.forEachExists(function(spr:FlxSprite) {
		    enemyGroup.forEachExists(function(en:OtherEnemy) {

			    if(spr.overlaps(en.char)) {
			    	if(PlayState.conjuntos[curConj] == en.actualConj){
                        en.destroy();
                        enemyGroup.remove(en, true);
                    } 
			    	spr.destroy();
			    }
		    });
		});

        //trace(enemyGroup.length);

        enemyGroup.forEachExists(function(enemie:OtherEnemy) {
            enemie.damagePlayer(player);
        });

        conjGroup.forEachExists(function (spr:FlxSprite) {
			spr.scale.set(
				FlxMath.lerp(spr.scale.x, curConj == spr.ID ? 1.2:1, elapsed*8),
				FlxMath.lerp(spr.scale.y, curConj == spr.ID ? 1.2:1, elapsed*8)
			);
		});

        if(shouldFollowPlayer)
            camFollow.setPosition(playerPos.x  + PlayerCollisor.width/2 + FlxG.mouse.deltaViewX*0.8, playerPos.y + PlayerCollisor.height/2 + FlxG.mouse.deltaViewY*0.8);

        if(FlxG.keys.justPressed.ESCAPE) openSubState(new VoltarSubState(this, new MainMenu(), function(){

            for(me in [box, text]) {
                FlxTween.cancelTweensOf(me);
                FlxTween.tween(me, {"scale.x":0,"scale.y":0,alpha:0},1,{ease:FlxEase.quartOut});
            } 

            for(bool in [shouldFollowPlayer, canShoot, player.canWalk, canChange]) bool = false;
            
        }));
    }

    function setupEnemiesPosition() {
        return [
            { x: playerPos.x - 225,                            y: playerPos.y - 190}, // esquerdo superior
            { x: playerPos.x + player.width + 120,     y: playerPos.y - 190}, // direito superior
            { x: playerPos.x - 225,                            y: playerPos.y + PlayerCollisor.height + 30}, // esquerdo inferior
            {x: playerPos.x + player.width + 120,      y: playerPos.y + PlayerCollisor.height + 30}, // direito inferior
        ];
    }

    function setupFalas() {
        return [
            "Olá Jogador!", 
            "Tudo bom com você?", 
            "Estou aqui para te ensinar a como jogar esse jogo lindo e maravilhoso.", 
            "Primeiramente, para se mover, pressione as teclas:\nW - A - S - D.", 
            "Olha! Você recebeu uma arma.", 
            "Para atirar com ela, pressione o botão ESQUERDO do mouse.",
            "Existe 4 tipos de armas:\nIRRACIONAL, NATURAL, RACIONAL, INTEIRO.",
            "Para trocar o tipo da arma, pressione as teclas:\n1 - 2 - 3- 4.",
            "Olha lá! Um novo ser humaninho apareceu.",
            "Chegue próximo dele para ter uma boa conversa (aperte a tecla ESPAÇO quando aparecer o balãozinho).",
            "MEU DEUS!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!",
            "Um monte de número que convenientemente tem diferentes conjuntos numéricos",
            "Atire em cada um deles com o conjunto correto (no caso a arma certa seu cabeçudo)",
            "",
            "Isso aí! Você completou o tutorial!",
            "Agora aproveite o jogo e cuidado com o que vem por aí.",
            "Falou <3",
            ""
        ];
    }

    function getClickSounds() {
        var list:Array<flixel.sound.FlxSound> = [];

        for(i in 0...3) {
            var sound = FlxG.sound.load(Paths.sound('clicks/click'+(i+1)), 0.1);
            list.push(sound);
        }

        return list;
    }
}